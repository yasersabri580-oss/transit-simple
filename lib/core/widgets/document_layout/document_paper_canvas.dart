import 'package:transit/modules/document_layout/domain/document_inline_resolution.dart';
import 'dart:convert';
import 'dart:ui' as ui;
import 'package:transit/modules/document_layout/domain/document_output_contract.dart';
import 'dart:typed_data';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:transit/core/widgets/app_ui.dart';
import 'package:transit/modules/document_layout/domain/document_layout.dart';
import 'package:transit/modules/document_layout/domain/document_diagnostic.dart';
import 'package:transit/modules/document_layout/presentation/document_layout_strings.dart';
import 'document_sample_measure.dart';
import 'document_typography.dart';

/// Optional authoring callbacks; the Canvas never owns a draft or history.
class DocumentPortableCanvasActions {
  const DocumentPortableCanvasActions({
    required this.mode,
    required this.snap,
    required this.begin,
    required this.end,
    required this.cancel,
    required this.isEditing,
    required this.place,
    required this.revision,
    required this.canMoveGrid,
    required this.moveGrid,
    required this.canAddFree,
    required this.addFree,
    required this.canMoveFree,
    required this.moveFree,
    required this.canFillHole,
    required this.fillHole,
    required this.resizeTrack,
  });
  final DocumentCanvasMode mode;
  final bool snap;
  final int? Function() begin;
  final ValueChanged<int> end, cancel;
  final bool Function(int) isEditing;
  final void Function(
    int,
    DocumentPosition, {
    double? widthPercent,
    double? heightMm,
  })
  place;
  final int Function() revision;
  final bool Function(int, int, DocumentGridCell, int?) canMoveGrid;
  final void Function(int, int, DocumentGridCell, int?) moveGrid;
  final bool Function(int, DocumentElementKind) canAddFree;
  final void Function(int, DocumentElementKind, DocumentPosition) addFree;
  final bool Function(int, int, DocumentPosition) canMoveFree;
  final void Function(int, int, DocumentPosition) moveFree;
  final bool Function(int, int, int, DocumentElementKind) canFillHole;
  final void Function(int, int, int, DocumentElementKind) fillHole;
  final void Function(int, bool, int, double, DocumentLayoutDraft, int)
  resizeTrack;
}

/// Draft-only paper preview: all dimensions use 2 logical pixels per millimetre.
/// The real PDF renderer will consume the same domain model later.
class DocumentPaperCanvas extends StatelessWidget {
  const DocumentPaperCanvas({
    super.key,
    required this.draft,
    required this.region,
    required this.selectedId,
    required this.onRegion,
    required this.onElement,
    required this.canDrop,
    required this.onDrop,
    required this.controller,
    required this.viewportKey,
    required this.mode,
    required this.snap,
    required this.onBegin,
    required this.onEnd,
    required this.onCancel,
    required this.isEditing,
    required this.onPlace,
    required this.canMove,
    required this.onMove,
    this.editing = false,
    this.readOnly = false,
    this.allowPortable = false,
    this.additionalSelection = const {},
    this.showPrintableArea = false,
    this.portableAuthoring = false,
    this.onPortableContext,
    this.canFillPortableCell,
    this.onFillPortableCell,
    this.portableActions,
    this.runtimeProvider,
    this.sampleProvider,
    this.pinnedPage,
    this.pinnedImages = const {},
  });
  final DocumentLayoutDraft draft;

  /// Explicit read-only runtime injection; ordinary editor remains sample-only.
  final DocumentRuntimeDataProvider? runtimeProvider;
  /// Explicit synthetic editor scope; never a runtime provider.
  final DocumentSampleProvider? sampleProvider;
  /// Internal output-only path; pinned geometry and decoded assets, no viewport.
  final DocumentOutputPage? pinnedPage;
  final Map<String, ui.Image> pinnedImages;
  final DocumentRegion region;
  final int? selectedId;
  final Set<int> additionalSelection;
  final ValueChanged<DocumentRegion> onRegion;
  final ValueChanged<DocumentElement> onElement;
  final bool Function(DocumentRegion, DocumentElementKind) canDrop;
  final void Function(DocumentRegion, DocumentElementKind) onDrop;
  final TransformationController controller;
  final GlobalKey viewportKey;
  final DocumentCanvasMode mode;
  final bool snap, editing, readOnly;

  /// Internal fixture/development gate only. No ordinary authoring route opts in.
  final bool allowPortable, portableAuthoring, showPrintableArea;
  final DocumentPortableCanvasActions? portableActions;
  final void Function(DocumentElement, Offset)? onPortableContext;
  final bool Function(int, DocumentElementKind)? canFillPortableCell;
  final void Function(int, DocumentElementKind)? onFillPortableCell;
  final int? Function() onBegin;
  final bool Function(int) isEditing;
  final ValueChanged<int> onEnd, onCancel;
  final void Function(
    int,
    DocumentPosition, {
    double? widthPercent,
    double? heightMm,
  })
  onPlace;
  final bool Function(int, DocumentRegion) canMove;
  final void Function(int, DocumentRegion) onMove;

  @override
  Widget build(BuildContext context) {
    if (runtimeProvider != null && !readOnly) {
      throw StateError('Runtime document data requires read-only preview');
    }
    if (draft.portable != null && !allowPortable) {
      throw StateError('Portable v4 rendering is not enabled');
    }
    final provider =
        runtimeProvider ?? sampleProvider ?? documentSampleProvider(context, draft: draft);
    final pinned = pinnedPage;
    if (pinned != null) {
      if (!readOnly || !allowPortable || draft.portable == null ||
          runtimeProvider != null || !documentPortableRenderFits(pinned.regions.values)) {
        throw const DocumentOutputException(OutputIssue.unsupported);
      }
      return SizedBox(width: pinned.widthMm * 2, height: pinned.heightMm * 2,
        child: Material(color: Colors.white, child: MediaQuery.withNoTextScaling(
          child: _PinnedPaintScope(page: pinned, images: pinnedImages,
            child: _paper(context, provider: provider, pinnedRegions: pinned.regions)))));
    }
    DocumentContinuousLayout? continuous;
    if (!draft.paperSpec.hasFixedHeight) {
      if (!readOnly && !portableAuthoring)
        throw StateError('Continuous authoring is not enabled');
      try {
        continuous = documentResolveContinuousLayout(
          draft,
          allowPortable: allowPortable,
          measure2D: documentSampleMeasure2D(
            context,
            draft,
            provider: provider,
          ),
          provider: provider,
        );
      } on DocumentContinuousLayoutException catch (e) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Text(
              '${DocumentLayoutStrings.of(context).clipped}\n${e.code}',
              textAlign: TextAlign.center,
            ),
          ),
        );
      }
    }
    final paperHeight = continuous?.heightMm ?? draft.heightMm;
    final s = DocumentLayoutStrings.of(context);
    final theme = Theme.of(context);
    final pan = mode == DocumentCanvasMode.pan;
    if (readOnly) {
      return IgnorePointer(
        child: Center(
          child: FittedBox(
            fit: BoxFit.contain,
            child: SizedBox(
              width: draft.widthMm * 2,
              height: paperHeight * 2,
              child: Material(
                color: Colors.white,
                clipBehavior: draft.portable == null
                    ? Clip.hardEdge
                    : Clip.none,
                child: MediaQuery.withNoTextScaling(
                  child: Stack(
                    fit: StackFit.expand,
                    clipBehavior: Clip.none,
                    children: [
                      _paper(
                        context,
                        provider: provider,
                        continuous: continuous,
                      ),
                      if (showPrintableArea && draft.usesUniversalPaper)
                        _printableOverlay(context, paperHeight),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }
    return ColoredBox(
      color: theme.colorScheme.surfaceContainerLow,
      child: LayoutBuilder(
        builder: (context, outer) => Column(
          children: [
            if (outer.maxHeight >= 140)
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: outer.maxHeight / 3),
                child: SingleChildScrollView(
                  primary: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    child: Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xxs,
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Icon(
                          Icons.description_outlined,
                          size: 16,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        Text(
                          draft.usesUniversalPaper
                              ? '${draft.paper.name.toUpperCase()} · ${draft.widthMm} × ${paperHeight} mm'
                              : '${draft.paper.name.toUpperCase()} · ${draft.widthMm.toInt()} × ${paperHeight.toInt()} mm',
                          textDirection: TextDirection.ltr,
                          style: theme.textTheme.labelMedium,
                        ),
                        Text(
                          draft.orientation == DocumentOrientation.portrait
                              ? s.portrait
                              : s.landscape,
                          style: theme.textTheme.labelSmall,
                        ),
                        Text(
                          s.sample,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        if (draft.portable == null &&
                            documentPreviewHasOverflow(
                              draft,
                              rtl:
                                  Directionality.of(context) ==
                                  TextDirection.rtl,
                              measure: documentSampleMeasure(context, draft),
                              provider: provider,
                            ))
                          Tooltip(
                            message: s.clipped,
                            child: Icon(
                              Icons.warning_amber_rounded,
                              color: theme.colorScheme.error,
                              size: 18,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, c) {
                  final ratio = paperHeight / draft.widthMm;
                  final w = math.max(
                    1.0,
                    math.min(
                      c.maxWidth - AppSpacing.md * 2,
                      (c.maxHeight - AppSpacing.md * 2) / ratio,
                    ),
                  );
                  return ClipRect(
                    key: viewportKey,
                    child: InteractiveViewer(
                      transformationController: controller,
                      minScale: 1,
                      maxScale: 5,
                      panEnabled: pan,
                      scaleEnabled: pan,
                      boundaryMargin: const EdgeInsets.all(160),
                      trackpadScrollCausesScale: true,
                      child: Center(
                        child: SizedBox(
                          width: w,
                          height: w * ratio,
                          child: IgnorePointer(
                            ignoring: pan,
                            child: FittedBox(
                              fit: BoxFit.contain,
                              child: SizedBox(
                                width: draft.widthMm * 2,
                                height: paperHeight * 2,
                                child: Material(
                                  color: Colors.white,
                                  elevation: 3,
                                  shadowColor: theme.colorScheme.shadow
                                      .withValues(alpha: .30),
                                  clipBehavior: draft.portable == null
                                      ? Clip.hardEdge
                                      : Clip.none,
                                  child: Stack(
                                    fit: StackFit.expand,
                                    clipBehavior: draft.portable == null
                                        ? Clip.hardEdge
                                        : Clip.none,
                                    children: [
                                      MediaQuery.withNoTextScaling(
                                        child: _paper(
                                          context,
                                          provider: provider,
                                          continuous: continuous,
                                        ),
                                      ),
                                      if (draft.usesUniversalPaper)
                                        _printableOverlay(context, paperHeight),
                                      IgnorePointer(
                                        child: DecoratedBox(
                                          decoration: BoxDecoration(
                                            border: Border.all(
                                              color: theme.colorScheme.outline
                                                  .withValues(alpha: .32),
                                              width: .65,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _printableOverlay(BuildContext context, double heightMm) {
    final i = draft.paperSpec.contentInsets;
    final color = Theme.of(context).colorScheme.primary;
    return Positioned.fill(
      child: IgnorePointer(
        child: Stack(
          children: [
            if (i.top > 0)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: i.top * 2,
                child: ColoredBox(color: color.withValues(alpha: .10)),
              ),
            if (i.bottom > 0)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                height: i.bottom * 2,
                child: ColoredBox(color: color.withValues(alpha: .10)),
              ),
            if (i.left > 0)
              Positioned(
                top: i.top * 2,
                bottom: i.bottom * 2,
                left: 0,
                width: i.left * 2,
                child: ColoredBox(color: color.withValues(alpha: .10)),
              ),
            if (i.right > 0)
              Positioned(
                top: i.top * 2,
                bottom: i.bottom * 2,
                right: 0,
                width: i.right * 2,
                child: ColoredBox(color: color.withValues(alpha: .10)),
              ),
            Positioned(
              left: i.left * 2,
              top: i.top * 2,
              width: (draft.widthMm - i.left - i.right) * 2,
              height: (heightMm - i.top - i.bottom) * 2,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: color.withValues(alpha: .6),
                    width: .6,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _paper(
    BuildContext context, {
    required DocumentDataProvider provider,
    DocumentContinuousLayout? continuous,
    Map<DocumentRegion, DocumentGeometry>? pinnedRegions,
  }) {
    Widget area(
      DocumentRegion r, [
      DocumentGeometry? portableGeometry,
      bool patternsAllowed = true,
    ]) => _PaperRegion(
      draft: draft,
      provider: provider,
      region: r,
      selected: !readOnly && r == region,
      portableGeometry: portableGeometry,
      patternsAllowed: patternsAllowed,
      portableAuthoring: portableAuthoring && allowPortable,
      onPortableContext: readOnly ? null : onPortableContext,
      portableActions: readOnly || !portableAuthoring || !allowPortable
          ? null
          : portableActions,
      canFillPortableCell: readOnly ? null : canFillPortableCell,
      onFillPortableCell: readOnly ? null : onFillPortableCell,
      selectedId: readOnly ? null : selectedId,
      additionalSelection: readOnly ? const {} : additionalSelection,
      readOnly: readOnly,
      onRegion: () => onRegion(r),
      onElement: onElement,
      canDrop: (k) => canDrop(r, k),
      onDrop: (k) => onDrop(r, k),
      mode: mode,
      snap: snap,
      editing: editing,
      onBegin: onBegin,
      onEnd: onEnd,
      onCancel: onCancel,
      onPlace: onPlace,
      isEditing: isEditing,
      canMove: (id) => canMove(id, r),
      onMove: (id) => onMove(id, r),
    );
    if (draft.portable != null) {
      final measure = pinnedRegions == null ? documentSampleMeasure2D(
        context,
        draft,
        provider: provider,
      ) : null;
      final direction = documentSampleDirection(context, draft);
      // Validate every region before constructing the page. Outer decoration
      // is the inverse of the canonical content inset, not a second allocator.
      final rects = {
        for (final r in DocumentRegion.values)
          r:
              pinnedRegions?[r]?.regionContentRect ??
              continuous?.regions[r]?.regionContentRect ??
              documentRegionContentRect(draft, r),
      };
      final resolved = pinnedRegions ?? {
        for (final entry in rects.entries)
          entry.key:
              continuous?.regions[entry.key] ??
              documentResolveGeometry(
                draft,
                entry.key,
                entry.value.width,
                entry.value.height,
                rtl: direction == TextDirection.rtl,
                measure2D: measure!,
                provider: provider,
                allowPortable: true,
              ),
      };
      final patternsAllowed = _portablePatternBudgetOk(resolved.values);
      final unsupportedRadius = _portableUnsupportedRadius(resolved.values);
      final diagnostics = [
        if (!patternsAllowed) 'renderPatternBudget',
        if (unsupportedRadius) 'renderPatternedRadius',
      ];
      return Directionality(
        textDirection: direction,
        child: Stack(
          key: const ValueKey('document-v4-paper'),
          clipBehavior: Clip.none,
          children: [
            for (final entry in resolved.entries)
              _portableArea(
                entry.key,
                rects[entry.key]!,
                area(entry.key, entry.value, patternsAllowed),
              ),
            if (pinnedRegions == null && diagnostics.isNotEmpty)
              Positioned(
                top: 0,
                right: 0,
                child: IgnorePointer(
                  child: Semantics(
                    label: diagnostics.join(', '),
                    child: Tooltip(
                      message: diagnostics.join(', '),
                      child: const Icon(
                        Icons.warning_amber_rounded,
                        key: ValueKey('document-v4-render-warning'),
                        color: Color(0xFFB45309),
                        size: 14,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    }
    final vertical = [
      DocumentRegion.topEdge,
      DocumentRegion.header,
      DocumentRegion.footer,
      DocumentRegion.bottomEdge,
    ];
    double requested(DocumentRegion r) => draft.regionStyle(r).extentMm * 2;
    final scale = documentVerticalScale(draft);
    double extent(DocumentRegion r) =>
        vertical.contains(r) ? requested(r) * scale : requested(r);
    final top = extent(DocumentRegion.topEdge),
        bottom = extent(DocumentRegion.bottomEdge);
    final left = extent(DocumentRegion.leftEdge),
        right = extent(DocumentRegion.rightEdge);
    return Stack(
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: top,
          child: area(DocumentRegion.topEdge),
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          height: bottom,
          child: area(DocumentRegion.bottomEdge),
        ),
        Positioned(
          top: top,
          bottom: bottom,
          left: 0,
          width: left,
          child: area(DocumentRegion.leftEdge),
        ),
        Positioned(
          top: top,
          bottom: bottom,
          right: 0,
          width: right,
          child: area(DocumentRegion.rightEdge),
        ),
        Positioned(
          top: top,
          bottom: bottom,
          left: left,
          right: right,
          child: Column(
            children: [
              SizedBox(
                height: extent(DocumentRegion.header),
                child: area(DocumentRegion.header),
              ),
              Expanded(child: area(DocumentRegion.body)),
              SizedBox(
                height: extent(DocumentRegion.footer),
                child: area(DocumentRegion.footer),
              ),
            ],
          ),
        ),
        if (!readOnly && scale < 1)
          Positioned(
            top: 2,
            right: 2,
            child: IgnorePointer(
              child: Tooltip(
                message: DocumentLayoutStrings.of(context).clipped,
                child: const Icon(
                  Icons.warning_amber_rounded,
                  color: Color(0xFFB45309),
                  size: 12,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _portableArea(
    DocumentRegion region,
    DocumentPhysicalRect inner,
    Widget child,
  ) {
    final style = draft.regionStyle(region).style;
    final l = style.border.left + style.paddingMm;
    final t = style.border.top + style.paddingMm;
    final r = style.border.right + style.paddingMm;
    final b = style.border.bottom + style.paddingMm;
    return Positioned(
      left: (inner.x - l) * 2,
      top: (inner.y - t) * 2,
      width: (inner.width + l + r) * 2,
      height: (inner.height + t + b) * 2,
      child: child,
    );
  }
}

Border _border(DocumentStyle s) {
  BorderSide side(double mm) => mm <= 0
      ? BorderSide.none
      : BorderSide(color: Color(s.borderColor), width: mm * 2);
  return Border(
    top: side(s.border.top),
    right: side(s.border.right),
    bottom: side(s.border.bottom),
    left: side(s.border.left),
  );
}

AlignmentDirectional _alignment(DocumentAlignment a) => switch (a) {
  DocumentAlignment.start => AlignmentDirectional.centerStart,
  DocumentAlignment.center => AlignmentDirectional.center,
  DocumentAlignment.end => AlignmentDirectional.centerEnd,
};

class _PaperRegion extends StatelessWidget {
  const _PaperRegion({
    required this.draft,
    required this.provider,
    required this.region,
    required this.selected,
    required this.selectedId,
    required this.onRegion,
    required this.onElement,
    required this.canDrop,
    required this.onDrop,
    required this.mode,
    required this.snap,
    required this.editing,
    required this.onBegin,
    required this.onEnd,
    required this.onCancel,
    required this.onPlace,
    required this.canMove,
    required this.onMove,
    required this.isEditing,
    required this.readOnly,
    this.portableGeometry,
    this.patternsAllowed = true,
    this.additionalSelection = const {},
    this.portableAuthoring = false,
    this.onPortableContext,
    this.canFillPortableCell,
    this.onFillPortableCell,
    this.portableActions,
  });
  final DocumentLayoutDraft draft;
  final DocumentDataProvider provider;
  final DocumentRegion region;
  final bool selected, readOnly;
  final DocumentGeometry? portableGeometry;
  final bool portableAuthoring;
  final DocumentPortableCanvasActions? portableActions;
  final void Function(DocumentElement, Offset)? onPortableContext;
  final bool Function(int, DocumentElementKind)? canFillPortableCell;
  final void Function(int, DocumentElementKind)? onFillPortableCell;
  final bool patternsAllowed;
  final int? selectedId;
  final Set<int> additionalSelection;
  final VoidCallback onRegion;
  final ValueChanged<DocumentElement> onElement;
  final bool Function(DocumentElementKind) canDrop;
  final ValueChanged<DocumentElementKind> onDrop;
  final DocumentCanvasMode mode;
  final bool snap, editing;
  final int? Function() onBegin;
  final bool Function(int) isEditing;
  final ValueChanged<int> onEnd, onCancel;
  final void Function(
    int,
    DocumentPosition, {
    double? widthPercent,
    double? heightMm,
  })
  onPlace;
  final bool Function(int) canMove;
  final ValueChanged<int> onMove;

  bool get isEdge =>
      region != DocumentRegion.header &&
      region != DocumentRegion.body &&
      region != DocumentRegion.footer;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final s = DocumentLayoutStrings.of(context);
    final rs = draft.regionStyle(region).style;
    final portable = portableGeometry != null;
    final pinned = _PinnedPaintScope.maybeOf(context) != null;
    final elements = draft.elements
        .where((e) => e.region == region && e.parentId == null)
        .toList();
    return DragTarget<int>(
      onWillAcceptWithDetails: (d) =>
          !readOnly && (!portable || portableAuthoring) && canMove(d.data),
      onAcceptWithDetails: (d) => onMove(d.data),
      builder: (context, moving, rejectedIds) => DragTarget<DocumentElementKind>(
        onWillAcceptWithDetails: (d) =>
            !readOnly && (!portable || portableAuthoring) && canDrop(d.data),
        onAcceptWithDetails: (d) => onDrop(d.data),
        builder: (context, candidates, rejected) => Semantics(
          label: s.region(region),
          selected: selected,
          button: true,
          child: GestureDetector(
            onTap: onRegion,
            behavior: HitTestBehavior.opaque,
            child: Stack(
              fit: StackFit.expand,
              clipBehavior: portable ? Clip.none : Clip.hardEdge,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Color(rs.fill),
                    border: _border(rs),
                  ),
                  padding: EdgeInsets.all(rs.paddingMm * 2),
                  child: _legacyClip(
                    portable,
                    (pinned ? portableGeometry!.roots.isEmpty : elements.isEmpty)
                        ? (readOnly
                              ? const SizedBox.expand()
                              : Center(
                                  child: Text(
                                    s.region(region),
                                    maxLines: 1,
                                    overflow: TextOverflow.clip,
                                    style: const TextStyle(
                                      color: Color(0xFF667085),
                                      fontSize: 9,
                                    ),
                                  ),
                                ))
                        : LayoutBuilder(
                            builder: (regionContext, c) {
                              final width =
                                  portableGeometry?.regionContentRect?.width ??
                                  c.maxWidth / 2;
                              final height =
                                  portableGeometry?.regionContentRect?.height ??
                                  c.maxHeight / 2;
                              final geometry =
                                  portableGeometry ??
                                  documentResolveGeometry(
                                    draft,
                                    region,
                                    width,
                                    height,
                                    rtl:
                                        Directionality.of(regionContext) ==
                                        TextDirection.rtl,
                                    measure: documentSampleMeasure(
                                      regionContext,
                                      draft,
                                      provider: provider,
                                    ),
                                    provider: provider,
                                  );
                              final placements = geometry.roots;
                              final byId = {for (final e in elements) e.id: e};
                              final active = placements
                                  .where((p) => p.id == selectedId)
                                  .firstOrNull;
                              final (guideX, guideY) = active == null
                                  ? (null, null)
                                  : documentAlignmentGuides(
                                      active,
                                      placements,
                                      width,
                                      height,
                                    );
                              return Stack(
                                clipBehavior: portable
                                    ? Clip.none
                                    : Clip.hardEdge,
                                children: [
                                  for (final p in placements)
                                    Positioned(
                                      key: portable
                                          ? ValueKey(
                                              'document-v4-element-${p.id}',
                                            )
                                          : ValueKey(p.id),
                                      left: portable
                                          ? (geometry.pagePlacement(p.id)!.x -
                                                    geometry
                                                        .regionContentRect!
                                                        .x) *
                                                2
                                          : p.x * 2,
                                      top: portable
                                          ? (geometry.pagePlacement(p.id)!.y -
                                                    geometry
                                                        .regionContentRect!
                                                        .y) *
                                                2
                                          : p.y * 2,
                                      width:
                                          (portable
                                              ? geometry
                                                    .physicalPlacements[p.id]!
                                                    .width
                                              : p.width) *
                                          2,
                                      height:
                                          (portable
                                              ? geometry
                                                    .physicalPlacements[p.id]!
                                                    .height
                                              : p.height) *
                                          2,
                                      child:
                                          (portable && !portableAuthoring) ||
                                              readOnly ||
                                              isEdge
                                          ? _ElementPreview(
                                              draft: draft,
                                              provider: provider,
                                              element: geometry.elements[p.id]!,
                                              selectedId: readOnly
                                                  ? null
                                                  : selectedId,
                                              additionalSelection:
                                                  additionalSelection,
                                              onElement: onElement,
                                              direct: true,
                                              geometry: geometry,
                                              edge: isEdge,
                                              patternsAllowed: patternsAllowed,
                                              onPortableContext:
                                                  onPortableContext,
                                              canFillPortableCell:
                                                  canFillPortableCell,
                                              onFillPortableCell:
                                                  onFillPortableCell,
                                              portableActions: portableActions,
                                            )
                                          : _ElementGesture(
                                              element: byId[p.id]!,
                                              placement: p,
                                              peers: placements,
                                              regionContext: regionContext,
                                              width: width,
                                              height: height,
                                              mode: mode,
                                              snap: snap,
                                              onElement: onElement,
                                              onBegin: onBegin,
                                              onEnd: onEnd,
                                              onCancel: onCancel,
                                              onPlace: onPlace,
                                              isEditing: isEditing,
                                              selected:
                                                  geometry.sourceId(p.id) ==
                                                  selectedId,
                                              child: _ElementPreview(
                                                draft: draft,
                                                provider: provider,
                                                element:
                                                    geometry.elements[p.id]!,
                                                selectedId: selectedId,
                                                additionalSelection:
                                                    additionalSelection,
                                                onElement: onElement,
                                                direct: true,
                                                geometry: geometry,
                                                patternsAllowed:
                                                    patternsAllowed,
                                                onPortableContext:
                                                    onPortableContext,
                                                canFillPortableCell:
                                                    canFillPortableCell,
                                                onFillPortableCell:
                                                    onFillPortableCell,
                                                portableActions:
                                                    portableActions,
                                              ),
                                            ),
                                    ),
                                  if ((!portable || portableAuthoring) &&
                                      !isEdge &&
                                      editing &&
                                      snap &&
                                      guideX != null)
                                    Positioned(
                                      left: guideX * 2,
                                      top: 0,
                                      bottom: 0,
                                      width: 1,
                                      child: IgnorePointer(
                                        child: ColoredBox(color: accent),
                                      ),
                                    ),
                                  if ((!portable || portableAuthoring) &&
                                      !isEdge &&
                                      editing &&
                                      snap &&
                                      guideY != null)
                                    Positioned(
                                      top: guideY * 2,
                                      left: 0,
                                      right: 0,
                                      height: 1,
                                      child: IgnorePointer(
                                        child: ColoredBox(color: accent),
                                      ),
                                    ),
                                  // Pinned pages have already passed the output validation gate.
                                  // Optional missing data must not paint editor badges or create
                                  // Tooltip/Overlay dependencies in the detached print tree.
                                  if (!pinned && (!readOnly || portable) &&
                                      (geometry.hasOverflow ||
                                          geometry.hasDataWarnings))
                                    Positioned(
                                      bottom: 0,
                                      right: 0,
                                      child: Tooltip(
                                        message:
                                            geometry.dataIssues.values.any(
                                              (v) => v.contains(
                                                DocumentDataIssue.truncated,
                                              ),
                                            )
                                            ? provider.truncatedLabel
                                            : portable &&
                                                  geometry
                                                      .geometryIssues
                                                      .isNotEmpty
                                            ? '${s.clipped}: ${geometry.geometryIssues.values.expand((v) => v).toSet().map((v) => v.name).join(', ')}'
                                            : geometry.hasDataWarnings
                                            ? s.dataWarning
                                            : s.clipped,
                                        child: const Icon(
                                          Icons.warning_amber_rounded,
                                          size: 12,
                                          color: Color(0xFFB45309),
                                        ),
                                      ),
                                    ),
                                ],
                              );
                            },
                          ),
                  ),
                ),
                if (!readOnly)
                  IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: candidates.isNotEmpty || moving.isNotEmpty
                            ? accent.withValues(alpha: .12)
                            : null,
                        border: Border.all(
                          color:
                              selected ||
                                  candidates.isNotEmpty ||
                                  moving.isNotEmpty
                              ? accent
                              : const Color(0xFFE4E7E9).withValues(alpha: .55),
                          width: selected ? 1.7 : .5,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Widget _legacyClip(bool portable, Widget child) =>
    portable ? child : ClipRect(child: child);

class _ElementPreview extends StatelessWidget {
  const _ElementPreview({
    required this.draft,
    required this.provider,
    required this.element,
    required this.selectedId,
    required this.onElement,
    this.edge = false,
    this.direct = false,
    this.geometry,
    this.patternsAllowed = true,
    this.additionalSelection = const {},
    this.onPortableContext,
    this.canFillPortableCell,
    this.onFillPortableCell,
    this.portableActions,
  });
  final DocumentLayoutDraft draft;
  final DocumentDataProvider provider;
  final DocumentElement element;
  final int? selectedId;
  final Set<int> additionalSelection;
  final ValueChanged<DocumentElement> onElement;
  final bool edge, direct, patternsAllowed;
  final DocumentPortableCanvasActions? portableActions;
  final void Function(DocumentElement, Offset)? onPortableContext;
  final bool Function(int, DocumentElementKind)? canFillPortableCell;
  final void Function(int, DocumentElementKind)? onFillPortableCell;
  final DocumentGeometry? geometry;

  @override
  Widget build(BuildContext context) {
    final style = element.style;
    final sourceId = geometry?.sourceId(element.id) ?? element.id;
    final portable = draft.portable != null;
    final gridCell =
        portable &&
        (geometry?.grids[element.parentId]?.cells.containsKey(element.id) ??
            false);
    final selected =
        (selectedId == sourceId || additionalSelection.contains(sourceId)) &&
        !gridCell;
    DocumentElement? original() =>
        draft.elements.where((e) => e.id == sourceId).firstOrNull;
    final content = GestureDetector(
      onTap: () {
        final e = original();
        if (e != null) onElement(e);
      },
      onSecondaryTapDown: portable && onPortableContext != null
          ? (details) {
              final e = original();
              if (e != null) onPortableContext!(e, details.globalPosition);
            }
          : null,
      onLongPressStart: portable && onPortableContext != null
          ? (details) {
              final e = original();
              if (e != null) onPortableContext!(e, details.globalPosition);
            }
          : null,
      behavior: HitTestBehavior.opaque,
      child: Stack(
        fit: StackFit.expand,
        clipBehavior: portable ? Clip.none : Clip.hardEdge,
        children: [
          Opacity(
            opacity: style.opacity,
            child: portable
                ? _portableContent(context)
                : style.radiusMm == 0
                ? Container(
                    decoration: BoxDecoration(
                      color: Color(style.fill),
                      border: _border(style),
                    ),
                    padding: EdgeInsets.all(style.paddingMm * 2),
                    child: ClipRect(child: _content(context)),
                  )
                : ClipRRect(
                    borderRadius: BorderRadius.circular(style.radiusMm * 2),
                    child: CustomPaint(
                      painter: _RoundedDocumentBorder(style),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          (style.border.left + style.paddingMm) * 2,
                          (style.border.top + style.paddingMm) * 2,
                          (style.border.right + style.paddingMm) * 2,
                          (style.border.bottom + style.paddingMm) * 2,
                        ),
                        child: ClipRect(child: _content(context)),
                      ),
                    ),
                  ),
          ),
          if (selected)
            IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Theme.of(context).colorScheme.primary,
                    width: 1.5,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
    if (direct) {
      Widget result =
          gridCell && canFillPortableCell != null && onFillPortableCell != null
          ? _cellDrop(context, sourceId, content)
          : content;
      final cell = element.portable?.cell, parentId = element.parentId;
      if (gridCell &&
          portableActions != null &&
          cell != null &&
          parentId != null &&
          geometry!.sourceId(parentId) == parentId &&
          sourceId == element.id) {
        result = _gridMoveDrop(parentId, cell, sourceId, result);
      }
      return result;
    }
    if (edge)
      return Padding(
        padding: EdgeInsets.all(style.marginMm * 2),
        child: Align(
          alignment: _alignment(style.alignment),
          child: FractionallySizedBox(
            widthFactor: style.widthPercent / 100,
            heightFactor: 1,
            child: content,
          ),
        ),
      );
    return Padding(
      padding: EdgeInsets.all(style.marginMm * 2),
      child: Align(
        alignment: _alignment(style.alignment),
        child: FractionallySizedBox(
          widthFactor: style.widthPercent / 100,
          child: SizedBox(height: style.heightMm * 2, child: content),
        ),
      ),
    );
  }

  Widget _cellDrop(BuildContext context, int sourceId, Widget child) =>
      DragTarget<DocumentElementKind>(
        onWillAcceptWithDetails: (d) =>
            canFillPortableCell?.call(sourceId, d.data) ?? false,
        onAcceptWithDetails: (d) => onFillPortableCell?.call(sourceId, d.data),
        builder: (context, candidates, rejected) => candidates.isEmpty
            ? child
            : Stack(
                fit: StackFit.expand,
                children: [
                  child,
                  IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Theme.of(
                          context,
                        ).colorScheme.primary.withValues(alpha: .12),
                        border: Border.all(
                          color: Theme.of(context).colorScheme.primary,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      );

  Widget _gridMoveDrop(
    int groupId,
    DocumentGridCell cell,
    int? ownerId,
    Widget child,
  ) {
    final actions = portableActions;
    if (actions == null || actions.mode == DocumentCanvasMode.pan) return child;
    return DragTarget<int>(
      onWillAcceptWithDetails: (d) =>
          actions.canMoveGrid(d.data, groupId, cell, ownerId),
      onAcceptWithDetails: (d) =>
          actions.moveGrid(d.data, groupId, cell, ownerId),
      builder: (context, accepted, rejected) => accepted.isEmpty
          ? child
          : Stack(
              fit: StackFit.expand,
              children: [
                child,
                IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Theme.of(
                        context,
                      ).colorScheme.primary.withValues(alpha: .15),
                      border: Border.all(
                        color: Theme.of(context).colorScheme.primary,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _holeDrop(int groupId, DocumentGridSlotGeometry slot, Widget child) {
    final actions = portableActions;
    if (actions == null || actions.mode == DocumentCanvasMode.pan)
      return IgnorePointer(child: child);
    return _gridMoveDrop(
      groupId,
      DocumentGridCell(row: slot.row, column: slot.column),
      null,
      DragTarget<DocumentElementKind>(
        onWillAcceptWithDetails: (d) =>
            actions.canFillHole(groupId, slot.row, slot.column, d.data),
        onAcceptWithDetails: (d) =>
            actions.fillHole(groupId, slot.row, slot.column, d.data),
        builder: (context, accepted, rejected) => accepted.isEmpty
            ? SizedBox.expand(child: child)
            : ColoredBox(
                color: Theme.of(
                  context,
                ).colorScheme.primary.withValues(alpha: .15),
                child: child,
              ),
      ),
    );
  }

  Widget _freeDrop(BuildContext groupContext, int id, Widget child) {
    final actions = portableActions;
    if (actions == null || actions.mode == DocumentCanvasMode.pan) return child;
    DocumentPosition? position(Offset global) {
      final box = groupContext.findRenderObject();
      if (box is! RenderBox || !box.attached || !box.hasSize) return null;
      final p = box.globalToLocal(global);
      if (!p.dx.isFinite ||
          !p.dy.isFinite ||
          p.dx < 0 ||
          p.dy < 0 ||
          p.dx > box.size.width ||
          p.dy > box.size.height)
        return null;
      return DocumentPosition(p.dx / 2, p.dy / 2);
    }

    return DragTarget<int>(
      onWillAcceptWithDetails: (d) {
        final p = position(d.offset);
        return p != null && actions.canMoveFree(d.data, id, p);
      },
      onAcceptWithDetails: (d) {
        final p = position(d.offset);
        if (p != null) actions.moveFree(d.data, id, p);
      },
      builder: (context, accepted, rejected) => DragTarget<DocumentElementKind>(
        onWillAcceptWithDetails: (d) => actions.canAddFree(id, d.data),
        onAcceptWithDetails: (d) {
          final p = position(d.offset);
          if (p != null) actions.addFree(id, d.data, p);
        },
        builder: (context, kinds, rejectedKinds) => Stack(
          fit: StackFit.expand,
          children: [
            child,
            if (accepted.isNotEmpty || kinds.isNotEmpty)
              IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Theme.of(context).colorScheme.primary,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _portableContent(BuildContext context) {
    final s = element.style;
    final b = geometry!.effectiveBorders[element.id] ?? s.border;
    final parent = geometry!.elements[element.parentId];
    final collapsed =
        parent?.portable?.grid?.borderPolicy == DocumentBorderPolicy.collapse;
    final padding = EdgeInsets.fromLTRB(
      (b.left + s.paddingMm) * 2,
      (b.top + s.paddingMm) * 2,
      (b.right + s.paddingMm) * 2,
      (b.bottom + s.paddingMm) * 2,
    );
    final pattern =
        element.portable?.borderPatterns ??
        const <DocumentSide, DocumentStrokePattern>{};
    final allSolid = pattern.values.every(
      (p) => p == DocumentStrokePattern.solid,
    );
    final body = Padding(padding: padding, child: _content(context));
    if (collapsed) return ColoredBox(color: Color(s.fill), child: body);
    if (s.radiusMm > 0) {
      final box = geometry!.physicalPlacements[element.id]!;
      if (_hasPatternedBorder(element) &&
          _validRoundedRing(s, box.width, box.height)) {
        final roundedPattern = _uniformRoundedPattern(
          element,
          box.width,
          box.height,
        );
        return CustomPaint(
          painter: roundedPattern == null
              ? _PortableMixedRoundedPainter(
                  s,
                  pattern,
                  patternsAllowed: patternsAllowed,
                )
              : _PortableRoundedPatternPainter(
                  s,
                  roundedPattern,
                  patternsAllowed: patternsAllowed,
                ),
          child: body,
        );
      }
      // An impossible patterned ring is still a visible diagnostic.
      return CustomPaint(
        painter: _RoundedDocumentBorder(
          allSolid || !_hasPatternedBorder(element)
              ? s
              : s.copyWith(borderColor: 0xFFB45309),
        ),
        child: body,
      );
    }
    final uniformWidth = DocumentSide.values.every(
      (side) => s.border.at(side) == s.border.top,
    );
    if (allSolid && uniformWidth)
      return DecoratedBox(
        decoration: BoxDecoration(color: Color(s.fill), border: _border(s)),
        child: body,
      );
    return CustomPaint(
      painter: _PortableFramePainter(
        s,
        pattern,
        patternsAllowed: patternsAllowed,
      ),
      child: body,
    );
  }

  Widget _content(BuildContext context) {
    final e = element, style = e.style;
    final s = documentSampleStrings(context, draft);
    final portable = draft.portable != null;
    final appearance = e.data?.appearance ?? const DocumentCellStyle();
    final textStyle = portable
        ? null
        : documentDataTextStyle(context, style, appearance);
    final inherited = portable
        ? documentInheritedDirection(draft, e, geometry!.elements)
        : null;
    DocumentResolvedTypography typography(
      String label,
      DocumentCellStyle cell,
      double width, {
      double? height,
      bool header = false,
      DocumentResolvedInlineText? cellInline,
    }) => documentResolveTypography(
      draft: draft,
      element: e,
      text: label,
      appearance: cell,
      inheritedDirection: inherited!,
      widthPx: width,
      heightPx: height,
      header: header,
      cellInline: cellInline,
    );
    switch (e.kind) {
      case DocumentElementKind.text:
      case DocumentElementKind.field:
        if (portable) {
          if (e.textRuns.isNotEmpty && e.resolvedInlineText?.canRender != true) {
            return const Center(child: Icon(Icons.warning_amber_rounded, size: 12));
          }
          final deferred =
              geometry!.geometryIssues[e.id]?.contains(
                DocumentGeometryIssue.rotationDeferred,
              ) ??
              false;
          if (deferred)
            return Center(
              child: Semantics(
                label: DocumentGeometryIssue.rotationDeferred.name,
                child: Icon(
                  Icons.warning_amber_rounded,
                  key: ValueKey('document-v4-rotation-deferred-${e.id}'),
                  size: 12,
                  color: Color(style.ink),
                ),
              ),
            );
          final measured = geometry!.contentMeasurements[e.id];
          return LayoutBuilder(
            builder: (context, constraints) {
              final input = typography(
                documentPortableSampleText(draft, e, s),
                appearance,
                measured == null
                    ? constraints.maxWidth
                    : measured.availableWidthMm * 2,
                height: measured == null
                    ? constraints.maxHeight
                    : measured.availableHeightMm == null
                    ? null
                    : measured.availableHeightMm! * 2,
              );
              return input.framedParagraph(
                key: ValueKey('document-v4-text-${e.id}'),
              );
            },
          );
        }
        final glyphs = Text(
          documentSampleText(e, s),
          style: textStyle,
          textAlign: documentDataTextAlign(style, appearance),
          softWrap: appearance.wrap ?? true,
          maxLines: documentDataMaxLines(appearance),
          textHeightBehavior: const TextHeightBehavior(),
          overflow: appearance.overflow == DocumentCellOverflow.ellipsis
              ? TextOverflow.ellipsis
              : TextOverflow.clip,
        );
        return Align(alignment: _alignment(style.alignment), child: glyphs);
      case DocumentElementKind.image:
        final asset = e.imageSource == DocumentImageSource.localAsset
            ? draft.assets[e.assetId]
            : null;
        final fit = switch (e.imageFit) {
          DocumentImageFit.contain => BoxFit.contain,
          DocumentImageFit.cover => BoxFit.cover,
          DocumentImageFit.stretch => BoxFit.fill,
        };
        final pinned = _PinnedPaintScope.maybeOf(context);
        if (pinned != null) {
          final image = pinned.images[asset?.id];
          if (image == null) {
            if (e.assetId == null || e.imageSource == DocumentImageSource.companyLogo)
              return const SizedBox.expand();
            throw DocumentOutputException(OutputIssue.unsupported,
              sourceId: geometry?.sourceId(e.id) ?? e.id);
          }
          return RawImage(image: image, fit: fit, filterQuality: FilterQuality.high);
        }
        if (asset != null)
          return _DraftImage(key: ValueKey(asset.id), asset: asset, fit: fit);
        if (draft.usesUniversalPaper) {
          if (documentBlankOutput(provider)) return const SizedBox.expand();
          // The missing-image badge is editor-only and must fit the existing box.
          return Center(
            child: Tooltip(
              message: e.imageSource == DocumentImageSource.companyLogo
                  ? s.companyLogo : s.imageMissing,
              child: const FittedBox(
                fit: BoxFit.scaleDown,
                child: Icon(Icons.image_outlined,
                  size: documentPlaceholderIconPx, color: Color(0xFF667085)),
              ),
            ),
          );
        }
        if (portable)
          return LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final layout = documentPortablePlaceholderLayout(
                context,
                draft,
                e,
                width,
                heightPx: constraints.maxHeight,
                inheritedDirection: inherited,
              );
              const icon = SizedBox(
                width: documentPlaceholderIconPx,
                height: documentPlaceholderIconPx,
                child: Icon(
                  Icons.image_outlined,
                  size: documentPlaceholderIconPx,
                  color: Color(0xFF667085),
                ),
              );
              final input = layout.typography;
              final glyphs = input == null
                  ? null
                  : ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: input.widthPx),
                      child: input.paragraph(
                        key: ValueKey('document-v4-placeholder-${e.id}'),
                      ),
                    );
              final child = glyphs == null
                  ? icon
                  : layout.inline
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        icon,
                        const SizedBox(width: documentPlaceholderGapPx),
                        glyphs,
                      ],
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [icon, glyphs],
                    );
              return OverflowBox(
                alignment: Alignment.center,
                minHeight: 0,
                maxHeight: double.infinity,
                maxWidth: math.max(width, documentPlaceholderIconPx),
                minWidth: 0,
                child: Align(heightFactor: 1, child: child),
              );
            },
          );
        return FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.image_outlined,
                color: Color(0xFF667085),
                size: 16,
              ),
              const SizedBox(width: 3),
              if (!edge)
                Text(
                  e.imageSource == DocumentImageSource.companyLogo
                      ? s.companyLogo
                      : s.imageMissing,
                  style: textStyle,
                ),
            ],
          ),
        );
      case DocumentElementKind.line:
        if (portable)
          return CustomPaint(
            painter: _PortableLinePainter(e, patternsAllowed),
            child: const SizedBox.expand(),
          );
        return Center(
          child: Container(
            height: math.max(1.0, style.border.top * 2),
            color: Color(style.borderColor),
          ),
        );
      case DocumentElementKind.box:
        return const SizedBox.expand();
      case DocumentElementKind.spacer:
        return const SizedBox.expand();
      case DocumentElementKind.group:
        final children =
            geometry?.childrenOf(e.id) ?? const <DocumentPlacement>[];
        final grid = geometry?.grids[e.id];
        final free = portable && e.portable?.layout == DocumentGroupLayout.free;
        if (children.isEmpty &&
            grid == null &&
            !(free && portableActions != null)) {
          final issues =
              geometry?.dataIssues[e.id] ?? const <DocumentDataIssue>{};
          if (portable && (issues.isEmpty ||
              (_PinnedPaintScope.maybeOf(context) != null &&
               issues.every(documentOptionalOutputIssue)))) return const SizedBox.expand();
          final label =
              provider is DocumentRuntimeDataProvider && issues.isNotEmpty
              ? documentIssueLabel(provider, issues)
              : issues.contains(DocumentDataIssue.empty)
              ? provider.emptyLabel
              : issues.contains(DocumentDataIssue.missing)
              ? provider.missingLabel
              : s.group;
          if (portable)
            return LayoutBuilder(
              builder: (context, c) => typography(
                label,
                appearance,
                c.maxWidth,
                height: c.maxHeight,
              ).framedParagraph(),
            );
          return Center(child: Text(label, style: textStyle));
        }
        final byId = geometry!.elements;
        return LayoutBuilder(
          builder: (groupContext, constraints) {
            final actions = portableActions;
            final sourceGroup = portable && geometry!.sourceId(e.id) == e.id;
            Widget childPreview(DocumentPlacement p) {
              final item = byId[p.id]!;
              final preview = _ElementPreview(
                draft: draft,
                provider: provider,
                element: item,
                selectedId: selectedId,
                additionalSelection: additionalSelection,
                onElement: onElement,
                direct: true,
                geometry: geometry,
                patternsAllowed: patternsAllowed,
                onPortableContext: onPortableContext,
                canFillPortableCell: canFillPortableCell,
                onFillPortableCell: onFillPortableCell,
                portableActions: actions,
              );
              if (!free ||
                  !sourceGroup ||
                  actions == null ||
                  geometry!.sourceId(p.id) != p.id)
                return preview;
              final source = draft.elements
                  .where((a) => a.id == p.id)
                  .firstOrNull;
              if (source == null) return preview;
              return _ElementGesture(
                element: source,
                placement: p,
                peers: children,
                regionContext: groupContext,
                width: constraints.maxWidth / 2,
                height: constraints.maxHeight / 2,
                mode: actions.mode,
                snap: actions.snap,
                onElement: onElement,
                onBegin: actions.begin,
                onEnd: actions.end,
                onCancel: actions.cancel,
                isEditing: actions.isEditing,
                onPlace: actions.place,
                selected: selectedId == p.id,
                child: preview,
              );
            }

            final stack = Stack(
              clipBehavior: portable ? Clip.none : Clip.hardEdge,
              children: [
                // A hole has allocated geometry but no authored fill, stroke or ID.
                if (grid != null)
                  for (final slot in grid.slots)
                    if (slot.ownerId == null)
                      Positioned(
                        key: ValueKey(
                          'document-v4-hole-${e.id}-${slot.row}-${slot.column}',
                        ),
                        left: slot.bounds.x * 2,
                        top: slot.bounds.y * 2,
                        width: slot.bounds.width * 2,
                        height: slot.bounds.height * 2,
                        child: sourceGroup
                            ? _holeDrop(e.id, slot, const SizedBox.expand())
                            : const IgnorePointer(child: SizedBox.expand()),
                      ),
                for (final p in children) ...[
                  if (grid?.cells[p.id] case final DocumentPhysicalRect cell)
                    Positioned(
                      key: ValueKey('document-v4-cell-${p.id}'),
                      left: cell.x * 2,
                      top: cell.y * 2,
                      width: cell.width * 2,
                      height: cell.height * 2,
                      child: Builder(
                        builder: (context) {
                          final id = geometry!.sourceId(p.id);
                          final original = draft.elements
                              .where((e) => e.id == id)
                              .firstOrNull;
                          final hit = GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              if (original != null) onElement(original);
                            },
                            onSecondaryTapDown: onPortableContext == null
                                ? null
                                : (d) {
                                    if (original != null)
                                      onPortableContext!(
                                        original,
                                        d.globalPosition,
                                      );
                                  },
                            onLongPressStart: onPortableContext == null
                                ? null
                                : (d) {
                                    if (original != null)
                                      onPortableContext!(
                                        original,
                                        d.globalPosition,
                                      );
                                  },
                            child: const SizedBox.expand(),
                          );
                          final palette =
                              canFillPortableCell == null ||
                                  onFillPortableCell == null
                              ? hit
                              : _cellDrop(context, id, hit);
                          final allocation = original?.portable?.cell;
                          return sourceGroup && id == p.id && allocation != null
                              ? _gridMoveDrop(e.id, allocation, id, palette)
                              : palette;
                        },
                      ),
                    ),
                  Positioned(
                    key: portable
                        ? ValueKey('document-v4-element-${p.id}')
                        : ValueKey(p.id),
                    left: p.x * 2,
                    top: p.y * 2,
                    width: p.width * 2,
                    height: p.height * 2,
                    child: childPreview(p),
                  ),
                ],
                if (grid != null && grid.borders.isNotEmpty)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        key: ValueKey('document-v4-seams-${e.id}'),
                        painter: _GridSeamPainter(
                          grid.borders,
                          geometry!.elements,
                          patternsAllowed,
                        ),
                      ),
                    ),
                  ),
                if (grid != null &&
                    (selectedId != null || additionalSelection.isNotEmpty))
                  for (final entry in grid.cells.entries)
                    if (geometry!.sourceId(entry.key) == selectedId ||
                        additionalSelection.contains(
                          geometry!.sourceId(entry.key),
                        ))
                      Positioned(
                        left: entry.value.x * 2,
                        top: entry.value.y * 2,
                        width: entry.value.width * 2,
                        height: entry.value.height * 2,
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: Theme.of(context).colorScheme.primary,
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                if (grid != null &&
                    sourceGroup &&
                    actions != null &&
                    selectedId == e.id &&
                    actions.mode == DocumentCanvasMode.resize)
                  ..._gridTrackHandles(
                    groupContext,
                    e.id,
                    grid,
                    actions,
                    constraints.maxWidth,
                    constraints.maxHeight,
                  ),
              ],
            );
            return free && sourceGroup
                ? _freeDrop(groupContext, e.id, stack)
                : stack;
          },
        );
      case DocumentElementKind.table:
        final pinned = _PinnedPaintScope.maybeOf(context);
        final id = geometry?.sourceId(e.id) ?? e.id;
        final frozen = pinned?.page.tablePaintData[id];
        if (pinned != null && frozen == null) {
          throw DocumentOutputException(OutputIssue.unsupported, sourceId: id);
        }
        final data = frozen?.data ?? documentSampleTableData(e, s, provider);
        final slice = pinned?.page.datasetSlices[id];
        final showHeader = slice?.showTableHeader ?? true;
        Widget cell(
          DocumentResolvedCell value,
          double contentWidthPx, {
          bool header = false,
        }) => ColoredBox(
          color: Color(value.style.fill ?? 0x00000000),
          child: Padding(
            padding: const EdgeInsets.all(2),
            child: portable
                ? typography(
                    value.text,
                    value.style,
                    contentWidthPx,
                    header: header,
                    cellInline: value.inline,
                  ).paragraph()
                : Text(
                    value.text,
                    style: documentDataTextStyle(
                      context,
                      style,
                      value.style,
                      header: header,
                    ),
                    textAlign: documentDataTextAlign(style, value.style),
                    softWrap: value.style.wrap ?? true,
                    maxLines: documentDataMaxLines(value.style),
                    overflow:
                        value.style.overflow == DocumentCellOverflow.ellipsis
                        ? TextOverflow.ellipsis
                        : TextOverflow.clip,
                    textHeightBehavior: const TextHeightBehavior(),
                  ),
          ),
        );
        return LayoutBuilder(
          builder: (context, c) {
            final widths = data.widths(c.maxWidth / 2);
            if (widths == null)
              return portable
                  ? typography(
                      s.clipped,
                      appearance,
                      c.maxWidth,
                      height: c.maxHeight,
                    ).framedParagraph()
                  : Center(child: Text(s.clipped, style: textStyle));
            final table = Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: widths.fold<double>(0, (n, w) => n + w) * 2,
                  child: Table(
                    columnWidths: {
                      for (var i = 0; i < widths.length; i++)
                        i: FixedColumnWidth(widths[i] * 2),
                    },
                    border: e.grid
                        ? TableBorder.all(
                            color: Color(style.borderColor),
                            width: .5,
                          )
                        : null,
                    children: [
                      if (showHeader) TableRow(
                        decoration: BoxDecoration(color: Color(e.headerColor)),
                        children: [
                          for (var i = 0; i < data.columns.length; i++)
                            cell(
                              frozen?.headers[i] ?? documentSampleTableHeader(
                                e,
                                data.columns[i],
                                provider,
                              ),
                              widths[i] * 2 - 4,
                              header: true,
                            ),
                        ],
                      ),
                      for (var r = 0; r < data.rows.length; r++)
                        TableRow(
                          decoration: e.striped && (r + (slice?.firstOrdinal ?? 1) - 1).isOdd
                              ? BoxDecoration(color: Color(e.stripeColor))
                              : null,
                          children: [
                            for (var i = 0; i < data.rows[r].length; i++)
                              cell(data.rows[r][i], widths[i] * 2 - 4),
                          ],
                        ),
                    ],
                  ),
                ),
                if (data.message != null)
                  Padding(
                    padding: const EdgeInsets.all(2),
                    child: portable
                        ? typography(
                            data.message!,
                            appearance,
                            math.max(1e-8, c.maxWidth - 4),
                          ).paragraph()
                        : Text(data.message!, style: textStyle),
                  ),
              ],
            );
            return Align(
              alignment: AlignmentDirectional.topStart,
              child: portable
                  ? OverflowBox(
                      alignment: Alignment.topLeft,
                      minHeight: 0,
                      maxHeight: double.infinity,
                      child: table,
                    )
                  : SingleChildScrollView(
                      primary: false,
                      physics: const NeverScrollableScrollPhysics(),
                      child: table,
                    ),
            );
          },
        );
    }
  }
}

/// Output context is installed only for the detached page. Descendants
/// use the same paint widgets, with pinned tables and decoded original assets.
class _PinnedPaintScope extends InheritedWidget {
  const _PinnedPaintScope({required this.page, required this.images, required super.child});
  final DocumentOutputPage page;
  final Map<String, ui.Image> images;
  static _PinnedPaintScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_PinnedPaintScope>();
  @override
  bool updateShouldNotify(_PinnedPaintScope oldWidget) =>
      page != oldWidget.page || images != oldWidget.images;
}

/// Paint only already-resolved physical stroke segments. Dash/dot phase is
/// measured along the entire physical axis, not restarted at each cell.
void _paintDocumentStroke(
  Canvas canvas,
  DocumentGridBorderSegment s, {
  required bool patternsAllowed,
  double opacity = 1,
  BlendMode blendMode = BlendMode.srcOver,
}) {
  final start = s.startMm * 2,
      end = s.endMm * 2,
      normal = s.normalMm * 2,
      w = s.widthMm * 2;
  if (w <= 0 || end <= start) return;
  final color = Color(s.color);
  final paint = Paint()
    ..color = color.withValues(alpha: color.a * opacity)
    ..blendMode = blendMode;
  Rect band(double a, double b, double n, double width) => s.horizontal
      ? Rect.fromLTRB(a, n - width / 2, b, n + width / 2)
      : Rect.fromLTRB(n - width / 2, a, n + width / 2, b);
  void strip(double a, double b, double n, double width) {
    if (b > a) canvas.drawRect(band(a, b, n, width), paint);
  }

  switch (s.pattern) {
    case DocumentStrokePattern.solid:
      strip(start, end, normal, w);
    case DocumentStrokePattern.doubleLine:
      strip(start, end, normal - w / 3, w / 3);
      strip(start, end, normal + w / 3, w / 3);
    case DocumentStrokePattern.dashed:
    case DocumentStrokePattern.dotted:
      final dotted = s.pattern == DocumentStrokePattern.dotted;
      final period = w * (dotted ? 2 : 5);
      final phase = s.phaseOriginMm * 2;
      // Subpixel periods can imply billions of operations on hostile input.
      // Report a visible unresolved stroke rather than claim a faithful paint.
      if (!patternsAllowed ||
          !period.isFinite ||
          period <= 0 ||
          (end - start) / period > 4096 ||
          ((start - phase) / period).abs() > 1e12 ||
          start + period == start) {
        canvas.drawRect(
          band(start, end, normal, math.max(w, 1.0)),
          Paint()
            ..color = const Color(0xFFB45309)
            ..blendMode = blendMode,
        );
        return;
      }
      var x = start - ((start - phase) % period);
      canvas.save();
      // This clips only the stroke pattern at its authored segment endpoints,
      // never an element, cell, or overflowing document content.
      canvas.clipRect(band(start, end, normal, w), doAntiAlias: false);
      for (var i = 0; i < 4098 && x < end + w / 2; i++, x += period) {
        if (dotted) {
          canvas.drawCircle(
            s.horizontal ? Offset(x, normal) : Offset(normal, x),
            w / 2,
            paint,
          );
        } else {
          strip(math.max(start, x), math.min(end, x + 3 * w), normal, w);
        }
      }
      canvas.restore();
  }
}

/// Bound mark creation across the complete physical page, not merely one
/// cell. No viewport/zoom dimensions participate in this paint budget.
/// Shared render preflight for the existing Canvas and a local repair candidate.
/// This is a conservative source-level check, not pixel/glyph acceptance.
bool documentPortableRenderFits(Iterable<DocumentGeometry> regions) =>
    _portablePatternBudgetOk(regions) && !_portableUnsupportedRadius(regions);

/// Uses the exact render preflight predicates; no pixel or font result is inferred.
List<DocumentDiagnostic> documentPortableRenderDiagnostics(
  DocumentLayoutDraft draft,
  Map<DocumentRegion, DocumentGeometry> regions,
) {
  final indexes = {
    for (var i = 0; i < draft.elements.length; i++) draft.elements[i].id: i,
  };
  final issues = <DocumentDiagnostic>[
    if (!_portablePatternBudgetOk(regions.values))
      const DocumentDiagnostic(
        code: 'rendering.patternBudget',
        severity: DocumentDiagnosticSeverity.warning,
        category: DocumentDiagnosticCategory.rendering,
        renderIssue: DocumentRenderIssue.patternBudget,
      ),
  ];
  for (final entry in regions.entries) {
    final g = entry.value;
    for (final placement in g.physicalPlacements.entries) {
      final e = g.elements[placement.key]!;
      if (!_unsupportedRadius(
        g,
        e,
        placement.value.width,
        placement.value.height,
      ))
        continue;
      final id = g.sourceId(placement.key), i = indexes[id];
      if (i == null) continue;
      final source = draft.elements[i];
      issues.add(
        DocumentDiagnostic(
          code: 'rendering.patternedRadius',
          severity: DocumentDiagnosticSeverity.warning,
          category: DocumentDiagnosticCategory.rendering,
          renderIssue: DocumentRenderIssue.patternedRadius,
          elementId: id,
          parentId: source.parentId,
          kind: source.kind,
          region: entry.key,
          sourceIndex: i,
          schemaPath: '${String.fromCharCode(36)}.elements[$i].style.radiusMm',
          bounds: g.pagePlacement(placement.key),
        ),
      );
    }
  }
  return DocumentDiagnostics.normalize(issues);
}

bool _unsupportedRadius(
  DocumentGeometry g,
  DocumentElement e,
  double width,
  double height,
) {
  final collapsed =
      g.elements[e.parentId]?.portable?.grid?.borderPolicy ==
      DocumentBorderPolicy.collapse;
  return !collapsed &&
      e.style.radiusMm > 0 &&
      _hasPatternedBorder(e) &&
      !_validRoundedRing(e.style, width, height);
}

bool _portableUnsupportedRadius(Iterable<DocumentGeometry> regions) =>
    regions.any(
      (g) => g.physicalPlacements.entries.any((entry) {
        final e = g.elements[entry.key]!;
        return _unsupportedRadius(g, e, entry.value.width, entry.value.height);
      }),
    );

bool _portablePatternBudgetOk(Iterable<DocumentGeometry> regions) {
  const pageLimit = 65536;
  var count = 0;
  bool reserve(
    DocumentStrokePattern pattern,
    double width,
    double start,
    double end,
  ) {
    if (pattern == DocumentStrokePattern.solid ||
        pattern == DocumentStrokePattern.doubleLine ||
        width <= 0 ||
        end <= start)
      return true;
    final period = width * (pattern == DocumentStrokePattern.dotted ? 2 : 5);
    final marks = (end - start) / period;
    if (!period.isFinite ||
        period <= 0 ||
        !marks.isFinite ||
        marks > 4096 ||
        (start / period).abs() > 1e12 ||
        start + period == start)
      return false;
    count += marks.ceil() + 2;
    return count <= pageLimit;
  }

  for (final g in regions) {
    for (final grid in g.grids.values) {
      for (final s in grid.borders) {
        if (!reserve(s.pattern, s.widthMm, s.startMm, s.endMm)) return false;
      }
    }
    for (final entry in g.physicalPlacements.entries) {
      final e = g.elements[entry.key]!, box = entry.value;
      final style = e.style;
      final collapsed =
          g.elements[e.parentId]?.portable?.grid?.borderPolicy ==
          DocumentBorderPolicy.collapse;
      if (!collapsed && style.radiusMm > 0) {
        final pattern = _uniformRoundedPattern(e, box.width, box.height);
        // Rectangular perimeter is a conservative upper bound for the curve.
        if (pattern != null) {
          if (!reserve(
            pattern,
            style.border.top,
            0,
            2 * (box.width + box.height),
          ))
            return false;
        } else if (_validRoundedRing(style, box.width, box.height)) {
          // Mixed widths use one bounded perimeter metric per patterned side.
          for (final side in DocumentSide.values) {
            if (!reserve(
              e.portable?.borderPatterns[side] ?? DocumentStrokePattern.solid,
              style.border.at(side),
              0,
              2 * (box.width + box.height),
            ))
              return false;
          }
        }
      }
      if (!collapsed && style.radiusMm == 0) {
        for (final side in DocumentSide.values) {
          final horizontal =
              side == DocumentSide.top || side == DocumentSide.bottom;
          if (!reserve(
            e.portable?.borderPatterns[side] ?? DocumentStrokePattern.solid,
            style.border.at(side),
            0,
            horizontal ? box.width : box.height,
          ))
            return false;
        }
      }
      if (e.kind == DocumentElementKind.line) {
        final b = g.effectiveBorders[e.id] ?? style.border;
        if (!reserve(
          e.portable?.linePattern ?? DocumentStrokePattern.solid,
          style.border.top > 0 ? style.border.top : .5,
          0,
          box.width - b.left - b.right - 2 * style.paddingMm,
        ))
          return false;
      }
    }
  }
  return true;
}

class _GridSeamPainter extends CustomPainter {
  const _GridSeamPainter(this.segments, this.elements, this.patternsAllowed);
  final List<DocumentGridBorderSegment> segments;
  final Map<int, DocumentElement> elements;
  final bool patternsAllowed;
  double _opacity(DocumentGridBorderSegment s) =>
      elements[s.ownerId]?.style.opacity ?? 1;
  @override
  void paint(Canvas canvas, Size size) {
    // Resolve orthogonal intersections in an isolated transparent layer.
    // The existing segment order is retained: the later *painted mark*
    // replaces the earlier mark at a crossing; pattern gaps do not erase it.
    // Composite the resulting seam field over the cell fills exactly once.
    canvas.saveLayer(null, Paint());
    // Collinear touching segments with identical visual ownership can share
    // one paint operation, preventing a raster seam at a span intersection.
    DocumentGridBorderSegment? pending;
    void flush() {
      if (pending != null)
        _paintDocumentStroke(
          canvas,
          pending!,
          patternsAllowed: patternsAllowed,
          opacity: _opacity(pending!),
          blendMode: BlendMode.src,
        );
      pending = null;
    }

    for (final next in segments) {
      final old = pending;
      if (old != null &&
          old.horizontal == next.horizontal &&
          (old.normalMm - next.normalMm).abs() < 1e-8 &&
          old.widthMm == next.widthMm &&
          old.color == next.color &&
          old.pattern == next.pattern &&
          _opacity(old) == _opacity(next) &&
          ((old.endMm - next.startMm).abs() < 1e-8 ||
              (next.endMm - old.startMm).abs() < 1e-8)) {
        final start = math.min(old.startMm, next.startMm),
            end = math.max(old.endMm, next.endMm);
        // Keep the per-paint bound even when many adjacent tracks coalesce.
        final period =
            old.widthMm * (old.pattern == DocumentStrokePattern.dotted ? 2 : 5);
        if (old.pattern == DocumentStrokePattern.solid ||
            old.pattern == DocumentStrokePattern.doubleLine ||
            (end - start) / period <= 4096) {
          pending = DocumentGridBorderSegment(
            horizontal: old.horizontal,
            normalMm: old.normalMm,
            startMm: start,
            endMm: end,
            widthMm: old.widthMm,
            color: old.color,
            pattern: old.pattern,
            ownerId: old.ownerId,
            side: old.side,
            shared: old.shared,
          );
          continue;
        }
      }
      flush();
      pending = next;
    }
    flush();
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _GridSeamPainter oldDelegate) =>
      oldDelegate.segments != segments ||
      oldDelegate.elements != elements ||
      oldDelegate.patternsAllowed != patternsAllowed;
}

class _PortableFramePainter extends CustomPainter {
  const _PortableFramePainter(
    this.style,
    this.patterns, {
    required this.patternsAllowed,
  });
  final DocumentStyle style;
  final Map<DocumentSide, DocumentStrokePattern> patterns;
  final bool patternsAllowed;
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = Color(style.fill));
    // Resolve overlap even for an impossible inner rectangle, without
    // applying translucent ink multiple times. Fill is outside this layer.
    canvas.saveLayer(rect, Paint());
    final left = style.border.left * 2,
        top = style.border.top * 2,
        right = style.border.right * 2,
        bottom = style.border.bottom * 2;
    final innerValid =
        left + right <= size.width && top + bottom <= size.height;
    for (final side in DocumentSide.values) {
      final w = style.border.at(side);
      if (w <= 0) continue;
      final horizontal =
          side == DocumentSide.top || side == DocumentSide.bottom;
      final normal = switch (side) {
        DocumentSide.top || DocumentSide.left => w / 2,
        DocumentSide.right => size.width / 2 - w / 2,
        DocumentSide.bottom => size.height / 2 - w / 2,
      };
      if (innerValid) {
        // Partition frame corners along the physical miter. This clips paint
        // only, not the content or any measured overflow.
        final points = switch (side) {
          DocumentSide.top => [
            Offset.zero,
            Offset(size.width, 0),
            Offset(size.width - right, top),
            Offset(left, top),
          ],
          DocumentSide.right => [
            Offset(size.width, 0),
            Offset(size.width, size.height),
            Offset(size.width - right, size.height - bottom),
            Offset(size.width - right, top),
          ],
          DocumentSide.bottom => [
            Offset(size.width, size.height),
            Offset(0, size.height),
            Offset(left, size.height - bottom),
            Offset(size.width - right, size.height - bottom),
          ],
          DocumentSide.left => [
            Offset(0, size.height),
            Offset.zero,
            Offset(left, top),
            Offset(left, size.height - bottom),
          ],
        };
        canvas.save();
        canvas.clipPath(Path()..addPolygon(points, true), doAntiAlias: false);
      }
      _paintDocumentStroke(
        canvas,
        DocumentGridBorderSegment(
          horizontal: horizontal,
          normalMm: normal,
          startMm: 0,
          endMm: (horizontal ? size.width : size.height) / 2,
          widthMm: w,
          color: style.borderColor,
          pattern: patterns[side] ?? DocumentStrokePattern.solid,
          ownerId: 0,
          side: side,
          shared: false,
        ),
        patternsAllowed: patternsAllowed,
        blendMode: BlendMode.src,
      );
      if (innerValid) canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PortableFramePainter oldDelegate) =>
      oldDelegate.style != style ||
      oldDelegate.patterns != patterns ||
      oldDelegate.patternsAllowed != patternsAllowed;
}

class _PortableLinePainter extends CustomPainter {
  const _PortableLinePainter(this.element, this.patternsAllowed);
  final DocumentElement element;
  final bool patternsAllowed;
  @override
  void paint(Canvas canvas, Size size) {
    _paintDocumentStroke(
      canvas,
      DocumentGridBorderSegment(
        horizontal: true,
        normalMm: size.height / 4,
        startMm: 0,
        endMm: size.width / 2,
        widthMm: element.style.border.top > 0 ? element.style.border.top : .5,
        color: element.style.borderColor,
        pattern: element.portable?.linePattern ?? DocumentStrokePattern.solid,
        ownerId: element.id,
        side: DocumentSide.top,
        shared: false,
      ),
      patternsAllowed: patternsAllowed,
    );
  }

  @override
  bool shouldRepaint(covariant _PortableLinePainter oldDelegate) =>
      oldDelegate.element != element ||
      oldDelegate.patternsAllowed != patternsAllowed;
}

bool _hasPatternedBorder(DocumentElement e) => DocumentSide.values.any(
  (side) =>
      e.style.border.at(side) > 0 &&
      (e.portable?.borderPatterns[side] ?? DocumentStrokePattern.solid) !=
          DocumentStrokePattern.solid,
);

bool _validRoundedRing(DocumentStyle style, double widthMm, double heightMm) =>
    widthMm.isFinite &&
    heightMm.isFinite &&
    widthMm > style.border.left + style.border.right &&
    heightMm > style.border.top + style.border.bottom;

/// Uniform rings retain their continuous perimeter and historic phase.
DocumentStrokePattern? _uniformRoundedPattern(
  DocumentElement e,
  double widthMm,
  double heightMm,
) {
  final w = e.style.border.top;
  final p =
      e.portable?.borderPatterns[DocumentSide.top] ??
      DocumentStrokePattern.solid;
  if (e.style.radiusMm <= 0 ||
      w <= 0 ||
      p == DocumentStrokePattern.solid ||
      2 * w >= math.min(widthMm, heightMm) ||
      DocumentSide.values.any(
        (side) =>
            e.style.border.at(side) != w ||
            (e.portable?.borderPatterns[side] ?? DocumentStrokePattern.solid) !=
                p,
      ))
    return null;
  return p;
}

class _PortableRoundedPatternPainter extends CustomPainter {
  const _PortableRoundedPatternPainter(
    this.style,
    this.pattern, {
    required this.patternsAllowed,
  });
  final DocumentStyle style;
  final DocumentStrokePattern pattern;
  final bool patternsAllowed;
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final w = style.border.top * 2;
    final radius = math.min(
      style.radiusMm * 2,
      math.min(size.width, size.height) / 2,
    );
    RRect outline(double inset) => RRect.fromRectAndRadius(
      rect.deflate(inset),
      Radius.circular(math.max(0.0, radius - inset)),
    );
    canvas.drawRRect(outline(0), Paint()..color = Color(style.fill));
    if (w <= 0 || 2 * w >= math.min(size.width, size.height)) return;
    final ring = Path()
      ..addRRect(outline(0))
      ..addRRect(outline(w))
      ..fillType = PathFillType.evenOdd;
    final ink = Paint()..color = Color(style.borderColor);
    if (pattern == DocumentStrokePattern.doubleLine) {
      final bands = Path()
        ..addRRect(outline(0))
        ..addRRect(outline(w / 3))
        ..addRRect(outline(2 * w / 3))
        ..addRRect(outline(w))
        ..fillType = PathFillType.evenOdd;
      canvas.drawPath(bands, ink);
      return;
    }
    final metric = (Path()..addRRect(outline(w / 2))).computeMetrics().first;
    final dotted = pattern == DocumentStrokePattern.dotted;
    final period = w * (dotted ? 2 : 5);
    if (!patternsAllowed ||
        !period.isFinite ||
        period <= 0 ||
        metric.length / period > 4096) {
      canvas.drawPath(ring, Paint()..color = const Color(0xFFB45309));
      return;
    }
    final marks = Path();
    for (var i = 0; i < 4098; i++) {
      final start = i * period;
      if (start >= metric.length) break;
      if (dotted) {
        final tangent = metric.getTangentForOffset(start);
        if (tangent != null)
          marks.addOval(
            Rect.fromCircle(center: tangent.position, radius: w / 2),
          );
      } else {
        marks.addPath(
          metric.extractPath(start, math.min(metric.length, start + 3 * w)),
          Offset.zero,
        );
      }
    }
    canvas.save();
    canvas.clipPath(ring);
    if (!dotted) {
      ink.style = PaintingStyle.stroke;
      ink.strokeWidth = w;
      ink.strokeCap = StrokeCap.butt;
      ink.strokeJoin = StrokeJoin.round;
    }
    canvas.drawPath(marks, ink);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PortableRoundedPatternPainter oldDelegate) =>
      oldDelegate.style != style ||
      oldDelegate.pattern != pattern ||
      oldDelegate.patternsAllowed != patternsAllowed;
}

/// The same physical frame, with independently authored side patterns.
/// Each side owns a disjoint miter polygon from the outer corner to a
/// point inside the inner rounded rectangle. The four polygons cover the
/// complete ring, including arcs that lie outside the rectangular strips.
class _PortableMixedRoundedPainter extends CustomPainter {
  const _PortableMixedRoundedPainter(
    this.style,
    this.patterns, {
    required this.patternsAllowed,
  });
  final DocumentStyle style;
  final Map<DocumentSide, DocumentStrokePattern> patterns;
  final bool patternsAllowed;
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final l = style.border.left * 2,
        t = style.border.top * 2,
        r = style.border.right * 2,
        b = style.border.bottom * 2;
    final radius = math.min(
      style.radiusMm * 2,
      math.min(size.width, size.height) / 2,
    );
    RRect outline(double f) {
      Radius corner(double x, double y) => Radius.elliptical(
        math.max(0.0, radius - x * f),
        math.max(0.0, radius - y * f),
      );
      return RRect.fromRectAndCorners(
        Rect.fromLTRB(l * f, t * f, size.width - r * f, size.height - b * f),
        topLeft: corner(l, t),
        topRight: corner(r, t),
        bottomLeft: corner(l, b),
        bottomRight: corner(r, b),
      );
    }

    final outer = outline(0);
    canvas.drawRRect(outer, Paint()..color = Color(style.fill));
    if (!_validRoundedRing(style, size.width / 2, size.height / 2)) return;
    final inner = outline(1);
    final ring = Path()
      ..addRRect(outer)
      ..addRRect(inner)
      ..fillType = PathFillType.evenOdd;
    final doubleBands = Path()
      ..addRRect(outer)
      ..addRRect(outline(1 / 3))
      ..addRRect(outline(2 / 3))
      ..addRRect(inner)
      ..fillType = PathFillType.evenOdd;
    // RRect may scale its radii on narrow boxes. Pick points in the inner
    // rectangle's central band, clamped toward its center. Extend the
    // ownership polygons to that center to cover the entire outer rect.
    final center = inner.outerRect.center;
    final x0 = math.min(center.dx, math.max(l, radius));
    final x1 = math.max(
      center.dx,
      math.min(size.width - r, size.width - radius),
    );
    final y0 = math.min(center.dy, math.max(t, radius));
    final y1 = math.max(
      center.dy,
      math.min(size.height - b, size.height - radius),
    );
    final tl = Offset(x0, y0),
        tr = Offset(x1, y0),
        br = Offset(x1, y1),
        bl = Offset(x0, y1);
    final otl = Offset.zero,
        otr = Offset(size.width, 0),
        obr = Offset(size.width, size.height),
        obl = Offset(0, size.height);
    final metric = (Path()..addRRect(outline(.5))).computeMetrics().first;
    // One transparent field for all four sides. Ownership clipping is hard
    // (not content clipping); alpha of a painted mark replaces earlier ink.
    canvas.saveLayer(rect, Paint());
    for (final side in DocumentSide.values) {
      final w = style.border.at(side) * 2;
      if (w <= 0) continue;
      final points = switch (side) {
        DocumentSide.top => [otl, otr, tr, center, tl],
        DocumentSide.right => [otr, obr, br, center, tr],
        DocumentSide.bottom => [obr, obl, bl, center, br],
        DocumentSide.left => [obl, otl, tl, center, bl],
      };
      final pattern = patterns[side] ?? DocumentStrokePattern.solid;
      final ink = Paint()
        ..color = Color(style.borderColor)
        ..blendMode = BlendMode.src;
      canvas.save();
      canvas.clipPath(Path()..addPolygon(points, true), doAntiAlias: false);
      if (pattern == DocumentStrokePattern.solid) {
        canvas.drawPath(ring, ink);
      } else if (pattern == DocumentStrokePattern.doubleLine) {
        canvas.drawPath(doubleBands, ink);
      } else {
        final dotted = pattern == DocumentStrokePattern.dotted;
        final period = w * (dotted ? 2 : 5);
        if (!patternsAllowed ||
            period <= 0 ||
            !period.isFinite ||
            metric.length / period > 4096) {
          canvas.drawPath(ring, ink..color = const Color(0xFFB45309));
        } else {
          final marks = Path();
          for (var i = 0; i < 4098; i++) {
            final start = i * period;
            if (start >= metric.length) break;
            if (dotted) {
              final tangent = metric.getTangentForOffset(start);
              if (tangent != null)
                marks.addOval(
                  Rect.fromCircle(center: tangent.position, radius: w / 2),
                );
            } else {
              marks.addPath(
                metric.extractPath(
                  start,
                  math.min(metric.length, start + 3 * w),
                ),
                Offset.zero,
              );
            }
          }
          canvas.clipPath(ring);
          if (!dotted) {
            ink.style = PaintingStyle.stroke;
            ink.strokeWidth = w;
            ink.strokeCap = StrokeCap.butt;
            ink.strokeJoin = StrokeJoin.round;
          }
          canvas.drawPath(marks, ink);
        }
      }
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PortableMixedRoundedPainter oldDelegate) =>
      oldDelegate.style != style ||
      oldDelegate.patterns != patterns ||
      oldDelegate.patternsAllowed != patternsAllowed;
}

/// Paint a bounded rounded ring with independent physical side thickness.
/// BoxDecoration's nonuniform border + radius combination is not portable.
class _RoundedDocumentBorder extends CustomPainter {
  const _RoundedDocumentBorder(this.style);
  final DocumentStyle style;
  @override
  void paint(Canvas canvas, Size size) {
    final r = math.min(
      style.radiusMm * 2,
      math.min(size.width, size.height) / 2,
    );
    final rect = Offset.zero & size;
    final outer = RRect.fromRectAndRadius(rect, Radius.circular(r));
    canvas.drawRRect(outer, Paint()..color = Color(style.fill));
    final l = style.border.left * 2,
        t = style.border.top * 2,
        right = style.border.right * 2,
        b = style.border.bottom * 2;
    if (l + t + right + b == 0) return;
    final ring = Path()..addRRect(outer);
    if (size.width > l + right && size.height > t + b) {
      Radius corner(double x, double y) =>
          Radius.elliptical(math.max(0.0, r - x), math.max(0.0, r - y));
      ring.addRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTRB(l, t, size.width - right, size.height - b),
          topLeft: corner(l, t),
          topRight: corner(right, t),
          bottomLeft: corner(l, b),
          bottomRight: corner(right, b),
        ),
      );
      ring.fillType = PathFillType.evenOdd;
    }
    canvas.drawPath(ring, Paint()..color = Color(style.borderColor));
  }

  @override
  bool shouldRepaint(covariant _RoundedDocumentBorder oldDelegate) =>
      oldDelegate.style != style;
}

/// Share encoded bytes between immutable references and cap preview decode
/// dimensions. Original asset bytes remain untouched for future PDF output.
class _DraftImage extends StatelessWidget {
  const _DraftImage({super.key, required this.asset, required this.fit});
  final DocumentDraftAsset asset;
  final BoxFit fit;
  static final _bytes = Expando<Uint8List>();
  static const _fallback = Center(
    child: Icon(
      Icons.broken_image_outlined,
      color: Color(0xFF667085),
      size: 16,
    ),
  );
  @override
  Widget build(BuildContext context) {
    try {
      final bytes = _bytes[asset] ?? base64Decode(asset.base64);
      _bytes[asset] = bytes;
      return Image(
        image: ResizeImage(
          MemoryImage(bytes),
          width: 1536,
          height: 1536,
          policy: ResizeImagePolicy.fit,
        ),
        fit: fit,
        gaplessPlayback: true,
        errorBuilder: (_, __, ___) => _fallback,
      );
    } on FormatException {
      return _fallback;
    }
  }
}

/// One lightweight drag transaction per track. During motion the authored
/// draft stays untouched; after release the existing Cubit validates the
/// explicit fixed-mm track. A second pointer cancels the existing edit token.
List<Widget> _gridTrackHandles(
  BuildContext groupContext,
  int groupId,
  DocumentGridGeometry grid,
  DocumentPortableCanvasActions actions,
  double width,
  double height,
) {
  final columns = grid.slots.where((s) => s.row == 0).toList();
  final rows = grid.slots.where((s) => s.column == 0).toList();
  final mirrored =
      columns.length > 1 && columns[0].bounds.x > columns[1].bounds.x;
  double cap(double value, double limit, double size) =>
      value.clamp(0.0, math.max(0.0, limit - size)).toDouble();
  return [
    for (final slot in columns)
      Positioned(
        key: ValueKey('document-v4-column-handle-$groupId-${slot.column}'),
        left: cap(
          (mirrored ? slot.bounds.x : slot.bounds.right) * 2 - 4,
          width,
          8,
        ),
        top: cap(slot.bounds.y * 2, height, 14),
        width: 8,
        height: 14,
        child: _PortableTrackHandle(
          groupContext: groupContext,
          groupId: groupId,
          row: false,
          index: slot.column,
          sizeMm: slot.bounds.width,
          sign: mirrored ? -1 : 1,
          actions: actions,
        ),
      ),
    for (final slot in rows)
      Positioned(
        key: ValueKey('document-v4-row-handle-$groupId-${slot.row}'),
        left: cap(slot.bounds.x * 2, width, 14),
        top: cap(slot.bounds.bottom * 2 - 4, height, 8),
        width: 14,
        height: 8,
        child: _PortableTrackHandle(
          groupContext: groupContext,
          groupId: groupId,
          row: true,
          index: slot.row,
          sizeMm: slot.bounds.height,
          sign: 1,
          actions: actions,
        ),
      ),
  ];
}

class _PortableTrackHandle extends StatefulWidget {
  const _PortableTrackHandle({
    required this.groupContext,
    required this.groupId,
    required this.row,
    required this.index,
    required this.sizeMm,
    required this.sign,
    required this.actions,
  });
  final BuildContext groupContext;
  final int groupId, index, sign;
  final bool row;
  final double sizeMm;
  final DocumentPortableCanvasActions actions;
  @override
  State<_PortableTrackHandle> createState() => _PortableTrackHandleState();
}

class _PortableTrackHandleState extends State<_PortableTrackHandle> {
  int? _token, _revision;
  double? _origin, _initial;
  DocumentLayoutDraft? _source;
  double? _axis(Offset global) {
    final box = widget.groupContext.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    final local = box.globalToLocal(global);
    return (widget.row ? local.dy : local.dx) / 2;
  }

  void _start(DragStartDetails details) {
    final value = _axis(details.globalPosition);
    if (value == null) return;
    final canvas = widget.groupContext
        .findAncestorWidgetOfExactType<DocumentPaperCanvas>();
    if (canvas == null) return;
    final actions = widget.actions, token = actions.begin();
    if (token == null) return;
    _token = token;
    _revision = actions.revision();
    _source = canvas.draft;
    _origin = value;
    _initial = widget.sizeMm;
  }

  double? _latest;
  void _update(DragUpdateDetails details) {
    _latest = _axis(details.globalPosition);
  }

  void _finish({bool cancelled = false}) {
    final token = _token,
        revision = _revision,
        source = _source,
        start = _origin,
        initial = _initial,
        latest = _latest;
    _token = null;
    _source = null;
    _revision = null;
    _origin = null;
    _initial = null;
    _latest = null;
    final actions = widget.actions;
    if (token == null || !actions.isEditing(token)) return;
    if (cancelled) {
      actions.cancel(token);
      return;
    }
    actions.end(token);
    if (source != null &&
        revision != null &&
        start != null &&
        initial != null &&
        latest != null) {
      final next = initial + (latest - start) * widget.sign;
      if (next.isFinite && (next - initial).abs() > .001)
        actions.resizeTrack(
          widget.groupId,
          widget.row,
          widget.index,
          next,
          source,
          revision,
        );
    }
  }

  @override
  void dispose() {
    final token = _token, actions = widget.actions;
    if (token != null)
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => actions.cancel(token),
      );
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MouseRegion(
    cursor: widget.row
        ? SystemMouseCursors.resizeRow
        : SystemMouseCursors.resizeColumn,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanStart: _start,
      onPanUpdate: _update,
      onPanEnd: (_) => _finish(),
      onPanCancel: () => _finish(cancelled: true),
      child: ColoredBox(color: Theme.of(context).colorScheme.primary),
    ),
  );
}

/// Transient pointer bookkeeping only; all actual edits go through the Cubit.
/// Use the stable region render box rather than a moving element's local origin.
class _ElementGesture extends StatefulWidget {
  const _ElementGesture({
    required this.element,
    required this.placement,
    required this.peers,
    required this.regionContext,
    required this.width,
    required this.height,
    required this.mode,
    required this.snap,
    required this.onElement,
    required this.onBegin,
    required this.onEnd,
    required this.onCancel,
    required this.onPlace,
    required this.child,
    required this.isEditing,
    required this.selected,
  });
  final DocumentElement element;
  final DocumentPlacement placement;
  final List<DocumentPlacement> peers;
  final BuildContext regionContext;
  final double width, height;
  final DocumentCanvasMode mode;
  final bool snap, selected;
  final ValueChanged<DocumentElement> onElement;
  final int? Function() onBegin;
  final bool Function(int) isEditing;
  final ValueChanged<int> onEnd, onCancel;
  final void Function(
    int,
    DocumentPosition, {
    double? widthPercent,
    double? heightMm,
  })
  onPlace;
  final Widget child;
  @override
  State<_ElementGesture> createState() => _ElementGestureState();
}

class _ElementGestureState extends State<_ElementGesture> {
  final _pointers = <int>{};
  Offset? _start;
  int? _token;
  DocumentPlacement? _original;
  late List<DocumentPlacement> _peers;
  late DocumentCanvasMode _mode;
  Offset? _local(Offset global) {
    final box = widget.regionContext.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    return box.globalToLocal(global) / 2;
  }

  void _finish({bool cancel = false}) {
    final token = _token;
    _token = null;
    _start = null;
    _original = null;
    if (token == null || !widget.isEditing(token)) return;
    if (cancel) {
      widget.onCancel(token);
    } else {
      widget.onEnd(token);
    }
  }

  void _startDrag(DragStartDetails d, {bool resize = false}) {
    _startDragAt(d.globalPosition, resize: resize);
  }

  void _startDragAt(Offset globalPosition, {bool resize = false}) {
    final start = _local(globalPosition);
    if (start == null || _pointers.length > 1) return;
    final token = widget.onBegin();
    if (token == null) return;
    _token = token;
    _start = start;
    _original = widget.placement;
    _peers = widget.peers;
    _mode = resize ? DocumentCanvasMode.resize : widget.mode;
    widget.onElement(widget.element);
  }

  void _updateDrag(DragUpdateDetails d) {
    _updateDragAt(d.globalPosition);
  }

  void _updateDragAt(Offset globalPosition) {
    final start = _start, original = _original, now = _local(globalPosition);
    final token = _token;
    if (start == null ||
        original == null ||
        now == null ||
        token == null ||
        !widget.isEditing(token))
      return;
    final delta = now - start;
    final w = widget.width, h = widget.height;
    if (_mode == DocumentCanvasMode.resize) {
      final innerWidth = math.max(
        .01,
        w - math.min(widget.element.style.marginMm, w / 2) * 2,
      );
      final maxWidth = math.max(
        innerWidth * .1,
        math.min(innerWidth, w - original.x),
      );
      final maxHeight = math.max(2.0, math.min(100.0, h - original.y));
      final (desiredW, desiredH) = documentSnapSize(
        original,
        original.width + delta.dx,
        original.height + delta.dy,
        _peers,
        innerWidth * .1,
        maxWidth,
        maxHeight,
        snap: widget.snap,
      );
      final position = documentSnapPosition(
        DocumentPlacement(
          original.id,
          original.x,
          original.y,
          desiredW,
          desiredH,
        ),
        _peers,
        w,
        h,
        snap: false,
      );
      widget.onPlace(
        original.id,
        position,
        widthPercent: desiredW / innerWidth * 100,
        heightMm: desiredH,
      );
    } else {
      final proposed = DocumentPlacement(
        original.id,
        original.x + delta.dx,
        original.y + delta.dy,
        original.width,
        original.height,
      );
      widget.onPlace(
        original.id,
        documentSnapPosition(proposed, _peers, w, h, snap: widget.snap),
      );
    }
  }

  @override
  void dispose() {
    final token = _token, cancel = widget.onCancel;
    if (token != null)
      WidgetsBinding.instance.addPostFrameCallback((_) => cancel(token));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.mode != DocumentCanvasMode.pan;
    final color = Theme.of(context).colorScheme.primary;
    return Listener(
      onPointerDown: (event) {
        _pointers.add(event.pointer);
        if (_pointers.length > 1) _finish(cancel: true);
      },
      onPointerUp: (event) => _pointers.remove(event.pointer),
      onPointerCancel: (event) {
        _pointers.remove(event.pointer);
        _finish(cancel: true);
      },
      child: MouseRegion(
        cursor: widget.mode == DocumentCanvasMode.resize
            ? SystemMouseCursors.resizeDownRight
            : SystemMouseCursors.move,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanStart: enabled ? (d) => _startDrag(d) : null,
          onPanUpdate: enabled ? _updateDrag : null,
          onPanEnd: enabled ? (_) => _finish() : null,
          onPanCancel: enabled ? () => _finish(cancel: true) : null,
          onLongPressStart: enabled
              ? (d) => _startDragAt(d.globalPosition)
              : null,
          onLongPressMoveUpdate: enabled
              ? (d) => _updateDragAt(d.globalPosition)
              : null,
          onLongPressEnd: enabled ? (_) => _finish() : null,
          child: Stack(
            fit: StackFit.expand,
            children: [
              widget.child,
              // The entire element is a resize target in explicit resize mode.
              // A small corner handle is also active in move mode. At low zoom,
              // the full-element resize mode and inspector are accessible alternatives.
              if (enabled && widget.selected)
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: MouseRegion(
                    cursor: SystemMouseCursors.resizeDownRight,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onPanStart: (d) => _startDrag(d, resize: true),
                      onPanUpdate: _updateDrag,
                      onPanEnd: (_) => _finish(),
                      onPanCancel: () => _finish(cancel: true),
                      child: SizedBox(
                        width: math.min(16.0, widget.placement.width * 2),
                        height: math.min(16.0, widget.placement.height * 2),
                        child: ColoredBox(
                          color: color,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Icon(
                              Icons.open_in_full,
                              size: 12,
                              color: Theme.of(context).colorScheme.onPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
