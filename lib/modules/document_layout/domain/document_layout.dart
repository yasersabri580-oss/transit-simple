import 'dart:math' as math;
import 'dart:convert';
import 'document_data.dart';
import 'document_inline_resolution.dart';
export 'document_data.dart';

part 'document_portable.dart';
part 'document_grid_geometry.dart';
part 'document_paper.dart';
part 'document_continuous_layout.dart';
part 'document_text_run.dart';

/// Draft-only document geometry. No business data, I/O or Flutter dependencies.
enum DocumentOrientation { portrait, landscape }

enum DocumentCanvasMode { move, resize, pan }

enum DocumentRegion {
  header,
  body,
  footer,
  topEdge,
  bottomEdge,
  leftEdge,
  rightEdge,
}

enum DocumentElementKind { text, field, image, table, line, box, spacer, group }

enum DocumentRepeat { firstPage, everyPage, lastPage }

enum DocumentTextMode { literal, binding, pageNumber, signature }

enum DocumentField {
  companyName,
  manifestNumber,
  driverName,
  vehicleNumber,
  cargoOrigin,
  cargoDestination,
}

enum DocumentColumn { item, quantity, unit, description }

enum DocumentAlignment { start, center, end }

enum DocumentImageFit { contain, cover, stretch }

enum DocumentImageSource { companyLogo, localAsset }

enum DocumentFlow { row, column }

/// Fixed preserves v1; minimum treats heightMm as a floor; auto fits content.
enum DocumentHeightMode { fixed, minimum, auto }

enum DocumentCrossAlignment { top, center, bottom }

enum DocumentSide { top, right, bottom, left }

double documentRange(double value, double min, double max, double fallback) =>
    value.isFinite ? value.clamp(min, max).toDouble() : fallback;

/// Physical sides; never mirrored by locale. Values are millimetres.
class DocumentInsets {
  const DocumentInsets({
    this.top = 0,
    this.right = 0,
    this.bottom = 0,
    this.left = 0,
  });
  final double top, right, bottom, left;
  double at(DocumentSide side) => switch (side) {
    DocumentSide.top => top,
    DocumentSide.right => right,
    DocumentSide.bottom => bottom,
    DocumentSide.left => left,
  };
  DocumentInsets withSide(DocumentSide side, double value) {
    final v = documentRange(
      value,
      DocumentWireLimits.borderMin,
      DocumentWireLimits.borderMax,
      at(side),
    );
    return DocumentInsets(
      top: side == DocumentSide.top ? v : top,
      right: side == DocumentSide.right ? v : right,
      bottom: side == DocumentSide.bottom ? v : bottom,
      left: side == DocumentSide.left ? v : left,
    );
  }
}

/// No Flutter Color/Widget, file path, URL, or executable expressions.
class DocumentStyle {
  const DocumentStyle({
    this.ink = 0xFF24323A,
    this.fill = 0x00FFFFFF,
    this.borderColor = 0xFF24323A,
    this.border = const DocumentInsets(),
    this.fontPt = 11,
    this.bold = false,
    this.italic = false,
    this.alignment = DocumentAlignment.start,
    this.paddingMm = 1,
    this.marginMm = 1,
    this.heightMm = 12,
    this.widthPercent = 100,
    this.opacity = 1,
    this.heightMode = DocumentHeightMode.fixed,
    this.widthWeight = 1,
    this.gapMm = 0,
    this.radiusMm = 0,
    this.crossAlignment = DocumentCrossAlignment.center,
  });
  final int ink, fill, borderColor;
  final DocumentInsets border;
  final double fontPt, paddingMm, marginMm, heightMm, widthPercent, opacity;
  final DocumentHeightMode heightMode;
  final DocumentCrossAlignment crossAlignment;
  final double widthWeight, gapMm, radiusMm;
  bool get usesV2 =>
      heightMode != DocumentHeightMode.fixed ||
      widthWeight != 1 ||
      gapMm != 0 ||
      radiusMm != 0 ||
      crossAlignment != DocumentCrossAlignment.center;
  final bool bold, italic;
  final DocumentAlignment alignment;
  DocumentStyle copyWith({
    int? ink,
    int? fill,
    int? borderColor,
    DocumentInsets? border,
    double? fontPt,
    double? paddingMm,
    double? marginMm,
    double? heightMm,
    double? widthPercent,
    double? opacity,
    bool? bold,
    bool? italic,
    DocumentAlignment? alignment,
    DocumentHeightMode? heightMode,
    double? widthWeight,
    double? gapMm,
    double? radiusMm,
    DocumentCrossAlignment? crossAlignment,
  }) => DocumentStyle(
    ink: ink ?? this.ink,
    fill: fill ?? this.fill,
    borderColor: borderColor ?? this.borderColor,
    border: border ?? this.border,
    fontPt: documentRange(
      fontPt ?? this.fontPt,
      DocumentWireLimits.fontMin,
      DocumentWireLimits.fontMax,
      this.fontPt,
    ),
    paddingMm: documentRange(
      paddingMm ?? this.paddingMm,
      DocumentWireLimits.insetMin,
      DocumentWireLimits.insetMax,
      this.paddingMm,
    ),
    marginMm: documentRange(
      marginMm ?? this.marginMm,
      DocumentWireLimits.insetMin,
      DocumentWireLimits.insetMax,
      this.marginMm,
    ),
    heightMm: documentRange(
      heightMm ?? this.heightMm,
      DocumentWireLimits.heightMin,
      DocumentWireLimits.heightMax,
      this.heightMm,
    ),
    widthPercent: documentRange(
      widthPercent ?? this.widthPercent,
      DocumentWireLimits.widthPercentMin,
      DocumentWireLimits.widthPercentMax,
      this.widthPercent,
    ),
    opacity: documentRange(
      opacity ?? this.opacity,
      DocumentWireLimits.opacityMin,
      DocumentWireLimits.opacityMax,
      this.opacity,
    ),
    bold: bold ?? this.bold,
    italic: italic ?? this.italic,
    alignment: alignment ?? this.alignment,
    heightMode: heightMode ?? this.heightMode,
    crossAlignment: crossAlignment ?? this.crossAlignment,
    widthWeight: documentRange(
      widthWeight ?? this.widthWeight,
      DocumentWireLimits.weightMin,
      DocumentWireLimits.weightMax,
      this.widthWeight,
    ),
    gapMm: documentRange(
      gapMm ?? this.gapMm,
      DocumentWireLimits.gapMin,
      DocumentWireLimits.gapMax,
      this.gapMm,
    ),
    radiusMm: documentRange(
      radiusMm ?? this.radiusMm,
      DocumentWireLimits.radiusMin,
      DocumentWireLimits.radiusMax,
      this.radiusMm,
    ),
  );
}

class DocumentElement {
  const DocumentElement({
    required this.id,
    required this.kind,
    required this.region,
    this.parentId,
    this.position,
    this.style = const DocumentStyle(),
    this.text = '',
    this.textRuns = const [],
    this.resolvedInlineText,
    this.sampleTitle = false,
    this.textMode = DocumentTextMode.literal,
    this.field = DocumentField.manifestNumber,
    this.imageSource = DocumentImageSource.companyLogo,
    this.imageFit = DocumentImageFit.contain,
    this.assetId,
    this.flow = DocumentFlow.column,
    this.columns = const [DocumentColumn.item, DocumentColumn.quantity],
    this.columnWeights = const {},
    this.columnTitles = const {},
    this.headerColor = 0xFFE9F1EF,
    this.stripeColor = 0xFFF1F3F4,
    this.striped = true,
    this.grid = true,
    this.repeatTableHeader = true,
    this.data,
    this.portable,
  });
  final int id;
  final DocumentElementKind kind;
  final DocumentRegion region;
  final int? parentId;
  final DocumentPosition? position;
  final DocumentStyle style;
  final String text;
  final List<DocumentTextRun> textRuns;
  /// Transient projection only. Draft freezing deliberately drops this value.
  final DocumentResolvedInlineText? resolvedInlineText;
  final bool sampleTitle;
  final DocumentTextMode textMode;
  final DocumentField field;
  final DocumentImageSource imageSource;
  final DocumentImageFit imageFit;
  final String? assetId;
  final DocumentFlow flow;
  final List<DocumentColumn> columns;
  final Map<DocumentColumn, double> columnWeights;
  final Map<DocumentColumn, String> columnTitles;
  final int headerColor, stripeColor;
  final bool striped, grid, repeatTableHeader;
  final DocumentDataSpec? data;
  final DocumentPortableElement? portable;

  DocumentElement _frozen() => DocumentElement(
    id: id,
    kind: kind,
    region: region,
    parentId: parentId,
    position: position,
    style: style,
    text: text,
    textRuns: List.unmodifiable(textRuns.map((run) => run.frozen())),
    sampleTitle: sampleTitle,
    textMode: textMode,
    field: field,
    imageSource: imageSource,
    imageFit: imageFit,
    assetId: assetId,
    flow: flow,
    columns: List.unmodifiable(columns),
    columnWeights: Map.unmodifiable(columnWeights),
    columnTitles: Map.unmodifiable(columnTitles),
    headerColor: headerColor,
    stripeColor: stripeColor,
    striped: striped,
    grid: grid,
    repeatTableHeader: repeatTableHeader,
    data: data,
    portable: portable,
  );

  DocumentElement copyWith({
    int? id,
    DocumentRegion? region,
    int? parentId,
    bool clearParent = false,
    DocumentPosition? position,
    bool clearPosition = false,
    DocumentStyle? style,
    String? text,
    List<DocumentTextRun>? textRuns,
    DocumentResolvedInlineText? resolvedInlineText,
    bool? sampleTitle,
    DocumentTextMode? textMode,
    DocumentField? field,
    DocumentImageSource? imageSource,
    DocumentImageFit? imageFit,
    String? assetId,
    bool clearAsset = false,
    DocumentFlow? flow,
    List<DocumentColumn>? columns,
    Map<DocumentColumn, double>? columnWeights,
    Map<DocumentColumn, String>? columnTitles,
    int? headerColor,
    int? stripeColor,
    bool? striped,
    bool? grid,
    bool? repeatTableHeader,
    DocumentDataSpec? data,
    bool clearData = false,
    DocumentPortableElement? portable,
    bool clearPortable = false,
  }) {
    final nextColumns = columns == null
        ? this.columns
        : columns.toSet().toList();
    return DocumentElement(
      id: id ?? this.id,
      kind: kind,
      region: region ?? this.region,
      parentId: clearParent ? null : parentId ?? this.parentId,
      position: clearPosition ? null : position ?? this.position,
      style: style ?? this.style,
      sampleTitle: sampleTitle ?? (text == null && this.sampleTitle),
      text: text == null
          ? this.text
          : (text.length > DocumentWireLimits.textUnits
                ? text.substring(0, DocumentWireLimits.textUnits)
                : text),
      textRuns: List.unmodifiable((textRuns ?? this.textRuns).map((run) => run.frozen())),
      resolvedInlineText: resolvedInlineText,
      textMode: textMode ?? this.textMode,
      field: field ?? this.field,
      imageSource: imageSource ?? this.imageSource,
      imageFit: imageFit ?? this.imageFit,
      assetId: clearAsset ? null : assetId ?? this.assetId,
      flow: flow ?? this.flow,
      columns: List.unmodifiable(
        nextColumns.isEmpty ? this.columns : nextColumns,
      ),
      columnWeights: Map.unmodifiable({
        for (final entry in (columnWeights ?? this.columnWeights).entries)
          entry.key: documentRange(
            entry.value,
            DocumentWireLimits.legacyWeightMin,
            DocumentWireLimits.legacyWeightMax,
            1,
          ),
      }),
      columnTitles: Map.unmodifiable({
        for (final entry in (columnTitles ?? this.columnTitles).entries)
          entry.key: entry.value.length > DocumentWireLimits.titleUnits
              ? entry.value.substring(0, DocumentWireLimits.titleUnits)
              : entry.value,
      }),
      headerColor: headerColor ?? this.headerColor,
      stripeColor: stripeColor ?? this.stripeColor,
      striped: striped ?? this.striped,
      grid: grid ?? this.grid,
      repeatTableHeader: repeatTableHeader ?? this.repeatTableHeader,
      data: clearData ? null : data ?? this.data,
      portable: clearPortable ? null : portable ?? this.portable,
    );
  }
}

class DocumentRegionStyle {
  const DocumentRegionStyle({
    this.extentMm = 10,
    this.style = const DocumentStyle(marginMm: 0),
  });
  final double extentMm;
  final DocumentStyle style;
  DocumentRegionStyle copyWith({double? extentMm, DocumentStyle? style}) =>
      DocumentRegionStyle(
        extentMm: documentRange(
          extentMm ?? this.extentMm,
          DocumentWireLimits.regionMin,
          DocumentWireLimits.regionMax,
          this.extentMm,
        ),
        style: style ?? this.style,
      );
}

/// Draft-local asset bytes are separate from element references. Never send them in AI prompts.
class DocumentDraftAsset {
  const DocumentDraftAsset({
    required this.id,
    required this.name,
    required this.base64,
    required this.byteLength,
    this.widthPx,
    this.heightPx,
  });
  final String id, name, base64;
  final int byteLength;
  // Optional verified picker metadata, never serialized in portable layout JSON.
  final int? widthPx, heightPx;

  /// Validate the encoded transport before retaining an asset. Image format
  /// and pixel dimensions are validated by the platform picker/decoder.
  bool get hasValidPayload {
    final w = widthPx, h = heightPx;
    if ((w == null) != (h == null) ||
        (w != null &&
            h != null &&
            (w <= 0 || h <= 0 || w > 4096 || h > 4096 || w * h > 8000000))) {
      return false;
    }
    if (byteLength <= 0 ||
        byteLength > DocumentWireLimits.assetBytes ||
        !RegExp(
          '^[A-Za-z0-9_-]{1,${DocumentWireLimits.assetIdUnits}}\$',
        ).hasMatch(id) ||
        base64.length != ((byteLength + 2) ~/ 3) * 4) {
      return false;
    }
    try {
      return base64Decode(base64).length == byteLength;
    } on FormatException {
      return false;
    }
  }
}

/// The layout geometry is independent of the editor viewport.
class DocumentLayoutDraft {
  DocumentLayoutDraft({
    DocumentPaper? paper,
    DocumentPaperSpec? paperSpec,
    this.orientation = DocumentOrientation.portrait,
    this.headerRepeat = DocumentRepeat.everyPage,
    this.footerRepeat = DocumentRepeat.everyPage,
    List<DocumentElement> elements = const [],
    Map<DocumentRegion, DocumentRegionStyle> regions = const {},
    Map<String, DocumentDraftAsset> assets = const {},
    this.portable,
  }) : paperSpec = _resolvePaper(paper, paperSpec),
       usesUniversalPaper =
           paperSpec != null || !(paper ?? DocumentPaper.a4).isLegacy,
       elements = _freezeElements(elements, portable: portable != null),
       regions = Map.unmodifiable(regions),
       assets = Map.unmodifiable(assets) {
    _validatePaper();
  }

  DocumentLayoutDraft._({
    required this.paperSpec,
    required this.usesUniversalPaper,
    required this.orientation,
    required this.headerRepeat,
    required this.footerRepeat,
    required this.elements,
    required this.portable,
    required Map<DocumentRegion, DocumentRegionStyle> regions,
    required Map<String, DocumentDraftAsset> assets,
  }) : regions = Map.unmodifiable(regions),
       assets = Map.unmodifiable(assets) {
    _validatePaper();
  }

  static DocumentPaperSpec _resolvePaper(
    DocumentPaper? paper,
    DocumentPaperSpec? spec,
  ) {
    if (spec != null && paper != null && spec.preset != paper) {
      throw ArgumentError('Conflicting paper preset and specification');
    }
    return spec ?? DocumentPaperSpec(preset: paper ?? DocumentPaper.a4);
  }

  void _validatePaper() {
    if (usesUniversalPaper && portable == null) {
      throw ArgumentError(
        'Universal paper requires explicit portable settings',
      );
    }
    paperSpec.validateOrientation(orientation);
  }

  static List<DocumentElement> _freezeElements(
    List<DocumentElement> elements, {
    List<DocumentElement> previous = const [],
    bool portable = false,
  }) {
    if (elements.length >
        (portable
            ? DocumentPortableLimits.maxNodes
            : DocumentLayoutTree.maxNodes)) {
      throw ArgumentError('Too many document elements');
    }
    final retained = Set<DocumentElement>.identity()..addAll(previous);
    return List.unmodifiable([
      for (final e in elements) retained.contains(e) ? e : e._frozen(),
    ]);
  }

  final DocumentPaperSpec paperSpec;
  final bool usesUniversalPaper;
  DocumentPaper get paper => paperSpec.preset;
  final DocumentOrientation orientation;
  final DocumentRepeat headerRepeat;
  final DocumentRepeat footerRepeat;
  final List<DocumentElement> elements;

  /// Non-null selects v4 explicitly; older drafts retain their existing semantics.
  final DocumentPortableSettings? portable;
  final Map<DocumentRegion, DocumentRegionStyle> regions;
  final Map<String, DocumentDraftAsset> assets;
  DocumentRegionStyle regionStyle(DocumentRegion region) =>
      regions[region] ??
      DocumentRegionStyle(
        extentMm:
            usesUniversalPaper &&
                (!paperSpec.hasFixedHeight ||
                    paperSpec.contentWidthMm(orientation) < 40 ||
                    paperSpec.contentRect(orientation).height < 100)
            ? 3
            : switch (region) {
                DocumentRegion.header => 35,
                DocumentRegion.footer => 25,
                DocumentRegion.body => 10,
                _ => 10,
              },
      );

  double get positionMaxMm => usesUniversalPaper
      ? DocumentPaperLimits.maxDimensionMm
      : DocumentWireLimits.positionMax;
  double get widthMm => paperSpec.orientedWidthMm(orientation);
  double? get fixedHeightMm => paperSpec.orientedHeightMm(orientation);
  double get heightMm =>
      fixedHeightMm ??
      (throw StateError('Continuous height is not resolved (T05.9.2)'));

  DocumentLayoutDraft copyWith({
    DocumentPaper? paper,
    DocumentPaperSpec? paperSpec,
    DocumentOrientation? orientation,
    DocumentRepeat? headerRepeat,
    DocumentRepeat? footerRepeat,
    List<DocumentElement>? elements,
    Map<DocumentRegion, DocumentRegionStyle>? regions,
    Map<String, DocumentDraftAsset>? assets,
    DocumentPortableSettings? portable,
  }) => DocumentLayoutDraft._(
    paperSpec: paperSpec != null
        ? _resolvePaper(paper, paperSpec)
        : (paper == null || paper == this.paper
              ? this.paperSpec
              : this.paperSpec.withPreset(paper)),
    usesUniversalPaper:
        usesUniversalPaper ||
        paperSpec != null ||
        (paper != null && !paper.isLegacy),
    orientation: orientation ?? this.orientation,
    headerRepeat: headerRepeat ?? this.headerRepeat,
    footerRepeat: footerRepeat ?? this.footerRepeat,
    portable: portable ?? this.portable,
    elements: elements == null
        ? this.elements
        : _freezeElements(
            elements,
            previous: this.elements,
            portable: (portable ?? this.portable) != null,
          ),
    regions: regions ?? this.regions,
    assets: assets ?? this.assets,
  );
}

/// A null position means semantic flow. Explicit coordinates are physical
/// millimetres from the region's inner top-left, irrespective of text direction.
class DocumentPosition {
  const DocumentPosition(this.xMm, this.yMm);
  final double xMm, yMm;
}

class DocumentPlacement {
  const DocumentPlacement(this.id, this.x, this.y, this.width, this.height);
  final int id;
  final double x, y, width, height;
}

bool documentIsFlowRegion(DocumentRegion region) =>
    region == DocumentRegion.header ||
    region == DocumentRegion.body ||
    region == DocumentRegion.footer;

/// Legacy v1-v3 proportional allocation. V4 never scales authored regions;
/// documentRegionContentRect is the strict allocation authority.
double documentVerticalScale(DocumentLayoutDraft draft) {
  if (draft.portable != null) {
    if (!draft.paperSpec.hasFixedHeight) {
      documentValidateContinuousPaper(draft);
      return 1.0;
    }
    documentRegionContentRect(draft, DocumentRegion.body);
    return 1.0;
  }
  const vertical = [
    DocumentRegion.topEdge,
    DocumentRegion.header,
    DocumentRegion.footer,
    DocumentRegion.bottomEdge,
  ];
  final total = vertical.fold<double>(
    0,
    (sum, r) => sum + draft.regionStyle(r).extentMm,
  );
  return total <= 0 ? 1.0 : math.min(1.0, (draft.heightMm - 20) / total);
}

/// Match the paper's allocation, including proportional vertical shrink.
/// Physical coordinates stay unchanged when paper/orientation changes; the
/// preview projects them into the new printable bounds without destroying them.
(double, double) documentRegionContentSize(
  DocumentLayoutDraft draft,
  DocumentRegion region,
) {
  final rect = documentRegionContentRect(draft, region);
  return (rect.width, rect.height);
}

/// Physical inner region rectangle relative to the paper's top-left.
/// V4 uses this same authority for both sizing and page-space placement.
DocumentPhysicalRect documentRegionContentRect(
  DocumentLayoutDraft draft,
  DocumentRegion region,
) {
  final vertical = [
    DocumentRegion.topEdge,
    DocumentRegion.header,
    DocumentRegion.footer,
    DocumentRegion.bottomEdge,
  ];
  final strict = draft.portable != null;
  if (strict) {
    for (final r in DocumentRegion.values) {
      final value = draft.regionStyle(r);
      if (!value.extentMm.isFinite ||
          value.extentMm < DocumentWireLimits.regionMin ||
          value.extentMm > DocumentWireLimits.regionMax ||
          !DocumentLayoutTree.validStyle(value.style)) {
        throw ArgumentError('Invalid portable region style');
      }
    }
  }
  final factor = strict ? 1.0 : documentVerticalScale(draft);
  double extent(DocumentRegion r) =>
      draft.regionStyle(r).extentMm * (vertical.contains(r) ? factor : 1);
  final page = draft.paperSpec.contentRect(draft.orientation);
  final middleWidth =
      page.width -
      extent(DocumentRegion.leftEdge) -
      extent(DocumentRegion.rightEdge);
  final middleHeight =
      page.height -
      extent(DocumentRegion.topEdge) -
      extent(DocumentRegion.bottomEdge);
  final width = switch (region) {
    DocumentRegion.topEdge || DocumentRegion.bottomEdge => page.width,
    DocumentRegion.leftEdge || DocumentRegion.rightEdge => extent(region),
    _ => middleWidth,
  };
  final height = switch (region) {
    DocumentRegion.leftEdge || DocumentRegion.rightEdge => middleHeight,
    DocumentRegion.body =>
      middleHeight -
          extent(DocumentRegion.header) -
          extent(DocumentRegion.footer),
    _ => extent(region),
  };
  final left = extent(DocumentRegion.leftEdge),
      top = extent(DocumentRegion.topEdge);
  final x = switch (region) {
    DocumentRegion.topEdge ||
    DocumentRegion.bottomEdge ||
    DocumentRegion.leftEdge => 0.0,
    DocumentRegion.rightEdge => page.width - extent(DocumentRegion.rightEdge),
    _ => left,
  };
  final y = switch (region) {
    DocumentRegion.topEdge => 0.0,
    DocumentRegion.bottomEdge =>
      page.height - extent(DocumentRegion.bottomEdge),
    DocumentRegion.body => top + extent(DocumentRegion.header),
    DocumentRegion.footer =>
      page.height -
          extent(DocumentRegion.bottomEdge) -
          extent(DocumentRegion.footer),
    _ => top,
  };
  final padding = draft.regionStyle(region).style.paddingMm;
  final border = draft.regionStyle(region).style.border;
  final innerWidth = width - padding * 2 - border.left - border.right;
  final innerHeight = height - padding * 2 - border.top - border.bottom;
  final innerX = page.x + x + padding + border.left,
      innerY = page.y + y + padding + border.top;
  if (strict) {
    if (middleWidth <= 0 ||
        middleHeight -
                extent(DocumentRegion.header) -
                extent(DocumentRegion.footer) <=
            0 ||
        innerWidth <= 0 ||
        innerHeight <= 0) {
      throw ArgumentError('Insufficient portable region extent or insets');
    }
    return DocumentPhysicalRect(innerX, innerY, innerWidth, innerHeight);
  }
  return DocumentPhysicalRect(
    innerX,
    innerY,
    math.max(0.0, innerWidth),
    math.max(0.0, innerHeight),
  );
}

/// Ordered adjacency index for the existing stable-ID model. A container is a
/// group; box remains the v1 leaf frame. Four container levels, 100 nodes.
class DocumentLayoutTree {
  factory DocumentLayoutTree(
    List<DocumentElement> elements, {
    bool portable = false,
    bool universalPaper = false,
  }) {
    if (!valid(elements, portable: portable, universalPaper: universalPaper)) {
      throw ArgumentError('Invalid document layout tree');
    }
    return DocumentLayoutTree._(elements);
  }
  DocumentLayoutTree._(List<DocumentElement> elements)
    : byId = Map.unmodifiable({for (final e in elements) e.id: e}),
      _children = _index(elements);
  static const maxNodes = 100;
  static const maxContainerDepth = 4;
  final Map<int, DocumentElement> byId;
  final Map<int?, List<DocumentElement>> _children;

  static Map<int?, List<DocumentElement>> _index(
    List<DocumentElement> elements,
  ) {
    final result = <int?, List<DocumentElement>>{};
    for (final e in elements) {
      (result[e.parentId] ??= []).add(e);
    }
    return Map.unmodifiable(
      result.map(
        (key, value) =>
            MapEntry(key, List<DocumentElement>.unmodifiable(value)),
      ),
    );
  }

  static bool supports(DocumentRegion region, DocumentElementKind kind) =>
      region == DocumentRegion.body ||
      (documentIsFlowRegion(region) && kind != DocumentElementKind.table) ||
      (!documentIsFlowRegion(region) &&
          const [
            DocumentElementKind.image,
            DocumentElementKind.line,
            DocumentElementKind.box,
          ].contains(kind));

  static bool validStyle(DocumentStyle s) {
    bool range(double x, double low, double high) =>
        x.isFinite && x >= low && x <= high;
    return [
          s.ink,
          s.fill,
          s.borderColor,
        ].every((c) => c >= 0 && c <= DocumentWireLimits.colorMax) &&
        range(
          s.heightMm,
          DocumentWireLimits.heightMin,
          DocumentWireLimits.heightMax,
        ) &&
        range(
          s.widthPercent,
          DocumentWireLimits.widthPercentMin,
          DocumentWireLimits.widthPercentMax,
        ) &&
        range(
          s.widthWeight,
          DocumentWireLimits.weightMin,
          DocumentWireLimits.weightMax,
        ) &&
        range(s.gapMm, DocumentWireLimits.gapMin, DocumentWireLimits.gapMax) &&
        range(
          s.radiusMm,
          DocumentWireLimits.radiusMin,
          DocumentWireLimits.radiusMax,
        ) &&
        range(
          s.paddingMm,
          DocumentWireLimits.insetMin,
          DocumentWireLimits.insetMax,
        ) &&
        range(
          s.marginMm,
          DocumentWireLimits.insetMin,
          DocumentWireLimits.insetMax,
        ) &&
        range(
          s.fontPt,
          DocumentWireLimits.fontMin,
          DocumentWireLimits.fontMax,
        ) &&
        range(
          s.opacity,
          DocumentWireLimits.opacityMin,
          DocumentWireLimits.opacityMax,
        ) &&
        DocumentSide.values.every(
          (side) => range(
            s.border.at(side),
            DocumentWireLimits.borderMin,
            DocumentWireLimits.borderMax,
          ),
        );
  }

  static bool valid(
    List<DocumentElement> elements, {
    bool portable = false,
    bool universalPaper = false,
    void Function(int id, String property, String rule)? onInvalid,
    void Function(int id, String property, String rule, String code)?
    onPortableInvalid,
  }) {
    bool invalid(
      DocumentElement e,
      String property,
      String rule, [
      String? code,
    ]) {
      onInvalid?.call(e.id, property, rule);
      if (code != null) onPortableInvalid?.call(e.id, property, rule, code);
      return false;
    }

    if (elements.length >
        (portable ? DocumentPortableLimits.maxNodes : maxNodes)) {
      return false;
    }
    final byId = {for (final e in elements) e.id: e};
    if (byId.length != elements.length) return false;
    var advancedColumns = 0;
    var totalTextRuns = 0;
    final allowUnmapped = portable && universalPaper;
    final depthLimit = portable
        ? DocumentPortableLimits.maxContainerDepth
        : maxContainerDepth;
    final positionMax = universalPaper && portable
        ? DocumentPaperLimits.maxDimensionMm
        : DocumentWireLimits.positionMax;
    for (final e in elements) {
      if (e.id < DocumentWireLimits.idMin || e.id > DocumentWireLimits.idMax) {
        return invalid(
          e,
          '.id',
          'positive ID 1..1000000000',
          'structure.idRange',
        );
      }
      if (!supports(e.region, e.kind)) {
        return invalid(
          e,
          '.region',
          'kind supported in region',
          'structure.regionKind',
        );
      }
      if (!validStyle(e.style)) {
        return invalid(e, '.style', 'valid style ranges', 'schema.styleRange');
      }
      if (e.text.length > DocumentWireLimits.textUnits) {
        return invalid(e, '.text', 'max 2000 UTF-16 units', 'schema.textLimit');
      }
      if (e.columns.isEmpty ||
          e.columns.length > DocumentColumn.values.length ||
          e.columns.toSet().length != e.columns.length) {
        return invalid(
          e,
          '.columns',
          'unique nonempty legacy columns',
          'schema.tableColumns',
        );
      }
      if (e.columnWeights.values.any(
        (v) =>
            !v.isFinite ||
            v < DocumentWireLimits.legacyWeightMin ||
            v > DocumentWireLimits.legacyWeightMax,
      )) {
        return invalid(e, '.columnWeights', '1..10', 'schema.tableWeights');
      }
      if (e.columnTitles.values.any(
        (v) => v.length > DocumentWireLimits.titleUnits,
      )) {
        return invalid(
          e,
          '.columnTitles',
          'max 80 UTF-16 units',
          'schema.tableTitles',
        );
      }
      if (e.headerColor < 0 || e.headerColor > DocumentWireLimits.colorMax) {
        return invalid(e, '.headerColor', 'unsigned ARGB', 'schema.colorRange');
      }
      if (e.stripeColor < 0 || e.stripeColor > DocumentWireLimits.colorMax) {
        return invalid(e, '.stripeColor', 'unsigned ARGB', 'schema.colorRange');
      }
      if (!portable && e.portable != null) {
        return invalid(
          e,
          '.portable',
          'v4 settings required',
          'schema.portableVersion',
        );
      }
      final p = e.position;
      final nestedFree =
          portable &&
          byId[e.parentId]?.portable?.layout == DocumentGroupLayout.free;
      if (p != null &&
          ((e.parentId != null && !nestedFree) ||
              !documentIsFlowRegion(e.region) ||
              !p.xMm.isFinite ||
              !p.yMm.isFinite ||
              p.xMm < DocumentWireLimits.positionMin ||
              p.yMm < DocumentWireLimits.positionMin ||
              p.xMm > positionMax ||
              p.yMm > positionMax)) {
        return invalid(
          e,
          '.position',
          portable
              ? 'root or free-group child; 0..$positionMax mm'
              : 'root flow element; 0..297 mm',
          'structure.invalidPosition',
        );
      }
      if (e.assetId != null &&
          (e.kind != DocumentElementKind.image ||
              !RegExp(
                '^[A-Za-z0-9_-]{1,${DocumentWireLimits.assetIdUnits}}\$',
              ).hasMatch(e.assetId!))) {
        return invalid(
          e,
          '.assetId',
          'image only; ASCII identifier 1..100',
          'structure.invalidAssetReference',
        );
      }
      // Keep edge slot behavior unchanged; advanced sizing applies to flow regions.
      if (!documentIsFlowRegion(e.region) && e.style.usesV2) {
        return invalid(
          e,
          '.style',
          'advanced geometry only in flow regions',
          'structure.edgeStyle',
        );
      }
      if (e.data != null && !documentIsFlowRegion(e.region)) {
        return invalid(
          e,
          '.data',
          'typed data only in flow regions',
          'dataContract.region',
        );
      }
      var cursor = e;
      String? rowDataset;
      final seen = <int>{e.id};
      var containers = e.kind == DocumentElementKind.group ? 1 : 0;
      while (cursor.parentId != null) {
        final parent = byId[cursor.parentId];
        if (parent == null ||
            parent.kind != DocumentElementKind.group ||
            parent.region != e.region) {
          return invalid(
            e,
            '.parentId',
            'existing same-region group; no cycles',
            'structure.invalidParent',
          );
        }
        if (!seen.add(parent.id)) {
          return invalid(
            e,
            '.parentId',
            'existing same-region group; no cycles',
            'structure.circularReference',
          );
        }
        if (++containers > depthLimit) {
          return invalid(
            e,
            '.parentId',
            'max $depthLimit nested containers',
            'structure.depthLimit',
          );
        }
        if (parent.data?.repeat == true) {
          if (rowDataset != null) {
            return invalid(
              e,
              '.parentId',
              'nested repeats forbidden',
              'dataContract.nestedRepeat',
            );
          }
          rowDataset = parent.data!.dataset;
        }
        cursor = parent;
      }
      if (e.textRuns.isNotEmpty) {
        totalTextRuns += e.textRuns.length;
        if (!allowUnmapped || e.kind != DocumentElementKind.text ||
            !documentIsFlowRegion(e.region) ||
            e.textMode != DocumentTextMode.literal || e.text.isNotEmpty ||
            e.sampleTitle || e.data?.binding != null ||
            (e.portable?.translations.isNotEmpty ?? false)) {
          return invalid(e, '.textRuns', 'V5 flow text; no competing content',
              'richText.contentConflict');
        }
        if (e.textRuns.length > DocumentTextRun.maxPerElement ||
            totalTextRuns > DocumentTextRun.maxPerDocument) {
          return invalid(e, '.textRuns', 'inline run budget', 'richText.runLimit');
        }
        var units = 0;
        for (var i = 0; i < e.textRuns.length; i++) {
          final run = e.textRuns[i];
          units += run.authoredUnits;
          if (!run.valid || units > DocumentWireLimits.textUnits) {
            return invalid(e, '.textRuns[$i]', 'valid bounded inline content',
                'richText.invalidRun');
          }
          if (!run.validInScope(rowDataset)) {
            return invalid(e, '.textRuns[$i]', 'registered wire field, scope, format and rule',
                'richText.bindingScope');
          }
        }
      }
      final data = e.data;
      for(final column in data?.columns ?? const <DocumentDataColumn>[]) {
        totalTextRuns+=column.textRuns.length;
        if(totalTextRuns>DocumentTextRun.maxPerDocument) return invalid(e,'.data.columns','inline run budget','richText.runLimit');
      }
      if (rowDataset != null && e.kind == DocumentElementKind.table) {
        return invalid(
          e,
          '.parentId',
          'table inside repeat forbidden',
          'dataContract.tableInRepeat',
        );
      }
      if (data != null) {
        advancedColumns += data.columns.length;
        if (advancedColumns > DocumentDataRegistry.maxDocumentColumns) {
          return invalid(
            e,
            '.data.columns',
            'max 128 typed columns per document',
            'dataContract.columnBudget',
          );
        }
      }
      // Schema-owned paths only: never copy imported binding/column values
      // into diagnostics or the AI repair clipboard.
      if (data != null) {
        final dataset = data.dataset;
        if (dataset != null &&
            !DocumentDataRegistry.wireDatasets.containsKey(dataset) &&
            !(allowUnmapped && documentBindingIdentifier(dataset))) {
          return invalid(
            e,
            '.data.dataset',
            'approved dataset: cargo, transactions, summaries',
            'dataContract.dataset',
          );
        }
        final binding = data.binding;
        if (binding != null) {
          final fields = data.rowBinding
              ? documentWireRowFields(rowDataset)
              : DocumentDataRegistry.wireScalars;
          if ((fields == null || !fields.containsKey(binding)) &&
              !(allowUnmapped &&
                  documentBindingIdentifier(binding) &&
                  (!data.rowBinding || rowDataset != null))) {
            return invalid(
              e,
              '.data.binding',
              'approved field in the current scalar or repeat scope',
              'dataContract.binding',
            );
          }
        }
        if (e.kind == DocumentElementKind.table && dataset != null) {
          final fields =
              documentWireRowFields(dataset);
          final columnIds = <String>{};
          for (var i = 0; i < data.columns.length; i++) {
            final column = data.columns[i];
            if (!columnIds.add(column.id)) {
              return invalid(
                e,
                '.data.columns[$i].id',
                'unique column ID',
                'dataContract.duplicateColumn',
              );
            }
            if (!fields.containsKey(column.field) &&
                !(allowUnmapped &&
                    (documentBindingIdentifier(column.field) ||
                        column.field.isEmpty))) {
              return invalid(
                e,
                '.data.columns[$i].field',
                'approved field in the selected dataset',
                'dataContract.columnField',
              );
            }
            if (fields[column.field] != null &&
                !documentFormatAllowed(column.format, fields[column.field]!)) {
              return invalid(
                e,
                '.data.columns[$i].format',
                'format compatible with field type',
                'dataContract.columnFormat',
              );
            }
          }
        }
      }
      if (data != null &&
          (!data.valid(
                kind: e.kind.name,
                region: e.region.name,
                rowDataset: rowDataset,
                allowUnmapped: allowUnmapped,
              ) ||
              (data.repeat && e.flow != DocumentFlow.column))) {
        return invalid(
          e,
          '.data',
          'typed registry, scope, rules and column-flow repeat contract',
          'dataContract.invalidSpec',
        );
      }
    }
    return !portable ||
        _validPortableTree(elements, byId, (e, path, rule, code) {
          onInvalid?.call(e.id, path, rule);
          onPortableInvalid?.call(e.id, path, rule, code);
          return false;
        });
  }

  List<DocumentElement> childrenOf(int? id) => _children[id] ?? const [];
  List<DocumentElement> descendants(int id) => [
    for (final child in childrenOf(id)) ...[child, ...descendants(child.id)],
  ];
  int depth(int id) {
    var n = 0;
    var e = byId[id];
    while (e?.parentId != null) {
      n++;
      e = byId[e!.parentId];
    }
    return n;
  }
}

/// Renderer-provided intrinsic CONTENT height in mm at the resolved inner
/// width. Return null when the content is not measurable; never invent text
/// metrics. The engine adds padding/borders. Fixed-height v1 needs no callback.
typedef DocumentContentMeasure =
    double? Function(DocumentElement element, double contentWidthMm);

/// V4 content measurement in physical millimetres. Null height means an
/// unconstrained intrinsic axis, never a guessed maximum. Width/height are
/// the original glyph axes; rotated extents are the page axes.
class DocumentContentMetrics {
  const DocumentContentMetrics({
    required this.requiredWidthMm,
    required this.requiredHeightMm,
    required this.rotatedWidthMm,
    required this.rotatedHeightMm,
    required this.renderedWidthMm,
    required this.renderedHeightMm,
    required this.availableWidthMm,
    this.availableHeightMm,
    this.paragraphWidthMm,
    this.horizontalOverflow = false,
    this.verticalOverflow = false,
    this.truncated = false,
    this.valid = true,
  });
  final double requiredWidthMm, requiredHeightMm;
  final double rotatedWidthMm, rotatedHeightMm;
  final double renderedWidthMm, renderedHeightMm;
  final double availableWidthMm;
  final double? availableHeightMm, paragraphWidthMm;
  final bool horizontalOverflow, verticalOverflow, truncated, valid;
  bool get isValid =>
      valid &&
      [
        requiredWidthMm,
        requiredHeightMm,
        rotatedWidthMm,
        rotatedHeightMm,
        renderedWidthMm,
        renderedHeightMm,
        availableWidthMm,
        if (availableHeightMm != null) availableHeightMm!,
        if (paragraphWidthMm != null) paragraphWidthMm!,
      ].every((v) => v.isFinite && v >= 0);
}

typedef DocumentContentMeasure2D =
    DocumentContentMetrics? Function(
      DocumentElement element,
      double contentWidthMm,
      double? contentHeightMm,
      DocumentDirection inheritedDirection,
    );

String documentLocaleTag(DocumentLocale locale) => switch (locale) {
  DocumentLocale.faAf => 'fa-AF',
  DocumentLocale.psAf => 'ps-AF',
  DocumentLocale.en => 'en',
};

/// Shared direction lookup for projected (including repeat) and source nodes.
DocumentDirection documentInheritedDirection(
  DocumentLayoutDraft draft,
  DocumentElement element,
  Map<int, DocumentElement> elements,
) {
  var parent = elements[element.parentId];
  // The graph is validated and bounded before measurement/rendering.
  for (
    var depth = 0;
    parent != null && depth < DocumentPortableLimits.maxContainerDepth;
    depth++
  ) {
    final direction = parent.portable?.direction;
    if (direction != null) return direction;
    parent = elements[parent.parentId];
  }
  return draft.portable!.direction;
}

/// Root coordinates are region-local; child coordinates are relative to the
/// parent's inner content box. All are physical mm, including in RTL.
class DocumentGeometry {
  DocumentGeometry(
    List<DocumentPlacement> roots,
    Map<int, List<DocumentPlacement>> children,
    Set<int> overflow,
    Set<int> unmeasured, {
    Map<int, DocumentElement> elements = const {},
    Map<int, int> sources = const {},
    Map<int, Set<DocumentDataIssue>> dataIssues = const {},
    Map<int, DocumentGridGeometry> grids = const {},
    Map<int, DocumentPhysicalRect> physicalPlacements = const {},
    Map<int, DocumentInsets> effectiveBorders = const {},
    Map<int, Set<DocumentGeometryIssue>> geometryIssues = const {},
    Set<int> overlaps = const {},
    this.regionContentRect,
    Map<int, DocumentContentMetrics> contentMeasurements = const {},
  }) : contentMeasurements = Map.unmodifiable(contentMeasurements),
       grids = Map.unmodifiable(grids),
       physicalPlacements = Map.unmodifiable(physicalPlacements),
       effectiveBorders = Map.unmodifiable(effectiveBorders),
       geometryIssues = Map.unmodifiable(
         geometryIssues.map(
           (k, v) => MapEntry(k, Set<DocumentGeometryIssue>.unmodifiable(v)),
         ),
       ),
       overlapIds = Set.unmodifiable(overlaps),
       elements = Map.unmodifiable(elements),
       sources = Map.unmodifiable(sources),
       dataIssues = Map.unmodifiable(
         dataIssues.map(
           (k, v) => MapEntry(k, Set<DocumentDataIssue>.unmodifiable(v)),
         ),
       ),
       roots = List.unmodifiable(roots),
       _children = Map.unmodifiable(
         children.map(
           (id, list) =>
               MapEntry(id, List<DocumentPlacement>.unmodifiable(list)),
         ),
       ),
       overflowIds = Set.unmodifiable(overflow),
       unmeasuredIds = Set.unmodifiable(unmeasured);
  final List<DocumentPlacement> roots;
  final Map<int, List<DocumentPlacement>> _children;
  final Set<int> overflowIds, unmeasuredIds, overlapIds;

  /// V4-only, projected IDs; all geometry is in unrounded physical mm.
  final Map<int, DocumentGridGeometry> grids;
  final Map<int, DocumentContentMetrics> contentMeasurements;

  /// Coordinates relative to the physical region's inner top-left.
  final Map<int, DocumentPhysicalRect> physicalPlacements;
  final DocumentPhysicalRect? regionContentRect;

  /// Page-space element rectangle, without needing a second layout pass.
  DocumentPhysicalRect? pagePlacement(int id) {
    final local = physicalPlacements[id], region = regionContentRect;
    if (local == null || region == null) return null;
    return DocumentPhysicalRect(
      region.x + local.x,
      region.y + local.y,
      local.width,
      local.height,
    );
  }

  final Map<int, DocumentInsets> effectiveBorders;
  final Map<int, Set<DocumentGeometryIssue>> geometryIssues;
  final Map<int, DocumentElement> elements;
  final Map<int, int> sources;
  final Map<int, Set<DocumentDataIssue>> dataIssues;
  int sourceId(int id) => sources[id] ?? id;
  bool get hasDataIssues => dataIssues.values.any((v) => v.isNotEmpty);
  bool get hasDataWarnings =>
      dataIssues.values.any((v) => v.any((i) => i != DocumentDataIssue.empty));
  List<DocumentPlacement> childrenOf(int id) => _children[id] ?? const [];
  bool get hasOverflow =>
      overflowIds.isNotEmpty ||
      unmeasuredIds.isNotEmpty ||
      overlapIds.isNotEmpty;
}

class _MeasuredDocumentNode {
  const _MeasuredDocumentNode(
    this.element,
    this.width,
    this.height,
    this.children,
    this.horizontalSlots, {
    this.grid,
  });
  final DocumentGridGeometry? grid;
  final DocumentElement element;
  final double width, height;
  final List<_MeasuredDocumentNode> children;
  final List<double> horizontalSlots;
}

/// One layout resolver for the canvas, diagnostics and future print adapter.
/// Overflow policy: preserve semantic sizes/positions, report overflow and
/// clip only at the rendering boundary; no silent shrinking or pagination.
DocumentGeometry documentResolveGeometry(
  DocumentLayoutDraft draft,
  DocumentRegion region,
  double width,
  double height, {
  required bool rtl,
  DocumentContentMeasure? measure,
  DocumentContentMeasure2D? measure2D,
  DocumentDataProvider provider = const DocumentSampleProvider(),
  bool allowPortable = false,
}) => _documentResolveGeometry(
  draft,
  region,
  width,
  height,
  rtl: rtl,
  measure: measure,
  measure2D: measure2D,
  provider: provider,
  allowPortable: allowPortable,
);

// A continuous intrinsic pass uses height only as a resource ceiling, never
// as the available height of a flow root. It cannot be requested by viewport callers.
DocumentGeometry _documentResolveGeometry(
  DocumentLayoutDraft draft,
  DocumentRegion region,
  double width,
  double height, {
  required bool rtl,
  DocumentContentMeasure? measure,
  DocumentContentMeasure2D? measure2D,
  DocumentDataProvider provider = const DocumentSampleProvider(),
  bool allowPortable = false,
  bool intrinsic = false,
  DocumentPhysicalRect? resolvedRect,
}) {
  final portable = draft.portable != null;
  if (portable && !allowPortable) {
    throw StateError('Portable v4 geometry is not enabled');
  }
  // The built-in synthetic provider follows the saved document locale even
  // if a caller used the legacy default provider. Explicit fixture providers
  // remain injectable and must be reused by measurement and the Canvas.
  if (portable && provider.runtimeType == DocumentSampleProvider) {
    provider = DocumentSampleProvider(
      documentLocaleTag(draft.portable!.locale),
    );
  }
  if (!draft.paperSpec.hasFixedHeight && !intrinsic && resolvedRect == null) {
    throw StateError(
      'Continuous geometry requires documentResolveContinuousLayout',
    );
  }
  if (intrinsic &&
      (!portable ||
          !documentIsFlowRegion(region) ||
          draft.paperSpec.hasFixedHeight)) {
    throw ArgumentError('Invalid intrinsic geometry request');
  }
  final maxRegion = draft.usesUniversalPaper
      ? DocumentPaperLimits.maxDimensionMm
      : 297.001;
  if (!width.isFinite ||
      !height.isFinite ||
      width < 0 ||
      height < 0 ||
      width > maxRegion ||
      height > maxRegion) {
    throw ArgumentError('Invalid region dimensions');
  }
  final regionRect = intrinsic
      ? null
      : resolvedRect ??
            (portable ? documentRegionContentRect(draft, region) : null);
  if (regionRect != null) {
    // The v4 measurement area is physical paper, not caller/viewport size.
    if ((width - regionRect.width).abs() > 1e-8 ||
        (height - regionRect.height).abs() > 1e-8) {
      throw ArgumentError(
        'Portable region dimensions must match physical paper',
      );
    }
    width = regionRect.width;
    height = regionRect.height;
  }
  final sourceTree = DocumentLayoutTree(
    draft.elements,
    portable: portable,
    universalPaper: draft.usesUniversalPaper,
  );
  final projected = <DocumentElement>[];
  final sources = <int, int>{};
  final dataIssues = <int, Set<DocumentDataIssue>>{};
  final occupied = sourceTree.byId.keys.toSet();
  var nextId = 1000000000;
  final repeatFailures = <int>{};
  var extraBudget =
      (portable
          ? DocumentPortableLimits.maxProjectedNodes
          : DocumentLayoutTree.maxNodes) -
      draft.elements.length;
  int allocate() {
    while (occupied.contains(nextId)) {
      nextId--;
    }
    occupied.add(nextId);
    return nextId--;
  }

  void issue(int id, DocumentDataIssue value) {
    (dataIssues[id] ??= <DocumentDataIssue>{}).add(value);
  }

  void project(
    DocumentElement e,
    int? parent,
    DocumentDataRow? row,
    String? dataset, {
    required bool clone,
    int? rowIndex,
  }) {
    final id = clone ? allocate() : e.id;
    sources[id] = e.id;
    var view = clone
        ? e.copyWith(id: id, parentId: parent, clearParent: parent == null)
        : e;
    final spec = e.data;
    if (e.textRuns.isNotEmpty) {
      DocumentResolvedInlineText resolved;
      try {
        resolved = documentResolveProjectedInlineText(
          draft, e, provider, dataset, rowIndex, row);
      } catch (_) {
        resolved = DocumentResolvedInlineText.blocked(DocumentDataIssue.incompatible);
      }
      view = view.copyWith(resolvedInlineText: resolved);
      if (!resolved.canRender) {
        // Missing/unsupported can be optional in ordinary blank output;
        // a blocking inline result must never use that relaxation.
        issue(id, DocumentDataIssue.incompatible);
        for (final problem in resolved.issues.where((p) => p.blocking)) {
          issue(id, problem.issue);
        }
      }
    } else if (spec?.binding != null) {
      final bindingSpec = spec!;
      final key = bindingSpec.binding!;
      final issues = <DocumentDataIssue>{};
      final value = documentTypedValue(
        bindingSpec.rowBinding
            ? (row == null ? null : row[key])
            : provider.scalar(key),
        bindingSpec.rowBinding
            ? (documentWireRowFields(dataset))[key]
            : DocumentDataRegistry.wireScalars[key],
        issues,
      );
       final formatted = documentFormattedValue(
        provider,
        value,
        bindingSpec.format,
        issues,
      );
      final a = documentConditionalStyle(
        bindingSpec.appearance,
        bindingSpec.rules,
        value,
        provider: provider,
        row: row,
        rowFields: documentWireRowFields(dataset),
        issues: issues,
      );
      if (issues.isNotEmpty) {
        (dataIssues[id] ??= <DocumentDataIssue>{}).addAll(issues);
      }
      view = view.copyWith(
        text: formatted,
        textMode: DocumentTextMode.literal,
        sampleTitle: false,
        data: bindingSpec.resolved(a),
        style: view.style.copyWith(
          ink: a.ink,
          fill: a.fill,
          fontPt: a.fontPt,
          bold: a.bold,
          alignment: a.align == null
              ? null
              : DocumentAlignment.values.byName(a.align!.name),
        ),
      );
    } else if (provider is DocumentRuntimeDataProvider &&
        (e.kind == DocumentElementKind.text ||
            e.kind == DocumentElementKind.field) &&
        e.textMode == DocumentTextMode.binding) {
      final issues = <DocumentDataIssue>{};
      final key = e.field.name;
      final value = documentTypedValue(
        provider.scalar(key),
        DocumentDataRegistry.wireScalars[key],
        issues,
      );
      final text = documentFormattedValue(
        provider,
        value,
        DocumentValueFormat.standard,
        issues,
      );
      if (issues.isNotEmpty) {
        (dataIssues[id] ??= <DocumentDataIssue>{}).addAll(issues);
      }
      view = view.copyWith(
        text: text,
        textMode: DocumentTextMode.literal,
        sampleTitle: false,
      );
    } else if (spec != null &&
        (e.kind == DocumentElementKind.text ||
            e.kind == DocumentElementKind.field)) {
      final a = spec.appearance;
      view = view.copyWith(
        style: view.style.copyWith(
          ink: a.ink,
          fill: a.fill,
          fontPt: a.fontPt,
          bold: a.bold,
          alignment: a.align == null
              ? null
              : DocumentAlignment.values.byName(a.align!.name),
        ),
      );
    }
    if (provider is DocumentRuntimeDataProvider && view.sampleTitle) {
      view = view.copyWith(sampleTitle: false);
    }
    if (portable && view.portable?.translations.isNotEmpty == true) {
      view = view.copyWith(
        text: view.portable!.textFor(draft.portable!.locale, view.text),
      );
    }
    projected.add(view);
    final children = sourceTree.childrenOf(e.id);
    if (spec?.repeat == true) {
      final repeatSpec = spec!;
      List<DocumentDataRow>? rows;
      try {
        rows = provider.rows(repeatSpec.dataset!);
      } catch (_) {
        if (!portable) rethrow;
      }
      final sourceIssue = provider is DocumentRuntimeDataProvider
          ? provider.datasetIssue(repeatSpec.dataset!)
          : null;
      if (sourceIssue != null) issue(id, sourceIssue);
      if (rows == null) {
        if (sourceIssue == null) issue(id, DocumentDataIssue.missing);
        if (portable &&
            !(documentBlankOutput(provider) &&
                (sourceIssue == null ||
                    documentOptionalOutputIssue(sourceIssue))))
          repeatFailures.add(id);
        return;
      }
      if (rows.isEmpty) {
        if (sourceIssue == null) issue(id, DocumentDataIssue.empty);
        return;
      }
      final limit = documentProviderRowLimit(provider);
      if (portable && rows.length > limit) {
        issue(id, DocumentDataIssue.truncated);
        repeatFailures.add(id);
        return;
      }
      final count = sourceTree.descendants(e.id).length;
      if (count == 0) return;
      final allowed = math.min(
        rows.length,
        math.min(limit, 1 + extraBudget ~/ count),
      );
      if (allowed < rows.length) {
        issue(id, DocumentDataIssue.truncated);
        if (portable) {
          repeatFailures.add(id);
          return; // V4 never presents a truncated repeat as a valid projection.
        }
      }
      extraBudget -= (allowed - 1) * count;
      for (var i = 0; i < allowed; i++) {
        for (final child in children) {
          project(
            child,
            id,
            rows[i],
            repeatSpec.dataset,
            clone: portable || clone || i > 0,
            rowIndex: i,
          );
        }
      }
    } else {
      for (final child in children) {
        project(child, id, row, dataset, clone: clone, rowIndex: rowIndex);
      }
    }
  }

  for (final root
      in sourceTree.childrenOf(null).where((e) => e.region == region)) {
    project(root, null, null, null, clone: false);
  }
  // Runtime-only projections reuse the validated source hierarchy; generated IDs
  // never escape to history, JSON or editor mutations.
  if (portable &&
      (projected.length > DocumentPortableLimits.maxProjectedNodes ||
          projected.fold<int>(
                0,
                (n, e) => n + (e.portable?.grid?.slotCount ?? 0),
              ) >
              DocumentPortableLimits.maxProjectedSlots)) {
    throw StateError('Portable projection exceeded validated resource budget');
  }
  final tree = DocumentLayoutTree._(projected);
  final overflow = <int>{}, unmeasured = <int>{};
  final overlaps = <int>{};
  final grids = <int, DocumentGridGeometry>{};
  final physical = <int, DocumentPhysicalRect>{};
  final borders = <int, DocumentInsets>{};
  final geometryIssues = <int, Set<DocumentGeometryIssue>>{};
  final contentMeasurements = <int, DocumentContentMetrics>{};
  final fittedOutputElements = <int, DocumentElement>{};
  void geometryIssue(int id, DocumentGeometryIssue value) {
    (geometryIssues[id] ??= <DocumentGeometryIssue>{}).add(value);
  }

  void invalid(int id, DocumentGeometryIssue value) {
    overflow.add(id);
    geometryIssue(id, value);
  }

  Never impossible(int id, DocumentGeometryIssue value) {
    invalid(id, value);
    throw const _DocumentGeometryUnavailable();
  }

  bool mirrored(int? parent) {
    if (!portable) return rtl;
    DocumentDirection? direction;
    DocumentLayoutOrder? order;
    var group = tree.byId[parent];
    while (group != null) {
      direction ??= group.portable?.direction;
      order ??= group.portable?.layout == DocumentGroupLayout.free
          ? DocumentLayoutOrder.physical
          : group.portable?.order;
      group = tree.byId[group.parentId];
    }
    return (order ?? draft.portable!.order) == DocumentLayoutOrder.logical &&
        (direction ?? draft.portable!.direction) == DocumentDirection.rtl;
  }

  final placements = <int, List<DocumentPlacement>>{};
  final epsilon = portable ? 1e-8 : .001;
  final maxResolvedExtentMm = draft.usesUniversalPaper
      ? DocumentPaperLimits.maxDimensionMm
      : 1188.0;

  double insetX(DocumentStyle s, [DocumentInsets? b]) =>
      2 * s.paddingMm + (b ?? s.border).left + (b ?? s.border).right;
  double insetY(DocumentStyle s, [DocumentInsets? b]) =>
      2 * s.paddingMm + (b ?? s.border).top + (b ?? s.border).bottom;
  double marginX(DocumentStyle s, double slot) =>
      portable ? s.marginMm : math.min(s.marginMm, slot / 2);
  double alignX(DocumentStyle s, double slot, double w, {bool? mirror}) {
    final margin = marginX(s, slot);
    final raw = slot - 2 * margin - w;
    final slack = portable ? raw : math.max(0.0, raw);
    final reverse = mirror ?? rtl;
    return margin +
        (switch (s.alignment) {
          DocumentAlignment.start => reverse ? slack : 0.0,
          DocumentAlignment.center => slack / 2,
          DocumentAlignment.end => reverse ? 0.0 : slack,
        });
  }

  void checkOverlap(List<DocumentPlacement> siblings, {required bool allowed}) {
    if (!portable || allowed) return;
    // At most 256 projected nodes; sweep by physical left, stable tie by ID.
    final ordered = [...siblings]
      ..sort((a, b) {
        final cmp = a.x.compareTo(b.x);
        return cmp == 0 ? a.id.compareTo(b.id) : cmp;
      });
    for (var i = 0; i < ordered.length; i++) {
      final a = ordered[i];
      for (var j = i + 1; j < ordered.length; j++) {
        final b = ordered[j];
        if (b.x >= a.x + a.width - epsilon) break;
        if (math.min(a.y + a.height, b.y + b.height) - math.max(a.y, b.y) >
                epsilon &&
            math.min(a.x + a.width, b.x + b.width) - math.max(a.x, b.x) >
                epsilon) {
          overlaps.addAll([a.id, b.id]);
          geometryIssue(a.id, DocumentGeometryIssue.overlap);
          geometryIssue(b.id, DocumentGeometryIssue.overlap);
        }
      }
    }
  }

  DocumentContentMetrics? measureContent(
    DocumentElement e,
    double w,
    double? h,
  ) {
    if (measure2D == null) return null;
    DocumentContentMetrics? result;
    try {
      result = measure2D(
        e,
        w,
        h,
        documentInheritedDirection(draft, e, tree.byId),
      );
    } catch (_) {
      geometryIssue(e.id, DocumentGeometryIssue.invalidMeasurement);
      return null;
    }
    if (result == null) return null;
    if (!result.isValid ||
        (result.availableWidthMm - w).abs() > epsilon ||
        result.availableHeightMm != h) {
      geometryIssue(e.id, DocumentGeometryIssue.invalidMeasurement);
      return null;
    }
    // Re-measure complete fixed numeric fields at a readable smaller font.
    // Only the transient output projection changes, never the source draft,
    // physical box, value, precision or financial calculation.
    final original = sourceTree.byId[sources[e.id] ?? e.id];
    final binding = original?.data;
    final type = binding == null || binding.rowBinding
        ? null
        : DocumentDataRegistry.wireScalars[binding.binding];
    bool fits(DocumentContentMetrics m) =>
        m.isValid &&
        (m.availableWidthMm - w).abs() <= epsilon &&
        m.availableHeightMm == h &&
        !m.horizontalOverflow &&
        !m.verticalOverflow &&
        !m.truncated &&
        m.rotatedWidthMm <= w + epsilon &&
        (h == null || m.rotatedHeightMm <= h + epsilon);
    if (draft.usesUniversalPaper &&
        documentBlankOutput(provider) &&
        e.kind == DocumentElementKind.field &&
        e.style.heightMode == DocumentHeightMode.fixed &&
        h != null &&
        e.text.isNotEmpty &&
        e.data != null &&
        (type == DocumentValueType.money || type == DocumentValueType.number) &&
        !(dataIssues[e.id]?.any(documentBlockingOutputIssue) ?? false) &&
        !fits(result)) {
      final appearance = e.data!.appearance;
      final initialFont = appearance.fontPt ?? e.style.fontPt;
      final minimum = math.min(8.0, initialFont);
      for (
        var pt = math.max(minimum, initialFont - .5);
        pt < initialFont;
        pt = math.max(minimum, pt - .5)
      ) {
        final candidate = e.copyWith(
          style: e.style.copyWith(fontPt: pt),
          data: e.data!.resolved(
            appearance.merge(DocumentCellStyle(fontPt: pt)),
          ),
        );
        DocumentContentMetrics? measured;
        try {
          measured = measure2D(
            candidate,
            w,
            h,
            documentInheritedDirection(draft, candidate, tree.byId),
          );
        } catch (_) {
          break;
        }
        if (measured != null && fits(measured)) {
          fittedOutputElements[e.id] = candidate;
          result = measured;
          break;
        }
        if (pt == minimum) break;
      }
    }
    contentMeasurements[e.id] = result!;
    if (result.rotatedWidthMm > maxResolvedExtentMm ||
        result.rotatedHeightMm > maxResolvedExtentMm) {
      invalid(e.id, DocumentGeometryIssue.extent);
    }
    if (result.horizontalOverflow || result.rotatedWidthMm > w + epsilon) {
      invalid(e.id, DocumentGeometryIssue.horizontalOverflow);
    }
    if (result.verticalOverflow ||
        (h != null && result.rotatedHeightMm > h + epsilon)) {
      invalid(e.id, DocumentGeometryIssue.verticalOverflow);
    }
    if (result.truncated) invalid(e.id, DocumentGeometryIssue.truncation);
    return result;
  }

  DocumentGeometry resultFor(List<DocumentPlacement> roots) => DocumentGeometry(
    roots,
    placements,
    overflow,
    unmeasured,
    elements: {...tree.byId, ...fittedOutputElements},
    sources: sources,
    dataIssues: dataIssues,
    grids: grids,
    physicalPlacements: physical,
    effectiveBorders: {
      for (final id in physical.keys)
        if (borders.containsKey(id)) id: borders[id]!,
    },
    geometryIssues: geometryIssues,
    overlaps: overlaps,
    regionContentRect: regionRect,
    contentMeasurements: contentMeasurements,
  );
  // Decorative slots keep their physical order and original v1 sizing.
  if (!documentIsFlowRegion(region)) {
    final roots = tree
        .childrenOf(null)
        .where((e) => e.region == region)
        .toList();
    final horizontal =
        region == DocumentRegion.topEdge || region == DocumentRegion.bottomEdge;
    final result = <DocumentPlacement>[];
    if (roots.isNotEmpty) {
      final slotW = horizontal ? width / roots.length : width;
      final slotH = horizontal ? height : height / roots.length;
      for (var i = 0; i < roots.length; i++) {
        final e = roots[i], s = e.style;
        final rawW = (slotW - 2 * marginX(s, slotW)) * s.widthPercent / 100;
        final rawH = slotH - 2 * s.marginMm;
        final w = portable ? rawW : math.max(0.0, rawW);
        final h = portable ? rawH : math.max(0.0, rawH);
        if (w <= 0 || h <= 0) {
          overflow.add(e.id);
          if (portable) {
            geometryIssue(e.id, DocumentGeometryIssue.insets);
            continue;
          }
        }
        final x =
            (horizontal ? i * slotW : 0.0) +
            alignX(s, slotW, w, mirror: portable ? false : null);
        final y =
            (horizontal ? 0.0 : i * slotH) +
            (portable ? s.marginMm : math.min(s.marginMm, slotH / 2));
        result.add(DocumentPlacement(e.id, x, y, w, h));
        if (portable) {
          if (w - insetX(s) <= 0 || h - insetY(s) <= 0) {
            invalid(e.id, DocumentGeometryIssue.insets);
          }
          physical[e.id] = DocumentPhysicalRect(x, y, w, h);
          borders[e.id] = s.border;
          final rotated =
              e.portable?.rotation == 90 || e.portable?.rotation == 270;
          if (measure2D != null &&
              w - insetX(s) > 0 &&
              h - insetY(s) > 0 &&
              (e.kind == DocumentElementKind.text ||
                  e.kind == DocumentElementKind.field ||
                  e.kind == DocumentElementKind.table ||
                  e.kind == DocumentElementKind.image)) {
            if (measureContent(e, w - insetX(s), h - insetY(s)) == null) {
              unmeasured.add(e.id);
              geometryIssue(
                e.id,
                rotated
                    ? DocumentGeometryIssue.rotationDeferred
                    : DocumentGeometryIssue.unknownMeasurement,
              );
            }
          } else if (rotated) {
            unmeasured.add(e.id);
            geometryIssue(e.id, DocumentGeometryIssue.rotationDeferred);
          }
        }
      }
    }
    return resultFor(result);
  }

  // Bound even adversarial intrinsic measurements and nested sums. A
  // future page-flow adapter must split/report this diagnostic, not print it.
  _MeasuredDocumentNode size(
    DocumentElement e,
    double slot, {
    DocumentInsets? border,
  }) {
    final s = e.style;
    final rawW = (slot - 2 * marginX(s, slot)) * s.widthPercent / 100;
    final w = portable ? rawW : math.max(0.0, rawW);
    final b = border ?? s.border;
    if (portable) borders[e.id] = b;
    final rawInnerW = w - insetX(s, b);
    final innerW = portable ? rawInnerW : math.max(0.0, rawInnerW);
    if (portable &&
        (w <= 0 || innerW <= 0 || !w.isFinite || !innerW.isFinite)) {
      impossible(e.id, DocumentGeometryIssue.insets);
    }
    if (e.kind == DocumentElementKind.table && e.data?.dataset != null) {
      final table = documentTableData(e.data!, provider,elementStyle:e.style);
      if (table.issues.isNotEmpty) {
        (dataIssues[e.id] ??= <DocumentDataIssue>{}).addAll(table.issues);
      }
      if (table.widths(innerW) == null) {
        issue(e.id, DocumentDataIssue.widthOverflow);
        if (portable) {
          invalid(e.id, DocumentGeometryIssue.contentFit);
        } else {
          overflow.add(e.id);
        }
      }
    }
    final children = tree.childrenOf(e.id);
    final grid = portable ? e.portable?.grid : null;
    final free = portable && e.portable?.layout == DocumentGroupLayout.free;
    if (grid != null) {
      final columns = _resolveGridTracks(
        grid.columns,
        grid.columnGapMm,
        innerW,
        onFailure: () => impossible(e.id, DocumentGeometryIssue.tracks),
      );
      if (columns.extent > innerW + epsilon) {
        invalid(e.id, DocumentGeometryIssue.tracks);
      }
      final plan = _GridBorderPlan(grid, children)
        ..prepare(mirrored(e.id), sources);
      final nodes = <_MeasuredDocumentNode>[];
      final slots = <double>[];
      for (final child in children) {
        final c = child.portable!.cell!;
        final span = columns.span(c.column, c.colSpan);
        slots.add(span);
        nodes.add(size(child, span, border: plan.insets[child.id]));
      }
      final fixed = s.heightMode == DocumentHeightMode.fixed;
      final availableHeight = fixed ? s.heightMm - insetY(s, b) : null;
      if (availableHeight != null && availableHeight <= 0) {
        impossible(e.id, DocumentGeometryIssue.insets);
      }
      final rowSizes = _gridTrackSizes(
        grid.rows,
        grid.rowGapMm,
        availableHeight,
        onFailure: () => impossible(e.id, DocumentGeometryIssue.tracks),
      );
      // Non-spanning children first, then spans, in stable source array order.
      for (final spanning in [false, true]) {
        for (final n in nodes) {
          final c = n.element.portable!.cell!;
          if ((c.rowSpan > 1) != spanning) continue;
          final needed = n.height + 2 * n.element.style.marginMm;
          final end = c.row + c.rowSpan;
          var extent = grid.rowGapMm * (c.rowSpan - 1);
          final autos = <int>[];
          for (var i = c.row; i < end; i++) {
            extent += rowSizes[i];
            if (grid.rows[i].mode == DocumentTrackMode.auto) autos.add(i);
          }
          final deficit = needed - extent;
          if (deficit > 0) {
            if (autos.isEmpty) {
              if (deficit > epsilon) {
                invalid(n.element.id, DocumentGeometryIssue.cellFit);
              }
            } else {
              var distributed = 0.0;
              for (var i = 0; i < autos.length; i++) {
                final add = i == autos.length - 1
                    ? deficit - distributed
                    : deficit / autos.length;
                rowSizes[autos[i]] += add;
                distributed += add;
              }
            }
          }
        }
      }
      for (var i = 0; i < rowSizes.length; i++) {
        if (grid.rows[i].mode == DocumentTrackMode.auto && rowSizes[i] == 0) {
          rowSizes[i] = 1;
        }
      }
      final rows = _GridAxis(rowSizes, grid.rowGapMm);
      final required = rows.extent + insetY(s, b);
      final h = switch (s.heightMode) {
        DocumentHeightMode.fixed => s.heightMm,
        DocumentHeightMode.minimum => math.max(s.heightMm, required),
        DocumentHeightMode.auto => math.max(
          DocumentWireLimits.heightMin,
          required,
        ),
      };
      if (h > maxResolvedExtentMm) {
        impossible(e.id, DocumentGeometryIssue.extent);
      }
      if (h - insetY(s, b) <= 0 || required > h + epsilon) {
        invalid(e.id, DocumentGeometryIssue.tracks);
      }
      final resolved = plan.resolve(columns, rows, innerW, mirrored(e.id));
      return _MeasuredDocumentNode(e, w, h, nodes, slots, grid: resolved);
    }
    final row = e.flow == DocumentFlow.row && !free;
    final gap = s.gapMm * math.max(0, children.length - 1);
    final weight = children.fold<double>(0, (n, c) => n + c.style.widthWeight);
    final rawAvailable = innerW - gap;
    if (portable && row && children.isNotEmpty && rawAvailable <= 0) {
      impossible(e.id, DocumentGeometryIssue.tracks);
    }
    final available = portable ? rawAvailable : math.max(0.0, rawAvailable);
    final slots = <double>[
      for (final c in children)
        row ? available * c.style.widthWeight / weight : innerW,
    ];
    if (portable && row && slots.isNotEmpty) {
      slots[slots.length - 1] =
          available -
          slots.take(slots.length - 1).fold<double>(0, (a, b) => a + b);
    }
    final nodes = <_MeasuredDocumentNode>[
      for (var i = 0; i < children.length; i++) size(children[i], slots[i]),
    ];
    double natural = 0;
    if (nodes.isNotEmpty) {
      final extents = nodes.map(
        (n) => free
            ? n.element.position!.yMm + n.height
            : n.height + 2 * n.element.style.marginMm,
      );
      natural = row || free
          ? extents.reduce(math.max)
          : extents.fold<double>(gap, (n, h) => n + h);
      if (row && gap > innerW + epsilon) overflow.add(e.id);
    } else if (portable && repeatFailures.contains(e.id)) {
      geometryIssue(e.id, DocumentGeometryIssue.repeatUnavailable);
      unmeasured.add(e.id);
      if (s.heightMode != DocumentHeightMode.fixed) {
        throw const _DocumentGeometryUnavailable();
      }
    } else if (e.kind == DocumentElementKind.group &&
        e.data?.repeat == true &&
        (dataIssues[e.id]?.isNotEmpty ?? false) &&
        (!portable || measure2D != null)) {
      // Keep the authored group; optional empty output has no printed warning.
      final label = documentBlankOutput(provider)
          ? ''
          : documentIssueLabel(provider, dataIssues[e.id]!);
      final direction = e.portable?.direction;
      final placeholder = DocumentElement(
        id: e.id,
        kind: DocumentElementKind.text,
        region: e.region,
        text: label,
        style: s,
        parentId: portable ? e.parentId : null,
        data: portable ? e.data : null,
        portable: portable
            ? DocumentPortableElement(
                textDirection: direction == null
                    ? DocumentTextDirection.inherit
                    : direction == DocumentDirection.rtl
                    ? DocumentTextDirection.rtl
                    : DocumentTextDirection.ltr,
              )
            : null,
      );
      if (portable) {
        final h = s.heightMode == DocumentHeightMode.fixed
            ? s.heightMm - insetY(s, b)
            : null;
        final metric = h != null && h <= 0
            ? null
            : measureContent(placeholder, innerW, h);
        if (metric == null) {
          unmeasured.add(e.id);
          geometryIssue(e.id, DocumentGeometryIssue.unknownMeasurement);
          if (s.heightMode != DocumentHeightMode.fixed) {
            throw const _DocumentGeometryUnavailable();
          }
        } else {
          natural = metric.renderedHeightMm;
        }
      } else {
        final measured = measure?.call(placeholder, innerW);
        natural = measured != null && measured.isFinite && measured >= 0
            ? math.min(measured, maxResolvedExtentMm)
            : math.max(0.0, s.heightMm - insetY(s));
      }
    } else if (portable && e.kind != DocumentElementKind.group) {
      final intrinsic =
          e.kind == DocumentElementKind.text ||
          e.kind == DocumentElementKind.field ||
          e.kind == DocumentElementKind.table ||
          (e.kind == DocumentElementKind.image &&
              (measure2D != null || s.heightMode != DocumentHeightMode.fixed));
      if (intrinsic) {
        double? measured;
        var failed = false;
        final rotated =
            e.portable?.rotation == 90 || e.portable?.rotation == 270;
        if (measure2D != null) {
          final availableHeight = s.heightMode == DocumentHeightMode.fixed
              ? s.heightMm - insetY(s, b)
              : null;
          if (availableHeight != null && availableHeight <= 0) {
            invalid(e.id, DocumentGeometryIssue.insets);
          } else {
            final result = measureContent(e, innerW, availableHeight);
            measured = result?.renderedHeightMm;
          }
        } else if (!rotated) {
          try {
            measured = measure?.call(e, innerW);
          } catch (_) {
            failed = true;
          }
        }
        if (measured == null || !measured.isFinite || measured < 0) {
          unmeasured.add(e.id);
          geometryIssue(
            e.id,
            rotated
                ? DocumentGeometryIssue.rotationDeferred
                : measured == null && !failed
                ? DocumentGeometryIssue.unknownMeasurement
                : DocumentGeometryIssue.invalidMeasurement,
          );
          if (s.heightMode != DocumentHeightMode.fixed) {
            throw const _DocumentGeometryUnavailable();
          }
        } else {
          if (measured > maxResolvedExtentMm) {
            impossible(e.id, DocumentGeometryIssue.extent);
          }
          natural = measured;
        }
      } else if (s.heightMode != DocumentHeightMode.fixed) {
        natural = s.heightMm - insetY(s, b);
        if (natural < 0) impossible(e.id, DocumentGeometryIssue.insets);
      }
    } else if (e.kind != DocumentElementKind.group &&
        (s.heightMode != DocumentHeightMode.fixed ||
            (measure != null &&
                (e.kind == DocumentElementKind.text ||
                    e.kind == DocumentElementKind.field ||
                    e.kind == DocumentElementKind.table)))) {
      if (e.kind == DocumentElementKind.line ||
          e.kind == DocumentElementKind.box ||
          e.kind == DocumentElementKind.spacer) {
        natural = math.max(0.0, s.heightMm - insetY(s));
      } else {
        final measured = measure?.call(e, innerW);
        if (measured == null || !measured.isFinite || measured < 0) {
          unmeasured.add(e.id);
          natural = math.max(0.0, s.heightMm - insetY(s));
        } else {
          if (measured > maxResolvedExtentMm) overflow.add(e.id);
          natural = math.min(measured, maxResolvedExtentMm);
        }
      }
    }
    final required = natural + insetY(s, b);
    final requestedHeight = switch (s.heightMode) {
      DocumentHeightMode.fixed => s.heightMm,
      DocumentHeightMode.minimum => math.max(s.heightMm, required),
      DocumentHeightMode.auto => math.max(
        DocumentWireLimits.heightMin,
        required,
      ),
    };
    if (portable) {
      if (requestedHeight > maxResolvedExtentMm || !requestedHeight.isFinite) {
        impossible(e.id, DocumentGeometryIssue.extent);
      }
      if (requestedHeight - insetY(s, b) <= 0) {
        invalid(e.id, DocumentGeometryIssue.insets);
      }
      if (required > requestedHeight + epsilon) {
        invalid(e.id, DocumentGeometryIssue.contentFit);
      }
      return _MeasuredDocumentNode(e, w, requestedHeight, nodes, slots);
    }
    final h = math.min(requestedHeight, maxResolvedExtentMm);
    if (requestedHeight > maxResolvedExtentMm ||
        w <= 0 ||
        (e.kind != DocumentElementKind.line &&
            e.kind != DocumentElementKind.box &&
            e.kind != DocumentElementKind.spacer &&
            (w - insetX(s) <= 0 || h - insetY(s) <= 0)) ||
        (required > h + epsilon &&
            (nodes.isNotEmpty ||
                (measure != null &&
                    (e.kind == DocumentElementKind.text ||
                        e.kind == DocumentElementKind.field ||
                        e.kind == DocumentElementKind.table))))) {
      overflow.add(e.id);
    }
    return _MeasuredDocumentNode(e, w, h, nodes, slots);
  }

  void layoutChildren(_MeasuredDocumentNode node) {
    if (node.grid != null) grids[node.element.id] = node.grid!;
    if (node.children.isEmpty) return;
    final s = node.element.style;
    final row = node.element.flow == DocumentFlow.row;
    final b = borders[node.element.id] ?? s.border;
    final rawW = node.width - insetX(s, b), rawH = node.height - insetY(s, b);
    final w = portable ? rawW : math.max(0.0, rawW);
    final h = portable ? rawH : math.max(0.0, rawH);
    final reverse = mirrored(node.element.id);
    final free =
        portable && node.element.portable?.layout == DocumentGroupLayout.free;
    var cursor = 0.0;
    final result = <DocumentPlacement>[];
    for (var i = 0; i < node.children.length; i++) {
      final child = node.children[i], cs = child.element.style;
      final slot = node.horizontalSlots[i];
      final cell = node.grid?.cells[child.element.id];
      final p = free ? child.element.position : null;
      final x = cell != null
          ? cell.x + cs.marginMm
          : p != null
          ? p.xMm
          : (row ? (reverse ? w - cursor - slot : cursor) : 0.0) +
                alignX(cs, slot, child.width, mirror: reverse);
      final y = cell != null
          ? cell.y + cs.marginMm
          : p != null
          ? p.yMm
          : row
          ? (switch (s.crossAlignment) {
              DocumentCrossAlignment.top => cs.marginMm,
              DocumentCrossAlignment.center =>
                portable
                    ? (h - child.height) / 2
                    : math.max(cs.marginMm, (h - child.height) / 2),
              DocumentCrossAlignment.bottom =>
                portable
                    ? h - child.height - cs.marginMm
                    : math.max(cs.marginMm, h - child.height - cs.marginMm),
            })
          : cursor + cs.marginMm;
      if (x < -epsilon ||
          y < -epsilon ||
          x + child.width > w + epsilon ||
          y + child.height > h + epsilon ||
          cs.marginMm * 2 >= slot) {
        overflow.add(child.element.id);
      }
      if (portable) {
        if (x - cs.marginMm < -epsilon ||
            y - cs.marginMm < -epsilon ||
            x + child.width + cs.marginMm > w + epsilon ||
            y + child.height + cs.marginMm > h + epsilon) {
          invalid(child.element.id, DocumentGeometryIssue.bounds);
        }
        if (cell != null &&
            (child.width + 2 * cs.marginMm > cell.width + epsilon ||
                child.height + 2 * cs.marginMm > cell.height + epsilon)) {
          invalid(child.element.id, DocumentGeometryIssue.cellFit);
        }
        final parent = physical[node.element.id]!;
        physical[child.element.id] = DocumentPhysicalRect(
          parent.x + b.left + s.paddingMm + x,
          parent.y + b.top + s.paddingMm + y,
          child.width,
          child.height,
        );
      }
      result.add(
        DocumentPlacement(child.element.id, x, y, child.width, child.height),
      );
      cursor += (row ? slot : child.height + 2 * cs.marginMm) + s.gapMm;
      layoutChildren(child);
    }
    placements[node.element.id] = result;
    checkOverlap(result, allowed: free && node.element.portable!.allowOverlap);
  }

  var cursor = 0.0;
  final roots = <DocumentPlacement>[];
  for (final e in tree.childrenOf(null).where((e) => e.region == region)) {
    final _MeasuredDocumentNode node;
    try {
      node = size(e, width);
    } on _DocumentGeometryUnavailable {
      // The next flow origin is unknown: do not fabricate subsequent boxes.
      invalid(e.id, DocumentGeometryIssue.unresolvedSubtree);
      break;
    }
    final s = e.style, p = e.position;
    final x = p == null
        ? alignX(s, width, node.width, mirror: mirrored(null))
        : portable
        ? p.xMm
        : documentRange(p.xMm, 0, math.max(0.0, width - node.width), 0);
    final y = p == null
        ? cursor + s.marginMm
        : portable
        ? p.yMm
        : documentRange(p.yMm, 0, math.max(0.0, height - node.height), 0);
    if (x + node.width > width + epsilon ||
        y + node.height > height + epsilon ||
        (p != null &&
            (p.xMm + node.width > width + epsilon ||
                p.yMm + node.height > height + epsilon))) {
      overflow.add(e.id);
    }
    if (portable) {
      if (x < -epsilon ||
          y < -epsilon ||
          x + node.width > width + epsilon ||
          y + node.height > height + epsilon ||
          (p == null && y + node.height + s.marginMm > height + epsilon)) {
        invalid(e.id, DocumentGeometryIssue.bounds);
      }
      physical[e.id] = DocumentPhysicalRect(x, y, node.width, node.height);
    }
    roots.add(DocumentPlacement(e.id, x, y, node.width, node.height));
    // Explicit roots retain their original flow slot, as in v1.
    cursor += node.height + 2 * s.marginMm;
    layoutChildren(node);
  }
  checkOverlap(roots, allowed: draft.portable?.allowRootOverlap ?? false);
  return resultFor(roots);
}

List<DocumentPlacement> documentPlacements(
  DocumentLayoutDraft draft,
  DocumentRegion region,
  double width,
  double height, {
  required bool rtl,
  DocumentContentMeasure? measure,
  DocumentDataProvider provider = const DocumentSampleProvider(),
}) => documentResolveGeometry(
  draft,
  region,
  width,
  height,
  rtl: rtl,
  measure: measure,
  provider: provider,
).roots;

bool documentPreviewHasOverflow(
  DocumentLayoutDraft draft, {
  required bool rtl,
  DocumentContentMeasure? measure,
  DocumentDataProvider provider = const DocumentSampleProvider(),
}) {
  if (draft.portable != null ||
      !DocumentLayoutTree.valid(draft.elements) ||
      documentVerticalScale(draft) < 1) {
    return true;
  }
  for (final region in DocumentRegion.values) {
    final roots = draft.elements
        .where((e) => e.region == region && e.parentId == null)
        .toList();
    if (roots.isEmpty) continue;
    final (width, height) = documentRegionContentSize(draft, region);
    if (width <= 0 || height <= 0) return true;
    final g = documentResolveGeometry(
      draft,
      region,
      width,
      height,
      rtl: rtl,
      measure: measure,
      provider: provider,
    );
    if (g.hasOverflow || g.hasDataWarnings) return true;
  }
  return false;
}

/// Nearest matching physical edge/centre, falling back to a 1 mm grid.
DocumentPosition documentSnapPosition(
  DocumentPlacement moving,
  Iterable<DocumentPlacement> peers,
  double width,
  double height, {
  required bool snap,
}) {
  double axis(
    double value,
    double length,
    double limit,
    Iterable<double> guides,
  ) {
    if (!value.isFinite) return 0;
    var best = value.roundToDouble();
    var distance = 1.5;
    if (snap) {
      for (final guide in guides) {
        for (final offset in [0.0, length / 2, length]) {
          final candidate = guide - offset;
          final d = (candidate - value).abs();
          if (d < distance) {
            best = candidate;
            distance = d;
          }
        }
      }
    }
    return documentRange(
      snap ? best : value,
      0,
      math.max(0.0, limit - length),
      0,
    );
  }

  final others = peers.where((p) => p.id != moving.id).toList();
  return DocumentPosition(
    axis(moving.x, moving.width, width, [
      0,
      width / 2,
      width,
      for (final p in others) ...[p.x, p.x + p.width / 2, p.x + p.width],
    ]),
    axis(moving.y, moving.height, height, [
      0,
      height / 2,
      height,
      for (final p in others) ...[p.y, p.y + p.height / 2, p.y + p.height],
    ]),
  );
}

/// Snap the moving lower/right resize edges to the same geometry as moving.
(double, double) documentSnapSize(
  DocumentPlacement original,
  double proposedWidth,
  double proposedHeight,
  Iterable<DocumentPlacement> peers,
  double minWidth,
  double maxWidth,
  double maxHeight, {
  required bool snap,
}) {
  final others = peers.where((p) => p.id != original.id).toList();
  double extent(
    double requested,
    double origin,
    double min,
    double max,
    double fallback,
    Iterable<double> guides,
  ) {
    if (!requested.isFinite) return documentRange(fallback, min, max, min);
    var value = snap ? requested.roundToDouble() : requested;
    var distance = 1.5;
    if (snap) {
      for (final guide in guides) {
        final candidate = guide - origin;
        final d = (candidate - requested).abs();
        if (candidate >= min && candidate <= max && d < distance) {
          value = candidate;
          distance = d;
        }
      }
    }
    return documentRange(value, min, max, min);
  }

  return (
    extent(proposedWidth, original.x, minWidth, maxWidth, original.width, [
      original.x + maxWidth,
      for (final p in others) ...[p.x, p.x + p.width / 2, p.x + p.width],
    ]),
    extent(proposedHeight, original.y, 2, maxHeight, original.height, [
      original.y + maxHeight,
      for (final p in others) ...[p.y, p.y + p.height / 2, p.y + p.height],
    ]),
  );
}

(double?, double?) documentAlignmentGuides(
  DocumentPlacement active,
  Iterable<DocumentPlacement> peers,
  double width,
  double height,
) {
  final others = peers.where((p) => p.id != active.id).toList();
  double? match(List<double> values, Iterable<double> guides) {
    for (final value in values) {
      for (final guide in guides) {
        if ((value - guide).abs() < .05) return guide;
      }
    }
    return null;
  }

  return (
    match(
      [active.x, active.x + active.width / 2, active.x + active.width],
      [
        0,
        width / 2,
        width,
        for (final p in others) ...[p.x, p.x + p.width / 2, p.x + p.width],
      ],
    ),
    match(
      [active.y, active.y + active.height / 2, active.y + active.height],
      [
        0,
        height / 2,
        height,
        for (final p in others) ...[p.y, p.y + p.height / 2, p.y + p.height],
      ],
    ),
  );
}

/// Read-only preview of explicit body-root break intents. This is NOT pagination:
/// no automatic overflow splitting, row/header continuation or print fidelity.
/// Every section is a filtered view of the original source tree; IDs and styles
/// are retained. The shared Canvas/measurement pipeline renders each view.
List<DocumentLayoutDraft> documentPreviewSections(
  DocumentLayoutDraft draft, {
  bool allowPortable = false,
}) {
  if (draft.portable != null && !allowPortable) {
    throw StateError('Portable v4 preview is not enabled');
  }
  if (!draft.paperSpec.hasFixedHeight) return List.unmodifiable([draft]);
  final tree = DocumentLayoutTree(
    draft.elements,
    portable: draft.portable != null,
    universalPaper: draft.usesUniversalPaper,
  );
  final sections = <Set<int>>[];
  var current = <int>{};
  void flush() {
    if (current.isEmpty) return;
    sections.add(current);
    current = <int>{};
  }

  for (final root
      in tree.childrenOf(null).where((e) => e.region == DocumentRegion.body)) {
    if (root.data?.breakBefore == true) flush();
    current.add(root.id);
    current.addAll(tree.descendants(root.id).map((e) => e.id));
    if (root.data?.breakAfter == true) flush();
  }
  flush();
  if (sections.length < 2) return List.unmodifiable([draft]);
  bool visible(DocumentRepeat policy, int i) => switch (policy) {
    DocumentRepeat.everyPage => true,
    DocumentRepeat.firstPage => i == 0,
    DocumentRepeat.lastPage => i == sections.length - 1,
  };
  return List.unmodifiable([
    for (var i = 0; i < sections.length; i++)
      draft.copyWith(
        elements: [
          for (final e in draft.elements)
            if (switch (e.region) {
              DocumentRegion.body => sections[i].contains(e.id),
              DocumentRegion.header => visible(draft.headerRepeat, i),
              DocumentRegion.footer => visible(draft.footerRepeat, i),
              _ => true,
            })
              e,
        ],
      ),
  ]);
}

/// Shared capability detection for the V5 codec and output gates.
bool documentElementHasRichText(DocumentElement e) => e.textRuns.isNotEmpty || (e.data?.columns.any((c)=>c.textRuns.isNotEmpty)??false);

/// Canonical source-only dependency discovery; slash keys are catalog notation,
/// never serialized binding IDs. Includes explicit condition-only references.
Set<String> documentRichTextDependencies(DocumentLayoutDraft draft) {
  final tree=DocumentLayoutTree(draft.elements,portable:draft.portable!=null,
    universalPaper:draft.usesUniversalPaper);
  final keys=<String>{};
  void add(List<DocumentTextRun> runs,String? dataset) {
    for(final run in runs) {
      keys.addAll(run.bindings(row:false));
      for(final id in run.bindings(row:true))keys.add('$dataset/$id');
    }
  }
  for(final element in draft.elements) {
    var parent=tree.byId[element.parentId];
    while(parent!=null && parent.data?.repeat!=true)parent=tree.byId[parent.parentId];
    add(element.textRuns,parent?.data?.dataset);
    for(final column in element.data?.columns??const <DocumentDataColumn>[]) {
      add(column.textRuns,element.data?.dataset);
      if (column.textRuns.isNotEmpty) {
        for (final rule in column.rules) {
          final id = rule.conditionBinding;
          if (id == null) continue;
          keys.add(rule.conditionRowBinding ? '${element.data?.dataset}/$id' : id);
        }
      }
    }
  }
  return Set.unmodifiable(keys);
}


/// Every custom binding in a template, including ordinary columns, repeat
/// fields and explicit condition dependencies. Slash is catalog notation.
Set<String> documentCargoCustomDependencies(DocumentLayoutDraft draft) {
  final keys = documentRichTextDependencies(draft)
      .where((key) => key.startsWith('cf.') || key.contains('/cf.')).toSet();
  final tree = DocumentLayoutTree(draft.elements, portable: draft.portable != null,
      universalPaper: draft.usesUniversalPaper);
  void add(String? id, bool row, String? dataset) {
    if (id?.startsWith('cf.') != true) return;
    keys.add(row ? '$dataset/$id' : id!);
  }
  void rules(List<DocumentStyleRule> rules, String? dataset) {
    for (final rule in rules) {
      add(rule.conditionBinding, rule.conditionRowBinding, dataset);
    }
  }
  for (final element in draft.elements) {
    var parent = tree.byId[element.parentId];
    while (parent != null && parent.data?.repeat != true) {
      parent = tree.byId[parent.parentId];
    }
    final rowDataset = parent?.data?.dataset;
    final data = element.data;
    if (data == null) continue;
    add(data.binding, data.rowBinding, rowDataset);
    rules(data.rules, rowDataset);
    for (final column in data.columns) {
      add(column.field, true, data.dataset);
      rules(column.rules, data.dataset);
    }
  }
  return Set.unmodifiable(keys);
}
