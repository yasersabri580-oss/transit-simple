import 'dart:io';

import 'package:transit/core/preferences/document_output_preference_scope.dart';
import 'package:transit/core/preferences/document_output_preferences.dart';
import 'package:transit/modules/document_layout/domain/document_output_contract.dart';
import 'document_offscreen_renderer.dart';
import 'document_pdf_job.dart';

enum DocumentOutputTarget { preview, quickPdf, save, share, print }

enum DocumentOutputOutcome {
  previewReady,
  saved,
  shareInvoked,
  shareUnknown,
  printAccepted,
  dismissed,
}

/// The owner of the pinned plan must drain this API before close().
final class DocumentActionRequest {
  DocumentActionRequest({
    required this.plan,
    required this.target,
    required this.templateRevision,
    required this.cancellation,
    this.kind = 'generic',
    this.preferenceAccess,
    this.quality = const DocumentOutputQuality(),
    this.dpiOverride,
    this.selection = const DocumentPdfPageRange.all(),
    this.fileName = 'document.pdf',
    this.overwrite = false,
    this.useSavedPrinter = true,
  });

  final DocumentOutputPlan plan;
  final DocumentOutputTarget target;
  final String templateRevision, kind, fileName;
  final ActiveDocumentPreferences? preferenceAccess;
  final DocumentOutputQuality quality;
  final int? dpiOverride;
  final DocumentPdfPageRange selection;
  final OutputCancellation cancellation;
  final bool overwrite, useSavedPrinter;

  void check() {
    cancellation.check();
    preferenceAccess?.check();
    plan.request.input.requireComplete();
    quality.validate();
    if (templateRevision != plan.request.templateRevision ||
        !documentPreferenceKinds.contains(kind) ||
        plan.pageCount < 1 ||
        (dpiOverride != null &&
            !DocumentOutputOptions.supportedDpi.contains(dpiOverride))) {
      throw const DocumentOutputException(OutputIssue.invalidInput);
    }
    selection.indices(plan.pageCount, 1000);
  }

  Future<int> resolveDpi() async {
    check();
    final purpose = switch (target) {
      DocumentOutputTarget.preview => OutputPurpose.preview,
      DocumentOutputTarget.print => OutputPurpose.print,
      _ => OutputPurpose.pdf,
    };
    final resolved =
        dpiOverride ??
        (preferenceAccess != null
            ? await preferenceAccess!.preferences.resolveDpi(
                purpose,
                kind: kind,
              )
            : (purpose == OutputPurpose.preview
                  ? quality.previewDpi
                  : purpose == OutputPurpose.print
                  ? 300
                  : quality.pdfDpi));
    check();
    return resolved;
  }
}

/// Results never assert physical printing or recipient delivery. A completed
/// external handoff cannot be retracted by cancellation or a scope change.
final class DocumentActionResult {
  const DocumentActionResult(
    this.outcome, {
    this.savedLocation,
    this.retainedExternalFile = false,
    this.cleanupPending = false,
  });
  final DocumentOutputOutcome outcome;
  final String? savedLocation;
  final bool retainedExternalFile, cleanupPending;

  DocumentActionResult withCleanupPending() => DocumentActionResult(
    outcome,
    savedLocation: savedLocation,
    retainedExternalFile: retainedExternalFile,
    cleanupPending: true,
  );
}

final class DocumentOutputCapabilities {
  const DocumentOutputCapabilities({
    required this.save,
    required this.share,
    required this.print,
    this.retainedShares = 0,
  });
  final bool save, share, print;
  final int retainedShares;
}

/// Platform adapters borrow the validated artifact. When share starts the
/// adapter owns the file until external consumption can safely be released.
/// For other operations the API disposes the temporary artifact after use.
abstract interface class DocumentOutputPlatform {
  Future<DocumentOutputCapabilities> capabilities();
  Future<DocumentActionResult> save(
    DocumentActionRequest request,
    DocumentPdfArtifact artifact,
  );
  Future<DocumentActionResult> share(
    DocumentActionRequest request,
    DocumentPdfArtifact artifact,
  );
  Future<DocumentActionResult> print(
    DocumentActionRequest request,
    DocumentPdfArtifact artifact,
  );
}

/// Shared plan -> existing PDF job -> native adapter. No layout or PDF builder.
/// Preview returns a validated borrowed-plan entry; use the existing
/// DocumentPreviewSession/DocumentUnifiedPreview as its sole renderer.
final class DocumentOutputApi {
  DocumentOutputApi({
    required this.renderer,
    required this.platform,
    this.temporaryRoot,
  });
  final DocumentOffscreenRenderer renderer;
  final DocumentOutputPlatform platform;
  final Directory? temporaryRoot;
  bool _busy = false;
  bool get busy => _busy;
  // A single export reservation across all API instances in this isolate.
  // Native dialogs cannot be cancelled reliably once handed off; retain this
  // reservation until the adapter has actually returned and cleanup finishes.
  static bool _exportReserved = false;
  static bool get exportReserved => _exportReserved;
  static const _maxPendingCleanup = 4;
  static final _pendingCleanup = <DocumentPdfArtifact>[];

  /// Only internal, never externally handed-off artifacts enter this queue.
  /// Retry bounded, known ownership; no arbitrary cache/directory sweeping.
  static Future<bool> disposeInternalArtifact(
    DocumentPdfArtifact artifact,
  ) async {
    try {
      await artifact.dispose();
      _pendingCleanup.remove(artifact);
      return true;
    } catch (_) {
      if (!_pendingCleanup.contains(artifact)) _pendingCleanup.add(artifact);
      return false;
    }
  }

  static Future<void> _retryPendingCleanup() async {
    for (final artifact in List<DocumentPdfArtifact>.of(_pendingCleanup)) {
      await disposeInternalArtifact(artifact);
    }
    if (_pendingCleanup.length >= _maxPendingCleanup) {
      throw const DocumentOutputException(
        OutputIssue.resourceLimit,
        cleanupPending: true,
      );
    }
  }

  Future<DocumentActionResult> execute(
    DocumentActionRequest request, {
    void Function(DocumentPdfProgress)? onProgress,
  }) async {
    if (_busy) throw const DocumentOutputException(OutputIssue.outputBusy);
    final exports = request.target != DocumentOutputTarget.preview;
    if (exports && _exportReserved) {
      throw const DocumentOutputException(OutputIssue.outputBusy);
    }
    _busy = true;
    if (exports) _exportReserved = true;
    DocumentPdfJob? job;
    DocumentPdfArtifact? artifact;
    DocumentActionResult? result;
    DocumentOutputException? failure;
    StackTrace? failureStack;
    var shareOwnsArtifact = false;
    var cleanupPending = false;
    var stage = 'resolve';
    try {
      request.check();
      if (!exports) {
        result = const DocumentActionResult(DocumentOutputOutcome.previewReady);
      } else {
        await _retryPendingCleanup();
        request.check();
        final caps = await platform.capabilities();
        request.check();
        final supported = switch (request.target) {
          DocumentOutputTarget.quickPdf ||
          DocumentOutputTarget.save => caps.save,
          DocumentOutputTarget.share => caps.share,
          DocumentOutputTarget.print => caps.print,
          DocumentOutputTarget.preview => true,
        };
        if (!supported)
          throw const DocumentOutputException(OutputIssue.unsupported);
        final dpi = await request.resolveDpi();
        job = DocumentPdfJob(
          renderer: renderer,
          temporaryRoot: temporaryRoot,
          onProgress: (p) {
            request.check();
            onProgress?.call(p);
          },
        );
        stage = 'encode';
        artifact = await job.run(
          request.plan,
          dpi: dpi,
          selection: request.selection,
          cancellation: request.cancellation,
        );
        request.check();
        stage = request.target.name;
        switch (request.target) {
          case DocumentOutputTarget.quickPdf:
          case DocumentOutputTarget.save:
            result = await platform.save(request, artifact);
          case DocumentOutputTarget.share:
            // The adapter owns cleanup even if the native handoff throws.
            // It must dispose before handoff or retain after possible handoff.
            shareOwnsArtifact = true;
            result = await platform.share(request, artifact);
          case DocumentOutputTarget.print:
            result = await platform.print(request, artifact);
          case DocumentOutputTarget.preview:
            throw const DocumentOutputException(OutputIssue.invalidInput);
        }
      }
    } on DocumentOutputException catch (e, stack) {
      failure = e.withContext(stage: stage);
      failureStack = stack;
    } catch (error, stack) {
      failure = DocumentOutputException(OutputIssue.outputFailure, causeType: error.runtimeType.toString(), operationStage: stage);
      failureStack = stack;
    } finally {
      try {
        if (artifact != null && !shareOwnsArtifact) {
          cleanupPending = !await disposeInternalArtifact(artifact);
        }
      } finally {
        job?.dispose();
        _busy = false;
        if (exports) _exportReserved = false;
      }
    }
    if (failure != null) {
      Error.throwWithStackTrace(cleanupPending ? failure.withCleanupPending() : failure, failureStack ?? StackTrace.current);
    }
    final completed = result!;
    return cleanupPending ? completed.withCleanupPending() : completed;
  }
}
