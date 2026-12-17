import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:transit/modules/document_layout/domain/document_output_contract.dart';

import 'document_offscreen_renderer.dart';
import 'document_output_io_issue.dart';

/// The PDF consumes the pinned plan; it never measures or paginates again.
enum DocumentPdfJobState {
  idle,
  running,
  succeeded,
  cancelled,
  failed,
  disposed,
}

/// One-based inclusive selection; original page numbers are already painted.
final class DocumentPdfPageRange {
  const DocumentPdfPageRange.all() : first = null, last = null;
  const DocumentPdfPageRange.single(int page) : first = page, last = page;
  const DocumentPdfPageRange.between(int this.first, int this.last);
  final int? first, last;

  List<int> indices(int pageCount, int maxPages) {
    final start = first ?? 1;
    final end = last ?? pageCount;
    if (start < 1 || end < start || end > pageCount) {
      throw const DocumentOutputException(OutputIssue.invalidPage);
    }
    if (end - start + 1 > maxPages) {
      throw const DocumentOutputException(OutputIssue.resourceLimit);
    }
    return List.generate(
      end - start + 1,
      (i) => start + i - 1,
      growable: false,
    );
  }
}

/// Bounds page count, file size and RGB row scratch memory. One RGBA page
/// is leased from the renderer; RGB rows are compressed directly to disk.
/// The existing maxRetainedRgbBytes setting limits scratch space, not the
/// sum of pages. This is not a measured peak RSS guarantee.
final class DocumentPdfLimits {
  const DocumentPdfLimits({
    this.maxPages = 1000,
    this.maxRetainedRgbBytes = 96 * 1024 * 1024,
    this.maxFileBytes = 128 * 1024 * 1024,
  });
  final int maxPages, maxRetainedRgbBytes, maxFileBytes;

  void validate() {
    if (maxPages < 1 ||
        maxPages > 1000 ||
        maxRetainedRgbBytes < 1 ||
        maxRetainedRgbBytes > 96 * 1024 * 1024 ||
        maxFileBytes < 1 ||
        maxFileBytes > 128 * 1024 * 1024) {
      throw const DocumentOutputException(OutputIssue.invalidInput);
    }
  }
}

final class DocumentPdfProgress {
  const DocumentPdfProgress(
    this.stage,
    this.renderedPages,
    this.preparedPages,
    this.totalPages,
  );
  final OutputStage stage;

  /// Actual raster leases returned; prepared means written to the temporary
  /// file. Only finish means a validated complete file.
  final int renderedPages, preparedPages, totalPages;
}

/// Successful result owns its unique temporary directory. Consumer must keep
/// it until done, then dispose it. This is not a user-visible Save destination.
/// No business identifiers are included in filenames.
final class DocumentPdfArtifact {
  DocumentPdfArtifact._(
    this.file,
    this._directory,
    this.dpi,
    Iterable<int> originalPages,
    this.byteLength,
  ) : originalPages = List.unmodifiable(originalPages);
  final File file;
  final Directory _directory;
  final int dpi, byteLength;
  final List<int> originalPages;
  Future<void>? _disposal;
  Future<void> dispose() => _disposal ??= _delete();

  Future<void> _delete() async {
    try {
      if (await _directory.exists()) await _directory.delete(recursive: true);
    } catch (_) {
      _disposal = null; // allow cleanup retry
      throw const DocumentOutputException(OutputIssue.outputFailure);
    }
  }
}

/// One in-flight job per instance. The caller owns the borrowed immutable
/// plan, including closing it after all preview/PDF consumers finish.
/// Cancel before replacing selection/template; dispose permanently invalidates
/// this runner. A successful artifact is transferred, not silently retained.
final class DocumentPdfJob {
  DocumentPdfJob({
    required this.renderer,
    this.limits = const DocumentPdfLimits(),
    this.temporaryRoot,
    this.onProgress,
  });

  final DocumentOffscreenRenderer renderer;
  final DocumentPdfLimits limits;
  final Directory? temporaryRoot;
  final void Function(DocumentPdfProgress)? onProgress;
  DocumentPdfJobState _state = DocumentPdfJobState.idle;
  DocumentPdfJobState get state => _state;
  DocumentPdfProgress? _progress;
  DocumentPdfProgress? get progress => _progress;
  OutputIssue? _failure;
  OutputIssue? get failure => _failure;
  OutputCancellation? _active;
  bool _disposed = false;

  void cancel() => _active?.cancel();

  void dispose() {
    _disposed = true;
    cancel();
    _state = DocumentPdfJobState.disposed;
  }

  void _report(
    OutputStage stage,
    int rendered,
    int prepared,
    int total,
    OutputCancellation cancellation,
  ) {
    cancellation.check();
    final event = DocumentPdfProgress(stage, rendered, prepared, total);
    _progress = event;
    onProgress?.call(event);
    cancellation.check();
  }

  Future<DocumentPdfArtifact> run(
    DocumentOutputPlan plan, {
    DocumentPdfPageRange selection = const DocumentPdfPageRange.all(),
    int? dpi,
    OutputCancellation? cancellation,
  }) async {
    if (_disposed || _active != null) {
      throw const DocumentOutputException(OutputIssue.invalidInput);
    }
    final token = cancellation ?? OutputCancellation();
    _active = token;
    _state = DocumentPdfJobState.running;
    _failure = null;
    _progress = null;
    Directory? workspace;
    var transferred = false;
    DocumentOutputException? primaryFailure;
    StackTrace? primaryStack;
    int? activePage;
    try {
      _report(OutputStage.resolve, 0, 0, 0, token);
      limits.validate();
      plan.request.input.requireComplete();
      final quality =
          dpi ??
          (plan.request.options.purpose == OutputPurpose.preview
              ? 300
              : plan.request.options.rasterDpi);
      if (!DocumentOutputOptions.supportedDpi.contains(quality)) {
        throw const DocumentOutputException(OutputIssue.invalidInput);
      }
      final indices = selection.indices(plan.pageCount, limits.maxPages);
      _report(OutputStage.layout, 0, 0, indices.length, token);
      // Layout stage here verifies the already-final plan, never reflows it.
      // Preflight one raster and one RGB row, never sum uncompressed pages.
      final geometry = <_PdfGeometry>[];
      for (final index in indices) {
        activePage = index;
        token.check();
        final page = await plan.page(index, token);
        token.check();
        if (page.index != index) {
          throw DocumentOutputException(
            OutputIssue.invalidPage,
            pageIndex: index,
          );
        }
        final size = DocumentRasterSize.forPage(page, quality);
        if (size.width * 3 > limits.maxRetainedRgbBytes) {
          throw DocumentOutputException(
            OutputIssue.resourceLimit,
            pageIndex: index,
          );
        }
        geometry.add(
          _PdfGeometry(
            page.index,
            page.widthMm * 72 / 25.4,
            page.heightMm * 72 / 25.4,
            size.width,
            size.height,
          ),
        );
      }
      token.check();
      activePage = null;
      final root = temporaryRoot ?? await getTemporaryDirectory();
      token.check();
      workspace = await root.createTemp('transity-pdf-');
      token.check();
      final partial = File(p.join(workspace.path, 'document.part'));
      final finalFile = File(p.join(workspace.path, 'document.pdf'));
      final objects = <int>[];
      var rendered = 0;
      var prepared = 0;
      final output = await partial.open(mode: FileMode.write);
      try {
        final stream = _RasterPdfWriter(output, limits.maxFileBytes, token);
        for (final g in geometry) {
          activePage = g.index;
          plan.request.input.requireComplete();
          _report(OutputStage.render, rendered, prepared, indices.length, token);
          final raster = await renderer.render(plan, g.index,
            cancellation: token, dpi: quality);
          try {
            if (raster.page.index != g.index ||
                raster.page.widthMm * 72 / 25.4 != g.width ||
                raster.page.heightMm * 72 / 25.4 != g.height ||
                raster.size.width != g.pixelWidth ||
                raster.size.height != g.pixelHeight) {
              throw DocumentOutputException(OutputIssue.staleInput, pageIndex: g.index);
            }
            rendered++;
            _report(OutputStage.encode, rendered, prepared, indices.length, token);
            objects.add(await stream.addPage(g, raster, limits.maxRetainedRgbBytes));
            prepared++;
          } finally {
            raster.dispose();
          }
          _report(OutputStage.encode, rendered, prepared, indices.length, token);
          await Future<void>.delayed(Duration.zero);
          token.check();
        }
        activePage = null;
        plan.request.input.requireComplete();
        stream.finish(objects);
        token.check();
        await output.flush();
      } finally {
        await output.close();
      }
      token.check();
      final length = await _verifyWrittenPdf(
        partial,
        2,
        objects,
        geometry,
        limits.maxFileBytes,
        token,
      );
      token.check();
      plan.request.input.requireComplete();
      // The observer may cancel here; never publish before that check.
      _report(OutputStage.finish, rendered, prepared, indices.length, token);
      await partial.rename(finalFile.path);
      token.check();
      final artifact = DocumentPdfArtifact._(
        finalFile,
        workspace,
        quality,
        indices.map((i) => i + 1),
        length,
      );
      transferred = true;
      _state = DocumentPdfJobState.succeeded;
      return artifact;
    } on DocumentOutputException catch (e, stack) {
      primaryFailure = e.withContext(stage: _progress?.stage.name, page: activePage);
      primaryStack = stack;
      _failure = e.issue;
      _state = _disposed
          ? DocumentPdfJobState.disposed
          : (e.issue == OutputIssue.cancelled
                ? DocumentPdfJobState.cancelled
                : DocumentPdfJobState.failed);
      Error.throwWithStackTrace(primaryFailure, stack);
    } catch (error, stack) {
      final issue = token.isCancelled
          ? OutputIssue.cancelled
          : error is FileSystemException
              ? documentFileSystemIssue(error.osError?.errorCode, windows: Platform.isWindows)
              : OutputIssue.outputFailure;
      _failure = issue;
      _state = _disposed
          ? DocumentPdfJobState.disposed
          : (issue == OutputIssue.cancelled
                ? DocumentPdfJobState.cancelled
                : DocumentPdfJobState.failed);
      primaryFailure = DocumentOutputException(issue, causeType: error.runtimeType.toString(),
        operationStage: _progress?.stage.name, pageIndex: activePage);
      primaryStack = stack;
      Error.throwWithStackTrace(primaryFailure, stack);
    } finally {
      try {
        if (!transferred && workspace != null && await workspace.exists()) {
          await workspace.delete(recursive: true);
        }
      } catch (_) {
        final failure =
            primaryFailure ??
            const DocumentOutputException(OutputIssue.outputFailure);
        _failure = failure.issue;
        _state = _disposed
            ? DocumentPdfJobState.disposed
            : (failure.issue == OutputIssue.cancelled
                  ? DocumentPdfJobState.cancelled
                  : DocumentPdfJobState.failed);
        Error.throwWithStackTrace(failure.withCleanupPending(), primaryStack ?? StackTrace.current);
      } finally {
        _active = null;
      }
    }
  }
}

final class _PdfGeometry {
  const _PdfGeometry(
    this.index,
    this.width,
    this.height,
    this.pixelWidth,
    this.pixelHeight,
  );
  final int index, pixelWidth, pixelHeight;
  final double width, height;
}

/// Flutter rawRgba is premultiplied alpha. Composite onto white paper;
/// preserve all opaque RGB samples exactly. The scratch row is reused.
void documentCompositePremultipliedRgba(
    Uint8List rgba, int offset, Uint8List rgb, int pixels) {
  for (var i = offset, j = 0; j < pixels * 3; i += 4, j += 3) {
    final white = 255 - rgba[i + 3];
    for (var c = 0; c < 3; c++) {
      final value = rgba[i + c] + white;
      rgb[j + c] = value > 255 ? 255 : value;
    }
  }
}

/// A bounded lossless raster PDF 1.4 serializer consuming the existing
/// immutable plan and renderer. Each page is written immediately, at its
/// exact MediaBox and selected DPI, without retaining a raw RGB page graph.
/// The independent xref and MediaBox verifier still runs before publication.
final class _RasterPdfWriter {
  _RasterPdfWriter(this.file, this.limit, this.token) {
    _text('%PDF-1.4\n%\xE2\xE3\xCF\xD3\n');
    _object(1, '<< /Type /Catalog /Pages 2 0 R >>');
  }
  final RandomAccessFile file;
  final int limit;
  final OutputCancellation token;
  final _offsets = <int, int>{};
  int _length = 0;
  int _next = 3;

  void _bytes(List<int> bytes) {
    token.check();
    if (_length + bytes.length > limit) {
      throw const DocumentOutputException(OutputIssue.resourceLimit);
    }
    file.writeFromSync(bytes);
    _length += bytes.length;
  }

  void _text(String value) => _bytes(latin1.encode(value));

  void _begin(int id) {
    if (_offsets.containsKey(id)) {
      throw const DocumentOutputException(OutputIssue.outputFailure);
    }
    _offsets[id] = _length;
    _text('$id 0 obj\n');
  }

  void _object(int id, String body) {
    _begin(id);
    _text('$body\nendobj\n');
  }

  Future<int> addPage(_PdfGeometry g, DocumentRasterPage raster, int scratchLimit) async {
    final data = await raster.image.toByteData(format: ui.ImageByteFormat.rawRgba);
    token.check();
    if (data == null || data.lengthInBytes != raster.size.rgbaBytes) {
      throw DocumentOutputException(OutputIssue.outputFailure,
        pageIndex: g.index, causeType: 'InvalidRgbaBuffer');
    }
    final rgba = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    final rowBytes = g.pixelWidth * 3;
    if (rowBytes > scratchLimit) {
      throw DocumentOutputException(OutputIssue.resourceLimit, pageIndex: g.index);
    }
    final row = Uint8List(rowBytes);
    final pageId = _next++, contentId = _next++, imageId = _next++, lengthId = _next++;
    final width = g.width.toStringAsFixed(8), height = g.height.toStringAsFixed(8);
    _object(pageId, '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 $width $height] '
      '/Resources << /XObject << /Im0 $imageId 0 R >> >> /Contents $contentId 0 R >>');
    final commands = 'q\n$width 0 0 $height 0 0 cm\n/Im0 Do\nQ\n';
    _begin(contentId);
    _text('<< /Length ' + commands.length.toString() + ' >>\nstream\n');
    _text(commands);
    _text('endstream\nendobj\n');

    _begin(imageId);
    _text('<< /Type /XObject /Subtype /Image /Width ' + g.pixelWidth.toString() +
      ' /Height ' + g.pixelHeight.toString() + ' /ColorSpace /DeviceRGB /BitsPerComponent 8 '
      '/Filter /FlateDecode /Length $lengthId 0 R >>\nstream\n');
    final begin = _length;
    final encoder = ZLibEncoder().startChunkedConversion(_PdfByteSink(_bytes));
    for (var y = 0; y < g.pixelHeight; y++) {
      token.check();
      documentCompositePremultipliedRgba(rgba, y * g.pixelWidth * 4, row, g.pixelWidth);
      encoder.add(row);
      if (y % 128 == 127) {
        await Future<void>.delayed(Duration.zero);
        token.check();
      }
    }
    encoder.close();
    final compressedLength = _length - begin;
    _text('\nendstream\nendobj\n');
    _object(lengthId, '$compressedLength');
    return pageId;
  }

  void finish(List<int> pageIds) {
    final kids = pageIds.map((id) => '$id 0 R').join(' ');
    _object(2, '<< /Type /Pages /Count ' + pageIds.length.toString() + ' /Kids [$kids] >>');
    final xref = _length;
    _text('xref\n0 $_next\n0000000000 65535 f \n');
    for (var id = 1; id < _next; id++) {
      final offset = _offsets[id];
      if (offset == null) throw const DocumentOutputException(OutputIssue.outputFailure);
      _text(offset.toString().padLeft(10, '0') + ' 00000 n \n');
    }
    _text('trailer\n<< /Size $_next /Root 1 0 R >>\nstartxref\n$xref\n%%EOF\n');
  }
}

final class _PdfByteSink implements Sink<List<int>> {
  _PdfByteSink(this.write);
  final void Function(List<int>) write;
  @override
  void add(List<int> data) => write(data);
  @override
  void close() {}
}

/// Bounded structural check of PDF 1.4 output: actual header,
/// trailer and xref, page tree count/order, each page dictionary and MediaBox.
/// Not a general PDF parser or a visual acceptance test.
Future<int> _verifyWrittenPdf(
  File file,
  int pagesId,
  List<int> pageIds,
  List<_PdfGeometry> geometry,
  int limit,
  OutputCancellation token,
) async {
  final reader = await file.open();
  const fail = DocumentOutputException(OutputIssue.outputFailure);
  try {
    final length = await reader.length();
    if (length < 64 || length > limit || pageIds.length != geometry.length) {
      throw fail;
    }
    String read(int start, int count) {
      token.check();
      reader.setPositionSync(start);
      final bytes = reader.readSync(count);
      if (bytes.length != count) throw fail;
      return latin1.decode(bytes);
    }

    if (!read(0, 8).startsWith('%PDF-1.')) throw fail;
    final tailLength = length < 1024 ? length : 1024;
    final tail = read(length - tailLength, tailLength);
    final match = RegExp(r'startxref\s+(\d+)\s+%%EOF\s*$').firstMatch(tail);
    if (match == null) throw fail;
    final xrefStart = int.parse(match.group(1)!);
    if (xrefStart < 8 ||
        xrefStart >= length ||
        length - xrefStart > 256 * 1024) {
      throw fail;
    }
    final xref = read(xrefStart, length - xrefStart).split('\n');
    if (xref.first.trim() != 'xref') throw fail;
    final offsets = <int, int>{};
    var i = 1;
    while (i < xref.length && xref[i].trim() != 'trailer') {
      final block = RegExp(r'^(\d+)\s+(\d+)$').firstMatch(xref[i++].trim());
      if (block == null) throw fail;
      final first = int.parse(block.group(1)!);
      final count = int.parse(block.group(2)!);
      if (count < 1 || i + count > xref.length) throw fail;
      for (var j = 0; j < count; j++) {
        final entry = RegExp(
          r'^(\d{10})\s+(\d{5})\s+([nf])$',
        ).firstMatch(xref[i++].trim());
        if (entry == null) throw fail;
        if (entry.group(3) == 'n') {
          final offset = int.parse(entry.group(1)!);
          if (offset < 8 ||
              offset >= xrefStart ||
              offsets.containsKey(first + j))
            throw fail;
          offsets[first + j] = offset;
        }
      }
    }
    if (i >= xref.length || !xref.skip(i).join('\n').contains('/Root'))
      throw fail;
    String dictionary(int id) {
      final offset = offsets[id];
      if (offset == null) throw fail;
      final available = xrefStart - offset;
      final chunk = read(offset, available < 65536 ? available : 65536);
      if (!chunk.startsWith('$id 0 obj\n')) throw fail;
      final end = chunk.indexOf('endobj');
      if (end < 0) throw fail;
      return chunk.substring(0, end);
    }

    final tree = dictionary(pagesId);
    final count = RegExp(r'/Count\s*(\d+)').firstMatch(tree);
    final kids = RegExp(r'/Kids\s*\[([^\]]*)\]').firstMatch(tree);
    if (!RegExp(r'/Type\s*/Pages\b').hasMatch(tree) ||
        count == null ||
        int.parse(count.group(1)!) != pageIds.length ||
        kids == null)
      throw fail;
    final actual = RegExp(
      r'(\d+)\s+0\s+R',
    ).allMatches(kids.group(1)!).map((m) => int.parse(m.group(1)!)).toList();
    if (actual.length != pageIds.length) throw fail;
    for (var j = 0; j < actual.length; j++) {
      token.check();
      if (actual[j] != pageIds[j]) throw fail;
      final page = dictionary(actual[j]);
      final box = RegExp(r'/MediaBox\s*\[([^\]]*)\]').firstMatch(page);
      if (!RegExp(r'/Type\s*/Page\b').hasMatch(page) ||
          !page.contains('/Contents') ||
          !page.contains('/XObject') ||
          page.contains('/Rotate') ||
          box == null)
        throw fail;
      final points = box
          .group(1)!
          .trim()
          .split(RegExp(r'\s+'))
          .map(double.parse)
          .toList();
      if (points.length != 4 ||
          points.any((v) => !v.isFinite) ||
          points[0] != 0 ||
          points[1] != 0 ||
          (points[2] - geometry[j].width).abs() > 0.00002 ||
          (points[3] - geometry[j].height).abs() > 0.00002)
        throw fail;
    }
    return length;
  } finally {
    await reader.close();
  }
}
