import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import 'package:transit/core/preferences/document_output_preferences.dart';
import 'package:transit/modules/document_layout/domain/document_output_contract.dart';
import 'document_output_api.dart';
import 'document_pdf_job.dart';
import 'document_output_io_issue.dart';

/// One shared filename policy for the suggestion and native handoff. Permit
/// Persian/Dari/Pashto letters and digits without accepting separators,
/// control characters, ADS, reserved device names or arbitrary extensions.
const _fileLetters = r'a-zA-Z0-9\u0621-\u063A\u0641-\u064A\u0660-\u0669\u0671-\u06D3\u06F0-\u06F9';
final _safeFileStem = RegExp('^[' + _fileLetters + '][' + _fileLetters + ' _-]*' + r'$');
final _unsafeFileStem = RegExp('[^' + _fileLetters + ' _-]');
final _deviceFileStem = RegExp(r'^(CON|PRN|AUX|NUL|COM[0-9]|LPT[0-9])$', caseSensitive: false);

String validateDocumentFileName(String name) {
  if (name.length > 100 || !name.endsWith('.pdf')) {
    throw const DocumentOutputException(OutputIssue.invalidInput, causeType: 'InvalidDocumentFilename');
  }
  final stem = name.substring(0, name.length - 4);
  if (!_safeFileStem.hasMatch(stem) || stem.endsWith(' ') ||
      _deviceFileStem.hasMatch(stem)) {
    throw const DocumentOutputException(OutputIssue.invalidInput, causeType: 'InvalidDocumentFilename');
  }
  return name;
}

/// Normalize an app-generated PDF suggestion, not a user-selected path.
/// Keep the native validator strict: only this generated-name boundary may
/// transform input. Kind IDs such as report.vehicleExpenseDirect contain dots.
String sanitizeDocumentFileName(String suggestion) {
  final raw = suggestion.trim();
  final base = raw.toLowerCase().endsWith('.pdf')
      ? raw.substring(0, raw.length - 4)
      : raw;
  var stem = base.replaceAll(_unsafeFileStem, '-').trim();
  if (stem.isEmpty) stem = 'document';
  // Truncation can expose a reserved stem (e.g. CON + spaces + suffix).
  if (stem.length > 96) stem = stem.substring(0, 96).trimRight();
  if (!_safeFileStem.hasMatch(stem) || _deviceFileStem.hasMatch(stem)) {
    stem = 'document-$stem';
    if (stem.length > 96) stem = stem.substring(0, 96).trimRight();
  }
  return validateDocumentFileName('$stem.pdf');
}

/// Prefix guarantees a valid initial character and avoids reserved OS names.
/// The entire name (including coverage warning and extension) fits 100 units.
String documentStatementFileName(String? partyName, {required bool unverified}) {
  final prefix = unverified ? 'unverified-local-statement-' : 'statement-';
  var stem = (partyName ?? '').replaceAll(_unsafeFileStem, '_')
      .replaceAll(RegExp(r'_+'), '_').trim();
  if (stem.isEmpty) stem = 'customer';
  final room = 100 - prefix.length - 4;
  if (stem.length > room) stem = stem.substring(0, room).trimRight();
  return validateDocumentFileName('$prefix$stem.pdf');
}

/// Win32 error codes are not the same as Android/POSIX errno.
OutputIssue documentWindowsFileIssue(int? code) => documentFileSystemIssue(code, windows: true);

DocumentOutputException _nativeFailure(Object error) {
  if (error is DocumentOutputException) return error;
  if (error is FileSystemException) {
    final code = error.osError?.errorCode;
    final issue = documentFileSystemIssue(code, windows: Platform.isWindows);
    return DocumentOutputException(issue);
  }
  return const DocumentOutputException(OutputIssue.outputFailure);
}

/// The callback supplies points, not millimeters; ignore hardware margins but
/// never change the authored physical width/height or orientation.
bool documentPrintFormatMatches(PdfPageFormat requested, PdfPageFormat pinned) =>
  requested.width.isFinite && requested.height.isFinite &&
  (requested.width - pinned.width).abs() <= .5 &&
  (requested.height - pinned.height).abs() <= .5;

/// Native Windows same-volume publish, without a check-then-overwrite race.
/// No COPY_ALLOWED: a non-atomic cross-volume fallback must fail.
void _windowsPublish(String source, String destination, bool overwrite) {
  final library = DynamicLibrary.open('kernel32.dll');
  final lastError = library.lookupFunction<Uint32 Function(), int Function()>('GetLastError');
  final move = library.lookupFunction<
    Int32 Function(Pointer<Utf16>, Pointer<Utf16>, Uint32),
    int Function(Pointer<Utf16>, Pointer<Utf16>, int)>('MoveFileExW');
  final from = source.toNativeUtf16();
  final to = destination.toNativeUtf16();
  try {
    const writeThrough = 8, replaceExisting = 1;
    if (move(from, to, writeThrough | (overwrite ? replaceExisting : 0)) == 0) {
      final code = lastError();
      throw DocumentOutputException(documentWindowsFileIssue(code));
    }
  } finally {
    calloc.free(from);
    calloc.free(to);
  }
}

/// Only the already validated bytes are passed across native boundaries.
/// Android SAF providers do not offer a transactional replace guarantee via
/// FilePicker; the picker owns its document/overwrite/cancellation semantics.
/// Windows uses a selected directory and an explicit safe name/overwrite flag.
final class DocumentNativeOutputPlatform implements DocumentOutputPlatform {
  const DocumentNativeOutputPlatform();

  static const maxNativeBytes = 32 * 1024 * 1024;
  static const maxRetainedShares = 4;
  // No recipient-completion callback exists. Keep source artifacts even
  // after ambiguous handoff; process-local bound prevents unlimited growth.
  static final _externalShares = <DocumentPdfArtifact>[];
  static bool _nativeBusy = false;

  static bool get canSave => Platform.isAndroid || Platform.isWindows;
  // Windows package support is documented, but not verified on the supported
  // older Windows versions; use Save + manual share there, until native QA.
  static bool get canShare => Platform.isAndroid;

  @override
  Future<DocumentOutputCapabilities> capabilities() async {
    var print = false;
    if (canSave) {
      try { print = (await Printing.info()).canPrint; }
      catch (_) { /* capability unknown: fail closed */ }
    }
    return DocumentOutputCapabilities(save: canSave,
      share: canShare && _externalShares.length < maxRetainedShares, print: print,
      retainedShares: _externalShares.length);
  }

  Future<T> _exclusive<T>(Future<T> Function() run) async {
    if (_nativeBusy) throw const DocumentOutputException(OutputIssue.outputBusy);
    _nativeBusy = true;
    try { return await run(); }
    catch (error, stack) { Error.throwWithStackTrace(_nativeFailure(error), stack); }
    finally { _nativeBusy = false; }
  }

  Future<Uint8List> _bytes(DocumentActionRequest request, DocumentPdfArtifact artifact) async {
    request.check();
    if (artifact.byteLength > maxNativeBytes) {
      throw const DocumentOutputException(OutputIssue.resourceLimit);
    }
    if (await artifact.file.length() != artifact.byteLength) {
      throw const DocumentOutputException(OutputIssue.outputFailure);
    }
    request.check();
    final bytes = await artifact.file.readAsBytes();
    request.check();
    if (bytes.length != artifact.byteLength) {
      throw const DocumentOutputException(OutputIssue.outputFailure);
    }
    return bytes;
  }

  @override
  Future<DocumentActionResult> save(DocumentActionRequest request, DocumentPdfArtifact artifact) =>
    _exclusive(() async {
      request.check();
      final name = validateDocumentFileName(request.fileName);
      if (Platform.isAndroid) {
        // An explicit replace request cannot be guaranteed by SAF.
        if (request.overwrite) throw const DocumentOutputException(OutputIssue.unsupported);
        // Native picker may commit after Dart cancellation. Do not label a
        // committed external document as cancelled; scope check before launch.
        final bytes = await _bytes(request, artifact);
        request.check();
        final location = await FilePicker.saveFile(fileName: name,
          bytes: bytes, mimeType: 'application/pdf');
        return location == null
          ? const DocumentActionResult(DocumentOutputOutcome.dismissed)
          : DocumentActionResult(DocumentOutputOutcome.saved, savedLocation: location.toString());
      }
      if (!Platform.isWindows) {
        throw const DocumentOutputException(OutputIssue.unsupported);
      }
      final picked = await FilePicker.pickDirectory();
      request.check();
      if (picked == null) return const DocumentActionResult(DocumentOutputOutcome.dismissed);
      if (picked.scheme != 'file') throw const DocumentOutputException(OutputIssue.unsupported);
      final directory = Directory(picked.toFilePath(windows: true));
      return saveToWindowsDirectory(request, artifact, directory);
    });

  /// Testable filesystem seam; no picker or alternate PDF generation.
  /// Native API above owns exclusive invocation and the borrowed artifact.
  static Future<DocumentActionResult> saveToWindowsDirectory(
    DocumentActionRequest request, DocumentPdfArtifact artifact, Directory directory,
  ) async {
    request.check();
    if (!Platform.isWindows) throw const DocumentOutputException(OutputIssue.unsupported);
    if (request.target != DocumentOutputTarget.save && request.target != DocumentOutputTarget.quickPdf) {
      throw const DocumentOutputException(OutputIssue.invalidInput);
    }
    final name = validateDocumentFileName(request.fileName);
    if (!await directory.exists() || !p.isAbsolute(directory.path)) {
      throw const DocumentOutputException(OutputIssue.outputFailure);
    }
    final destination = p.join(directory.path, name);
    final staging = await directory.createTemp('.transity-output-');
    DocumentOutputException? failure;
    DocumentActionResult? committed;
    var cleanupPending = false;
    try {
      final part = File(p.join(staging.path, 'document.part'));
      final output = await part.open(mode: FileMode.write);
      try {
        await for (final bytes in artifact.file.openRead()) {
          request.check();
          await output.writeFrom(bytes);
        }
        await output.flush();
      } finally { await output.close(); }
      if (await part.length() != artifact.byteLength) {
        throw const DocumentOutputException(OutputIssue.outputFailure);
      }
      request.check();
      _windowsPublish(part.path, destination, request.overwrite);
      committed = DocumentActionResult(DocumentOutputOutcome.saved, savedLocation: destination);
    } catch (error) {
      failure = _nativeFailure(error);
    } finally {
      // A failed cleanup is independent of publication. Never remove the
      // destination as rollback, and do not invite a duplicate Save.
      try { await staging.delete(recursive: true); }
      catch (_) { cleanupPending = true; }
    }
    if (failure != null) throw cleanupPending ? failure.withCleanupPending() : failure;
    return cleanupPending ? committed!.withCleanupPending() : committed!;
  }

  @override
  Future<DocumentActionResult> share(DocumentActionRequest request, DocumentPdfArtifact artifact) async {
    var retained = false;
    try {
      return await _exclusive(() async {
        request.check();
        if (!canShare) throw const DocumentOutputException(OutputIssue.unsupported);
        if (_externalShares.length >= maxRetainedShares) {
          throw const DocumentOutputException(OutputIssue.resourceLimit);
        }
        // Retain before launch. Even an exception may mean partial handoff.
        // The plugin may additionally copy into its own OS-evictable cache.
        _externalShares.add(artifact);
        retained = true;
        final result = await SharePlus.instance.share(ShareParams(
          files: [XFile(artifact.file.path, mimeType: 'application/pdf')],
          fileNameOverrides: [validateDocumentFileName(request.fileName)]));
        final outcome = switch (result.status) {
          ShareResultStatus.success => DocumentOutputOutcome.shareInvoked,
          ShareResultStatus.dismissed => DocumentOutputOutcome.dismissed,
          ShareResultStatus.unavailable => DocumentOutputOutcome.shareUnknown,
        };
        return DocumentActionResult(outcome, retainedExternalFile: true);
      });
    } catch (error) {
      final failure = _nativeFailure(error);
      if (!retained && !await DocumentOutputApi.disposeInternalArtifact(artifact)) {
        throw failure.withCleanupPending();
      }
      rethrow;
    }
  }

  /// Explicit only: caller must establish no external recipient still needs
  /// these files. Never called on Preview dispose or a new share automatically.
  /// Does not control plugin caches, OS eviction or recovery after process death.
  static Future<void> releaseSharesAfterConfirmedConsumption() async {
    if (_nativeBusy || DocumentOutputApi.exportReserved) {
      throw const DocumentOutputException(OutputIssue.outputBusy);
    }
    _nativeBusy = true;
    try {
      while (_externalShares.isNotEmpty) {
        await _externalShares.first.dispose();
        _externalShares.removeAt(0);
      }
    } finally { _nativeBusy = false; }
  }

  @override
  Future<DocumentActionResult> print(DocumentActionRequest request, DocumentPdfArtifact artifact) =>
    _exclusive(() async {
      request.check();
      final info = await Printing.info();
      request.check();
      if (!info.canPrint) throw const DocumentOutputException(OutputIssue.unsupported);
      final indices = request.selection.indices(request.plan.pageCount, 1000);
      final first = await request.plan.page(indices.first, request.cancellation);
      final width = first.widthMm * 72 / 25.4, height = first.heightMm * 72 / 25.4;
      // Native layout callback has one paper format. Do not print mixed sizes
      // through a single OS job until that capability is independently proven.
      for (final index in indices.skip(1)) {
        request.check();
        final page = await request.plan.page(index, request.cancellation);
        if (page.widthMm != first.widthMm || page.heightMm != first.heightMm) {
          throw const DocumentOutputException(OutputIssue.unsupported);
        }
      }
      final bytes = await _bytes(request, artifact);
      final format = PdfPageFormat(width, height, marginAll: 0);
      Printer? selected;
      final fingerprint = request.useSavedPrinter
        ? await request.preferenceAccess?.preferences.readPrinter() : null;
      request.check();
      if (fingerprint != null) {
        if (!info.canListPrinters || !info.directPrint) {
          throw const DocumentOutputException(OutputIssue.printerUnavailable);
        }
        final printers = await Printing.listPrinters();
        request.check();
        for (final printer in printers) {
          if (printer.isAvailable &&
              DocumentOutputPreferences.printerFingerprint(printer.url) == fingerprint) {
            selected = printer;
            break;
          }
        }
        if (selected == null) throw const DocumentOutputException(OutputIssue.printerUnavailable);
      }
      DocumentOutputException? callbackFailure;
      StackTrace? callbackStack;
      Future<Uint8List> layout(PdfPageFormat requested) async {
        try {
          request.check();
          // Paper mismatch must fail, not regenerate/reflow or rotate PDF.
          if (!documentPrintFormatMatches(requested, format)) {
            throw const DocumentOutputException(OutputIssue.paperMismatch);
          }
          return bytes;
        } on DocumentOutputException catch (error, stack) {
          callbackFailure ??= error;
          callbackStack ??= stack;
          rethrow;
        }
      }
      request.check();
      bool accepted;
      try {
        final jobName = validateDocumentFileName(request.fileName);
        accepted = selected == null
          ? await Printing.layoutPdf(name: jobName, onLayout: layout,
              format: format, dynamicLayout: info.dynamicLayout, usePrinterSettings: false)
          : await Printing.directPrintPdf(printer: selected, name: jobName,
              onLayout: layout, format: format, dynamicLayout: info.dynamicLayout, usePrinterSettings: false);
      } catch (_) {
        if (callbackFailure != null) {
          Error.throwWithStackTrace(callbackFailure!, callbackStack!);
        }
        rethrow;
      }
      if (callbackFailure != null) {
        Error.throwWithStackTrace(callbackFailure!, callbackStack!);
      }
      return DocumentActionResult(accepted ? DocumentOutputOutcome.printAccepted :
        DocumentOutputOutcome.dismissed);
    });
}
