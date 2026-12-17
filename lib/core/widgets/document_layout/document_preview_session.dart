import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:transit/core/preferences/document_output_preferences.dart';
import 'package:transit/core/preferences/document_output_preference_scope.dart';
import 'document_output_api.dart';
import 'document_native_output_platform.dart';
import 'package:transit/modules/document_layout/domain/document_output_contract.dart';
import 'package:transit/modules/document_layout/domain/document_failure_report.dart';
import 'document_offscreen_renderer.dart';
import 'document_pdf_job.dart';

/// Cache owns this handle; the view acquires a separate clone.
final class DocumentPreviewImage {
  DocumentPreviewImage(this.image, this.widthMm, this.heightMm, {this.rasterDpi});
  final int? rasterDpi;
  final ui.Image image;
  final double widthMm, heightMm;
  int get bytes => image.width * image.height * 4;
  void dispose() => image.dispose();
}

/// Owns the pinned plan. Always use close(), not dispose().
/// All render and export operations are serialized on the same renderer.
final class DocumentPreviewSession extends ChangeNotifier {
  DocumentPreviewSession({
    required this.plan,
    required this.renderer,
    this.temporaryRoot,
    this.quality = const DocumentOutputQuality(),
    this.preferenceAccess,
    this.documentKind = 'generic',
    this.onDiagnostic,
    this.outputPlatform = const DocumentNativeOutputPlatform(),
  }) {
    quality.validate();
    preferenceAccess?.check();
    preferenceAccess?.auth.addListener(_scopeChanged);
    if (!plan.request.input.isCurrent || plan.pageCount < 1) {
      _error = OutputIssue.unsupported;
    } else if (!plan.request.input.canRender) {
      _error = OutputIssue.incompleteCoverage;
    } else {
      _schedule();
    }
  }
  final DocumentOutputPlan plan;
  final DocumentOffscreenRenderer renderer;
  // Test injection; normal preview uses the application temporary directory.
  final Directory? temporaryRoot;
  final DocumentOutputQuality quality;
  final ActiveDocumentPreferences? preferenceAccess;
  final String documentKind;
  final ValueChanged<String>? onDiagnostic;
  final DocumentOutputPlatform outputPlatform;
  late final DocumentOutputApi _outputApi = DocumentOutputApi(
    renderer: renderer,
    platform: outputPlatform,
    temporaryRoot: temporaryRoot,
  );
  DocumentOutputCapabilities? _capabilities;
  DocumentOutputCapabilities? get capabilities => _capabilities;
  DocumentActionResult? _actionResult;
  DocumentActionResult? get actionResult => _actionResult;
  int _capabilityRevision = 0;
  bool _scopeInvalidated = false,
      _cleanupPending = false,
      _lateNativeOutcome = false;
  bool get cleanupPending => _cleanupPending;
  bool get lateNativeOutcome => _lateNativeOutcome;
  bool get _scopeCurrent =>
      !_scopeInvalidated &&
      preferenceAccess?.isCurrent != false &&
      plan.request.input.isCurrent;
  bool _clearingShares = false;
  bool get clearingShares => _clearingShares;

  void _scopeChanged() {
    if (_closed || _scopeCurrent) return;
    _scopeInvalidated = true;
    _capabilityRevision++;
    _capabilities = null;
    _renderToken?.cancel();
    _pdfToken?.cancel();
    _actionResult = null;
    _pdfCompleted = false;
    _error = OutputIssue.staleInput;
    _wanted.clear();
    _thumbErrors.clear();
    _clearImages();
    _changed();
  }

  /// Immediate invalidation before a route begins closing. close() still owns
  /// draining and disposal; do not publish results during the closing animation.
  void invalidate() {
    if (_closed || _scopeInvalidated) return;
    _scopeInvalidated = true;
    _scopeChanged();
  }

  void _diagnostic(Object error, StackTrace stack, String stage, {int? pageIndex}) {
    if (_closed || !_scopeCurrent) return;
    onDiagnostic?.call(documentFailureReport(error, stack, stage: stage, request: plan.request, pageIndex: pageIndex));
  }

  void _recordExportFailure(Object error, StackTrace stack, String stage) {
    if (_closed || !_scopeCurrent) return;
    _diagnostic(error, stack, stage);
    _pdfError = error is DocumentOutputException
        ? error.issue
        : OutputIssue.outputFailure;
    _invalidFileName = error is DocumentOutputException &&
        error.causeType == 'InvalidDocumentFilename';
    _cleanupPending = error is DocumentOutputException && error.cleanupPending;
  }

  Future<void> refreshOutputCapabilities() async {
    if (_closed || !_scopeCurrent) return;
    final revision = ++_capabilityRevision;
    _capabilities = null;
    _changed();
    try {
      final value = await outputPlatform.capabilities();
      if (!_closed && revision == _capabilityRevision && _scopeCurrent) {
        _capabilities = value;
        _changed();
      }
    } catch (error, stack) {
      if (!_closed && _scopeCurrent && revision == _capabilityRevision) {
        _diagnostic(error, stack, 'outputCapabilities');
        _capabilities = const DocumentOutputCapabilities(
          save: false,
          share: false,
          print: false,
        );
        _changed();
      }
    }
  }

  int get dpi => current?.rasterDpi ?? quality.previewDpi;
  int get requestedPreviewDpi => quality.previewDpi;
  int get pdfDpi => quality.pdfDpi;
  static const maxFullImages = 3;
  static const maxFullBytes = 24 * 1024 * 1024;
  static const maxThumbnails = 20;
  static const maxThumbnailAxis = 160;
  static const maxThumbnailDemand = 12;

  /// Screen cache resolution is independent of the exact PDF DPI.
  static int previewDpiForPage(DocumentOutputPage page, int requested) {
    if (!DocumentOutputOptions.supportedDpi.contains(requested)) {
      throw const DocumentOutputException(OutputIssue.invalidInput);
    }
    final candidates = DocumentOutputOptions.supportedDpi.where((d) => d <= requested).toList()
      ..sort((a, b) => b.compareTo(a));
    for (final candidate in candidates) {
      try {
        if (DocumentRasterSize.forPage(page, candidate).rgbaBytes <= maxFullBytes) return candidate;
      } on DocumentOutputException catch (e) {
        if (e.issue != OutputIssue.resourceLimit) rethrow;
      }
    }
    throw DocumentOutputException(OutputIssue.resourceLimit, pageIndex: page.index);
  }
  final _full = <int, DocumentPreviewImage>{};
  final _thumbs = <int, DocumentPreviewImage>{};
  final _wanted = <int>{};
  final _thumbErrors = <int, OutputIssue>{};
  int _index = 0;
  int get index => _index;
  int get pageCount => plan.pageCount;
  int get fullCacheCount => _full.length;
  int get thumbnailCacheCount => _thumbs.length;
  int get fullCacheBytes => _full.values.fold(0, (n, image) => n + image.bytes);
  DocumentPreviewImage? get current => _scopeCurrent ? _full[index] : null;
  DocumentPreviewImage? thumbnail(int i) => _scopeCurrent ? _thumbs[i] : null;
  OutputIssue? thumbnailError(int i) => _thumbErrors[i];
  OutputIssue? _error, _pdfError;
  OutputIssue? get error => _error;
  OutputIssue? get pdfError => _pdfError;
  bool _invalidFileName = false;
  String? get pdfErrorCode => _pdfError == null ? null :
      (_invalidFileName ? 'InvalidDocumentFilename' : _pdfError!.name);
  bool _closed = false, _exporting = false, _pdfCompleted = false;
  bool get exporting => _exporting || _clearingShares;
  bool get pdfCompleted => _pdfCompleted;
  DocumentPdfProgress? _pdfProgress;
  DocumentPdfProgress? get pdfProgress => _pdfProgress;
  OutputCancellation? _renderToken, _pdfToken;
  int? _renderIndex;
  bool _renderThumbnail = false;
  Future<void>? _work, _export, _closing;

  void _changed() {
    if (!_closed) notifyListeners();
  }

  void select(int i) {
    if (_closed ||
        !_scopeCurrent ||
        i < 0 ||
        i >= pageCount ||
        i == index ||
        !plan.request.input.isCurrent ||
        !plan.request.input.canRender)
      return;
    _index = i;
    _error = null;
    final cached = _full.remove(i);
    if (cached != null) _full[i] = cached;
    if (_renderIndex != i || _renderThumbnail) _renderToken?.cancel();
    _changed();
    _schedule();
  }

  void requestThumbnail(int i) {
    if (_closed || !_scopeCurrent || i < 0 || i >= pageCount) return;
    if (!_wanted.contains(i) && _wanted.length >= maxThumbnailDemand) return;
    _wanted.add(i);
    final cached = _thumbs.remove(i);
    if (cached != null) _thumbs[i] = cached;
    _schedule();
  }

  void releaseThumbnail(int i) {
    _wanted.remove(i);
    _thumbErrors.remove(i);
    if (_renderThumbnail && _renderIndex == i && i != index)
      _renderToken?.cancel();
  }

  void retry() {
    if (_closed || !_scopeCurrent || exporting) return;
    if (!plan.request.input.isCurrent ||
        pageCount < 1 ||
        !plan.request.input.canRender)
      return;
    _error = null;
    _thumbErrors.clear();
    _changed();
    _schedule();
  }

  void cancelRender() {
    if (_closed || !_scopeCurrent) return;
    _renderToken?.cancel();
    _error = OutputIssue.cancelled;
    _changed();
  }

  bool get _canWork =>
      !_closed &&
      _scopeCurrent &&
      !exporting &&
      _error == null &&
      plan.request.input.isCurrent &&
      pageCount > 0 &&
      plan.request.input.canRender;
  bool get _needsWork =>
      current == null ||
      _wanted.any(
        (i) => !_thumbs.containsKey(i) && !_thumbErrors.containsKey(i),
      );

  void _schedule() {
    if (!_canWork || !_needsWork || _work != null) return;
    _work = Future<void>.microtask(_drain).whenComplete(() {
      _work = null;
      _schedule();
    });
  }

  Future<void> _drain() async {
    while (_canWork && _needsWork) {
      final full = current == null;
      final target = full
          ? index
          : _wanted.firstWhere(
              (i) => !_thumbs.containsKey(i) && !_thumbErrors.containsKey(i),
            );
      final token = OutputCancellation();
      _renderToken = token;
      _renderIndex = target;
      _renderThumbnail = !full;
      DocumentRasterPage? raster;
      DocumentPreviewImage? large, small;
      try {
        final page = await plan.page(target, token);
        token.check();
        final renderDpi = previewDpiForPage(page, full ? requestedPreviewDpi : 96);
        final cached = _full[target];
        if (!full && cached != null) {
          // Keep a lease during async resampling.
          final clone = cached.image.clone();
          try {
            small = await _thumbnail(clone, cached.widthMm, cached.heightMm);
          } finally {
            clone.dispose();
          }
        } else {
          raster = await renderer.render(
            plan,
            target,
            cancellation: token,
            dpi: renderDpi,
          );
          token.check();
          if (full)
            large = DocumentPreviewImage(
              raster.image.clone(),
              raster.page.widthMm,
              raster.page.heightMm,
              rasterDpi: renderDpi,
            );
          if (!_thumbs.containsKey(target)) {
            small = await _thumbnail(
              raster.image,
              raster.page.widthMm,
              raster.page.heightMm,
            );
          }
        }
        token.check();
        if (!_closed &&
            _scopeCurrent &&
            !_exporting &&
            (full ? target == index : _wanted.contains(target))) {
          if (large != null) {
            _full.remove(target)?.dispose();
            _full[target] = large;
            large = null;
            while (_full.length > maxFullImages ||
                fullCacheBytes > maxFullBytes) {
              _full.remove(_full.keys.first)!.dispose();
            }
          }
          if (small != null) {
            _thumbs.remove(target)?.dispose();
            _thumbs[target] = small;
            small = null;
            while (_thumbs.length > maxThumbnails) {
              _thumbs
                  .remove(_thumbs.keys.firstWhere((i) => !_wanted.contains(i)))!
                  .dispose();
            }
          }
        }
      } catch (e, stack) {
        if (!token.isCancelled && !_closed && _scopeCurrent && !_exporting) {
          _diagnostic(e, stack, full ? 'pageRender' : 'thumbnailRender', pageIndex: target);
          final issue = e is DocumentOutputException
              ? e.issue
              : OutputIssue.outputFailure;
          if (full && target == index) {
            _error = issue;
          } else if (_wanted.contains(target)) {
            _thumbErrors[target] = issue;
          }
        }
      } finally {
        large?.dispose();
        small?.dispose();
        raster?.dispose();
        _renderToken = null;
        _renderIndex = null;
        _renderThumbnail = false;
      }
      _changed();
      // Closing or cancelling the final request must not wait for an
      // unnecessary event-loop yield after all work has been drained.
      if (!_canWork || !_needsWork) break;
      await Future<void>.delayed(Duration.zero);
    }
  }

  Future<DocumentPreviewImage> _thumbnail(
    ui.Image source,
    double width,
    double height,
  ) async {
    final longest = source.width > source.height ? source.width : source.height;
    final scale = longest > maxThumbnailAxis ? maxThumbnailAxis / longest : 1.0;
    final w = (source.width * scale).ceil(), h = (source.height * scale).ceil();
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    canvas.drawImageRect(
      source,
      ui.Rect.fromLTWH(0, 0, source.width.toDouble(), source.height.toDouble()),
      ui.Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
      ui.Paint()..filterQuality = ui.FilterQuality.medium,
    );
    final picture = recorder.endRecording();
    try {
      return DocumentPreviewImage(await picture.toImage(w, h), width, height);
    } finally {
      picture.dispose();
    }
  }

  /// Isolated verification only; never save, share or print a user file.
  Future<void> generateSamplePdf() {
    if (_closed ||
        !_scopeCurrent ||
        exporting ||
        _error != null ||
        current == null ||
        plan.request.input.kind != OutputInputKind.synthetic)
      return Future<void>.value();
    _exporting = true;
    _pdfCompleted = false;
    _actionResult = null;
    _pdfError = null;
    _invalidFileName = false;
    _pdfProgress = null;
    _cleanupPending = false;
    _lateNativeOutcome = false;
    final token = OutputCancellation();
    _pdfToken = token;
    _renderToken?.cancel();
    // Register the drain future before notifying listeners: a listener may close
    // the session synchronously during the first busy notification.
    final export = _export = Future<void>.microtask(() async {
      DocumentPdfArtifact? artifact;
      DocumentPdfJob? job;
      try {
        await _work;
        token.check();
        _clearImages();
        _changed();
        job = DocumentPdfJob(
          renderer: renderer,
          temporaryRoot: temporaryRoot,
          onProgress: (progress) {
            if (!_closed && _scopeCurrent && !token.isCancelled) {
              _pdfProgress = progress;
              _changed();
            }
          },
        );
        artifact = await job.run(plan, dpi: pdfDpi, cancellation: token);
        await artifact.dispose();
        artifact = null;
        token.check();
        if (!_closed && _scopeCurrent) _pdfCompleted = true;
      } catch (e, stack) {
        _recordExportFailure(e, stack, 'samplePdf');
      } finally {
        try {
          if (artifact != null &&
              !await DocumentOutputApi.disposeInternalArtifact(artifact)) {
            if (!_closed && _scopeCurrent) {
              _pdfCompleted = false;
              _cleanupPending = true;
            }
          }
        } finally {
          job?.dispose();
          _pdfToken = null;
          _exporting = false;
          _export = null;
          _changed();
          _schedule();
        }
      }
    });
    _changed();
    return export;
  }

  /// UI and future synthetic consumers share the same renderer lease.
  /// The old generateSamplePdf method remains a verification-only test seam.
  Future<void> runOutput(
    DocumentOutputTarget target, {
    DocumentPdfPageRange selection = const DocumentPdfPageRange.all(),
    int? dpiOverride,
    String fileName = 'document.pdf',
    bool overwrite = false,
    bool useSavedPrinter = true,
  }) {
    if (_closed ||
        !_scopeCurrent ||
        exporting ||
        _error != null ||
        current == null ||
        target == DocumentOutputTarget.preview ||
        !plan.request.input.isCurrent)
      return Future<void>.value();
    _exporting = true;
    _pdfCompleted = false;
    _actionResult = null;
    _pdfError = null;
    _invalidFileName = false;
    _pdfProgress = null;
    _cleanupPending = false;
    _lateNativeOutcome = false;
    final token = OutputCancellation();
    _pdfToken = token;
    _renderToken?.cancel();
    // Register the drain future before notifying listeners: a listener may close
    // the session synchronously during the first busy notification.
    final export = _export = Future<void>.microtask(() async {
      try {
        await _work;
        token.check();
        _clearImages();
        _changed();
        final result = await _outputApi.execute(
          DocumentActionRequest(
            plan: plan,
            target: target,
            templateRevision: plan.request.templateRevision,
            cancellation: token,
            kind: documentKind,
            preferenceAccess: preferenceAccess,
            quality: quality,
            dpiOverride: dpiOverride,
            selection: selection,
            fileName: sanitizeDocumentFileName(fileName),
            overwrite: overwrite,
            useSavedPrinter: useSavedPrinter,
          ),
          onProgress: (progress) {
            if (!_closed && _scopeCurrent && !token.isCancelled) {
              _pdfProgress = progress;
              _changed();
            }
          },
        );
        // A late native commit cannot be undone. Suppress stale UI results;
        // saved files are owned by the user, shared artifacts by the adapter.
        if (!_closed && _scopeCurrent) {
          _actionResult = result;
          _cleanupPending = result.cleanupPending;
          _lateNativeOutcome = token.isCancelled;
        }
      } catch (e, stack) {
        _recordExportFailure(e, stack, target.name);
      } finally {
        _pdfToken = null;
        _exporting = false;
        _export = null;
        _changed();
        _schedule();
        if (!_closed) unawaited(refreshOutputCapabilities());
      }
    });
    _changed();
    return export;
  }

  /// Only after the user explicitly confirms no receiving app still needs the
  /// sample attachments. Not called on navigation/dispose or automatic refresh.
  Future<void> releaseRetainedShares() {
    if (_closed ||
        !_scopeCurrent ||
        exporting ||
        outputPlatform is! DocumentNativeOutputPlatform ||
        (_capabilities?.retainedShares ?? 0) == 0)
      return Future<void>.value();
    _clearingShares = true;
    _pdfError = null;
    _invalidFileName = false;
    _actionResult = null;
    _cleanupPending = false;
    _lateNativeOutcome = false;
    final work = _export = Future<void>.microtask(() async {
      try {
        if (_closed || !_scopeCurrent) return;
        await DocumentNativeOutputPlatform.releaseSharesAfterConfirmedConsumption();
      } catch (error, stack) {
        _recordExportFailure(error, stack, 'shareCleanup');
      } finally {
        _clearingShares = false;
        _export = null;
        _changed();
        _schedule();
        if (!_closed && _scopeCurrent) unawaited(refreshOutputCapabilities());
      }
    });
    _changed();
    return work;
  }

  void cancelPdf() => _pdfToken?.cancel();

  void _clearImages() {
    for (final image in _full.values) {
      image.dispose();
    }
    for (final image in _thumbs.values) {
      image.dispose();
    }
    _full.clear();
    _thumbs.clear();
  }

  Future<void> close() => _closing ??= _close();
  Future<void> _close() async {
    _closed = true;
    preferenceAccess?.auth.removeListener(_scopeChanged);
    _capabilityRevision++;
    _renderToken?.cancel();
    _pdfToken?.cancel();
    try {
      await _work;
      await _export;
    } finally {
      _clearImages();
      _wanted.clear();
      _thumbErrors.clear();
      try {
        await plan.close();
      } finally {
        super.dispose();
      }
    }
  }
}
