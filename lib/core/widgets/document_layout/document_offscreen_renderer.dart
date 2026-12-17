import 'dart:convert';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:transit/modules/document_layout/domain/document_layout.dart';
import 'package:transit/modules/document_layout/domain/document_output_contract.dart';
import 'document_paper_canvas.dart';

/// Provisional allocation guards, not an RSS guarantee. PDF encoding and
/// device measurements have separate gates. Never silently lower the DPI.
final class DocumentRasterSize {
  const DocumentRasterSize._(this.width, this.height, this.rgbaBytes);
  final int width, height, rgbaBytes;
  static const maxAxis = 12000;
  // A4 at 600 DPI needs about 133 MiB. Bound one export raster, not screen cache.
  static const maxRgbaBytes = 160 * 1024 * 1024;
  static DocumentRasterSize forPage(DocumentOutputPage page, int dpi) {
    if (!DocumentOutputOptions.supportedDpi.contains(dpi)) {
      throw const DocumentOutputException(OutputIssue.invalidInput);
    }
    final ratio = dpi / 50.8;
    final w = (page.widthMm * 2 * ratio).ceil();
    final h = (page.heightMm * 2 * ratio).ceil();
    final bytes = w * h * 4;
    if (w < 1 || h < 1 || w > maxAxis || h > maxAxis || bytes > maxRgbaBytes) {
      throw DocumentOutputException(
        OutputIssue.resourceLimit,
        pageIndex: page.index,
      );
    }
    return DocumentRasterSize._(w, h, bytes);
  }
}

/// Explicit ownership: caller must dispose after encoding/consumption. The
/// renderer will not allocate another page while this lease is outstanding.
final class DocumentRasterPage {
  DocumentRasterPage._(this.page, this.size, this.image, this._release);
  final DocumentOutputPage page;
  final DocumentRasterSize size;
  final ui.Image image;
  final VoidCallback _release;
  bool _disposed = false;
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    try {
      image.dispose();
    } finally {
      _release();
    }
  }
}

/// A detached Flutter render tree reuses DocumentPaperCanvas's pinned path.
/// The supplied FlutterView is only the engine attachment; no view dimensions,
/// pixel ratio, theme, scroll position or editor controller are read.
final class DocumentOffscreenRenderer {
  DocumentOffscreenRenderer({required this.view});
  final ui.FlutterView view;
  bool _busy = false;
  bool _leased = false;
  static const maxAssetBytes = 64 * 1024 * 1024;

  Future<DocumentRasterPage> render(
    DocumentOutputPlan plan,
    int index, {
    required OutputCancellation cancellation,
    int? dpi,
  }) async {
    cancellation.check();
    if (_busy || _leased)
      throw const DocumentOutputException(OutputIssue.resourceLimit);
    if (index < 0 || index >= plan.pageCount) {
      throw DocumentOutputException(OutputIssue.invalidPage, pageIndex: index);
    }
    plan.request.input.requireComplete();
    _busy = true;
    final images = <String, ui.Image>{};
    ui.Image? raster;
    try {
      final page = await plan.page(index, cancellation);
      cancellation.check();
      final draft = plan.request.draft;
      if (page.index != index ||
          page.widthMm != draft.widthMm ||
          (draft.paperSpec.hasFixedHeight && page.heightMm != draft.heightMm)) {
        throw DocumentOutputException(
          OutputIssue.invalidPage,
          pageIndex: index,
        );
      }
      final resolution = dpi ?? plan.request.options.rasterDpi;
      final size = DocumentRasterSize.forPage(page, resolution);
      final assets = _validate(draft, page);
      var assetBytes = 0;
      for (final id in assets) {
        cancellation.check();
        final asset = draft.assets[id]!;
        final bytes = base64Decode(asset.base64);
        if (bytes.length > 2 * 1024 * 1024 ||
            bytes.length != asset.byteLength) {
          throw DocumentOutputException(
            OutputIssue.invalidInput,
            pageIndex: index,
          );
        }
        final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
        ui.ImageDescriptor? descriptor;
        ui.Codec? codec;
        try {
          cancellation.check();
          descriptor = await ui.ImageDescriptor.encoded(buffer);
          final pixels = descriptor.width * descriptor.height;
          assetBytes += pixels * 4;
          if (descriptor.width > 4096 ||
              descriptor.height > 4096 ||
              pixels > 8000000 ||
              assetBytes > maxAssetBytes) {
            throw DocumentOutputException(
              OutputIssue.resourceLimit,
              pageIndex: index,
            );
          }
          cancellation.check();
          codec = await descriptor.instantiateCodec();
          if (codec.frameCount != 1) {
            throw DocumentOutputException(
              OutputIssue.unsupported,
              pageIndex: index,
            );
          }
          final frame = await codec.getNextFrame();
          images[id] = frame.image;
          cancellation.check();
        } finally {
          codec?.dispose();
          descriptor?.dispose();
          buffer.dispose();
        }
      }
      cancellation.check();
      raster = await _paint(draft, page, images, resolution, cancellation);
      cancellation.check();
      if (raster.width != size.width || raster.height != size.height) {
        throw DocumentOutputException(
          OutputIssue.outputFailure,
          pageIndex: index,
        );
      }
      final result = DocumentRasterPage._(
        page,
        size,
        raster,
        () => _leased = false,
      );
      _leased = true;
      raster = null;
      return result;
    } on DocumentOutputException {
      rethrow;
    } catch (error, stack) {
      cancellation.check();
      Error.throwWithStackTrace(DocumentOutputException(
        OutputIssue.outputFailure,
        pageIndex: index,
        causeType: error.runtimeType.toString(),
      ), stack);
    } finally {
      raster?.dispose();
      for (final image in images.values) {
        image.dispose();
      }
      _busy = false;
    }
  }

  Set<String> _validate(DocumentLayoutDraft draft, DocumentOutputPage page) {
    if (!draft.usesUniversalPaper ||
        draft.portable == null ||
        page.regions.length != DocumentRegion.values.length ||
        !documentPortableRenderFits(page.regions.values)) {
      throw DocumentOutputException(
        OutputIssue.unsupported,
        pageIndex: page.index,
      );
    }
    final assets = <String>{};
    for (final region in DocumentRegion.values) {
      final g = page.regions[region];
      if (g == null ||
          g.regionContentRect == null ||
          g.hasOverflow ||
          g.dataIssues.values.expand((v) => v).any(documentBlockingOutputIssue) ||
          g.geometryIssues.values.any((v) => v.isNotEmpty)) {
        throw DocumentOutputException(
          OutputIssue.unresolvedLayout,
          pageIndex: page.index,
        );
      }
      for (final e in g.elements.values) {
        // Only painted projections, not unused nodes from another region.
        if (!g.physicalPlacements.containsKey(e.id)) continue;
        final id = g.sourceId(e.id);
        if (e.textRuns.isNotEmpty && e.resolvedInlineText?.canRender != true) {
          throw DocumentOutputException(OutputIssue.incompleteCoverage,
            sourceId: id, pageIndex: page.index);
        }
        if (e.textMode == DocumentTextMode.pageNumber) {
          throw DocumentOutputException(
            OutputIssue.unresolvedLayout,
            sourceId: id,
            pageIndex: page.index,
          );
        }
        if (e.kind == DocumentElementKind.image) {
          // An absent optional logo/local image slot paints blank. A dangling
          // explicit asset reference is still corrupt and must fail.
          if (e.imageSource == DocumentImageSource.localAsset && e.assetId != null) {
            if (!draft.assets.containsKey(e.assetId)) {
              throw DocumentOutputException(OutputIssue.unsupported,
                sourceId: id, pageIndex: page.index);
            }
            assets.add(e.assetId!);
          }
        }
        if (e.kind == DocumentElementKind.table) {
          final frozen = page.tablePaintData[id];
          final slice = page.datasetSlices[id];
          if (frozen == null ||
              frozen.headers.length != frozen.data.columns.length ||
              frozen.data.issues.any(documentBlockingOutputIssue) ||
              (slice != null && frozen.data.rows.length != slice.rows.length)) {
            throw DocumentOutputException(
              OutputIssue.incompleteCoverage,
              sourceId: id,
              pageIndex: page.index,
            );
          }
        }
      }
    }
    return assets;
  }

  Future<ui.Image> _paint(
    DocumentLayoutDraft draft,
    DocumentOutputPage page,
    Map<String, ui.Image> images,
    int dpi,
    OutputCancellation cancellation,
  ) async {
    final size = Size(page.widthMm * 2, page.heightMm * 2);
    final boundary = RenderRepaintBoundary();
    final pipeline = PipelineOwner();
    final focus = FocusManager();
    final owner = BuildOwner(focusManager: focus);
    final controller = TransformationController();
    final rootView = RenderView(
      view: view,
      child: boundary,
      configuration: ViewConfiguration(
        logicalConstraints: BoxConstraints.tight(size),
        physicalConstraints: BoxConstraints.tight(size),
        devicePixelRatio: 1,
      ),
    );
    RenderObjectToWidgetElement<RenderBox>? root;
    ui.Image? image;
    // Flutter reports some build/layout/paint errors instead of throwing.
    // Scope the handler strictly to synchronous detached-tree operations.
    // Never hold a global error handler across an await.
    void checked(String phase, VoidCallback action) {
      FlutterErrorDetails? first;
      final previous = FlutterError.onError;
      FlutterError.onError = (details) {
        first ??= details;
      };
      try {
        action();
      } finally {
        FlutterError.onError = previous;
      }
      final failure = first;
      if (failure != null) {
        // Keep the original Flutter stack rather than the checked() wrapper.
        // Only allowlisted classifications are exported: Flutter's raw
        // descriptions may include actual bound values.
        final message = failure.exceptionAsString().toLowerCase();
        final code = message.contains('no overlay') || message.contains('overlay widget')
            ? 'missingOverlay'
            : message.contains('overflowed by') ? 'renderFlexOverflow'
            : message.contains('boxconstraints') ? 'invalidConstraints'
            : message.contains('duplicate') && message.contains('key') ? 'duplicateKey'
            : message.contains('parentdata') ? 'parentData'
            : message.contains('not laid out') ? 'notLaidOut'
            : 'flutterFrameworkError';
        Error.throwWithStackTrace(DocumentOutputException(
          OutputIssue.outputFailure, pageIndex: page.index,
          causeType: failure.exception.runtimeType.toString(),
          renderPhase: phase, renderCode: code,
        ), failure.stack ?? StackTrace.current);
      }
    }

    try {
      try {
        cancellation.check();
        checked('build', () {
          pipeline.rootNode = rootView;
          rootView.prepareInitialFrame();
          final widget = Localizations(
            locale: const Locale('en'),
            delegates: const [
              DefaultWidgetsLocalizations.delegate,
              DefaultMaterialLocalizations.delegate,
            ],
            child: Directionality(
              textDirection: draft.portable!.direction == DocumentDirection.rtl
                  ? TextDirection.rtl
                  : TextDirection.ltr,
              child: MediaQuery(
                data: MediaQueryData(size: size, devicePixelRatio: 1),
                child: Theme(
                  data: ThemeData.light(),
                  child: DocumentPaperCanvas(
                    draft: draft,
                    region: DocumentRegion.body,
                    selectedId: null,
                    readOnly: true,
                    allowPortable: true,
                    pinnedPage: page,
                    pinnedImages: Map.unmodifiable(images),
                    onRegion: (_) {},
                    onElement: (_) {},
                    canDrop: (_, __) => false,
                    onDrop: (_, __) {},
                    controller: controller,
                    viewportKey: GlobalKey(),
                    mode: DocumentCanvasMode.pan,
                    snap: false,
                    onBegin: () => null,
                    onEnd: (_) {},
                    onCancel: (_) {},
                    isEditing: (_) => false,
                    onPlace:
                        (
                          int id,
                          DocumentPosition position, {
                          double? widthPercent,
                          double? heightMm,
                        }) {},
                    canMove: (_, __) => false,
                    onMove: (_, __) {},
                  ),
                ),
              ),
            ),
          );
          root = RenderObjectToWidgetAdapter<RenderBox>(
            container: boundary,
            child: ColoredBox(color: Colors.white, child: widget),
          ).attachToRenderTree(owner);
          owner.buildScope(root!);
          owner.finalizeTree();
        });
        checked('layout', pipeline.flushLayout);
        checked('compositing', pipeline.flushCompositingBits);
        checked('paint', pipeline.flushPaint);
        cancellation.check();
        image = await boundary.toImage(pixelRatio: dpi / 50.8);
        cancellation.check();
      } finally {
        try {
          if (root != null) {
            checked('teardown', () {
              root = RenderObjectToWidgetAdapter<RenderBox>(
                container: boundary,
              ).attachToRenderTree(owner, root);
              owner.buildScope(root!);
              owner.finalizeTree();
            });
          }
        } finally {
          rootView.child = null;
          pipeline.rootNode = null;
          boundary.dispose();
          rootView.dispose();
          pipeline.dispose();
          focus.dispose();
          controller.dispose();
        }
      }
      final result = image!;
      image = null;
      return result;
    } finally {
      image?.dispose();
    }
  }
}
