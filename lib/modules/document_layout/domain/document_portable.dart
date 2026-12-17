part of 'document_layout.dart';

/// V4 source contract only. No renderer or second draft/state model.
abstract final class DocumentPortableLimits {
  static const maxNodes = 256;
  static const maxContainerDepth = 6;
  static const maxRows = 24;
  static const maxColumns = 16;
  static const maxSlots = 512;
  static const maxTextUnits = 65536;
  static const maxProjectedNodes = 256;
  static const maxProjectedSlots = 512;
}

enum DocumentLocale { faAf, psAf, en }
enum DocumentDirection { ltr, rtl }
enum DocumentLayoutOrder { physical, logical }
enum DocumentTextDirection { inherit, auto, ltr, rtl }
enum DocumentTextAlignment { inherit, left, center, right, start, end }
enum DocumentGroupLayout { flow, grid, free }
enum DocumentTrackMode { fixed, weight, auto }
enum DocumentBorderPolicy { separate, collapse }
enum DocumentStrokePattern { solid, dashed, dotted, doubleLine }

/// A document's locale is not the locale of the application.
class DocumentPortableSettings {
  const DocumentPortableSettings({
    required this.locale,
    required this.direction,
    this.order = DocumentLayoutOrder.physical,
    this.allowRootOverlap = false,
  });
  final DocumentLocale locale;
  final DocumentDirection direction;
  final DocumentLayoutOrder order;
  final bool allowRootOverlap;
}

class DocumentGridTrack {
  const DocumentGridTrack.fixed(double mm)
    : mode = DocumentTrackMode.fixed, value = mm;
  const DocumentGridTrack.weight(double weight)
    : mode = DocumentTrackMode.weight, value = weight;
  const DocumentGridTrack.auto()
    : mode = DocumentTrackMode.auto, value = null;
  final DocumentTrackMode mode;
  /// Millimetres for fixed; dimensionless for weight; absent for auto.
  final double? value;
}

class DocumentGridSpec {
  DocumentGridSpec({
    required List<DocumentGridTrack> rows,
    required List<DocumentGridTrack> columns,
    this.rowGapMm = 0,
    this.columnGapMm = 0,
    this.borderPolicy = DocumentBorderPolicy.separate,
  }) : rows = List.unmodifiable(rows), columns = List.unmodifiable(columns);
  final List<DocumentGridTrack> rows, columns;
  final double rowGapMm, columnGapMm;
  final DocumentBorderPolicy borderPolicy;
  int get slotCount => rows.length * columns.length;
}

/// A cell is owned by an ordinary stable-ID child element. Unoccupied slots
/// require no element; use an empty text/box child for an editable blank cell.
class DocumentGridCell {
  const DocumentGridCell({
    required this.row, required this.column,
    this.rowSpan = 1, this.colSpan = 1,
  });
  final int row, column, rowSpan, colSpan;
}

/// Optional additions to an existing element, frozen with the draft.
/// Invalid combinations are rejected by the tree and codec, not coerced.
class DocumentPortableElement {
  DocumentPortableElement({
    this.layout = DocumentGroupLayout.flow,
    this.grid,
    this.cell,
    this.direction,
    this.order,
    this.allowOverlap = false,
    this.textDirection = DocumentTextDirection.inherit,
    this.textAlign = DocumentTextAlignment.inherit,
    this.rotation = 0,
    this.fontFamily = 'Vazir',
    Map<DocumentLocale, String> translations = const {},
    this.linePattern = DocumentStrokePattern.solid,
    Map<DocumentSide, DocumentStrokePattern> borderPatterns = const {},
  }) : translations = Map.unmodifiable(translations),
       borderPatterns = Map.unmodifiable(borderPatterns);
  final DocumentGroupLayout layout;
  final DocumentGridSpec? grid;
  final DocumentGridCell? cell;
  final DocumentDirection? direction;
  final DocumentLayoutOrder? order;
  final bool allowOverlap;
  final DocumentTextDirection textDirection;
  final DocumentTextAlignment textAlign;
  final int rotation;
  final String fontFamily;
  final Map<DocumentLocale, String> translations;
  final DocumentStrokePattern linePattern;
  final Map<DocumentSide, DocumentStrokePattern> borderPatterns;

  DocumentPortableElement copyWith({DocumentGroupLayout? layout,
    DocumentGridSpec? grid, bool clearGrid=false, DocumentGridCell? cell,
    bool clearCell=false, DocumentDirection? direction, bool clearDirection=false,
    DocumentLayoutOrder? order, bool clearOrder=false, bool? allowOverlap,
    DocumentTextDirection? textDirection, DocumentTextAlignment? textAlign,
    int? rotation, Map<DocumentLocale,String>? translations,
    DocumentStrokePattern? linePattern, Map<DocumentSide,DocumentStrokePattern>? borderPatterns}) =>
    DocumentPortableElement(layout:layout??this.layout,grid:clearGrid?null:grid??this.grid,
      cell:clearCell?null:cell??this.cell,direction:clearDirection?null:direction??this.direction,
      order:clearOrder?null:order??this.order,allowOverlap:allowOverlap??this.allowOverlap,
      textDirection:textDirection??this.textDirection,textAlign:textAlign??this.textAlign,
      rotation:rotation??this.rotation,fontFamily:fontFamily,translations:translations??this.translations,
      linePattern:linePattern??this.linePattern,borderPatterns:borderPatterns??this.borderPatterns);

  /// An explicit empty translation is valid. Missing translation uses the
  /// authored base text, never the application language or another locale.
  String textFor(DocumentLocale locale, String baseText) =>
      translations[locale] ?? baseText;
}

/// Called only after the ordinary ID/parent/data graph is proven acyclic.
bool _validPortableTree(List<DocumentElement> elements,
    Map<int, DocumentElement> byId,
    bool Function(DocumentElement, String, String, String) fail) {
  bool range(double? value, double min, double max) =>
      value != null && value.isFinite && value >= min && value <= max;
  final grids = <int, DocumentGridSpec>{};
  final occupied = <int, Set<int>>{};
  final children = <int, List<DocumentElement>>{};
  var textUnits = 0;
  var slots = 0;
  for (final e in elements) {
    if (e.parentId != null) (children[e.parentId!] ??= []).add(e);
    textUnits += e.text.length;
    final p = e.portable;
    if (p == null) continue;
    bool bad(String field, String rule, String code) =>
        fail(e, '.portable$field', rule, code);
    final group = e.kind == DocumentElementKind.group;
    final text = e.kind == DocumentElementKind.text || e.kind == DocumentElementKind.field;
    if (!group) {
      if (p.layout != DocumentGroupLayout.flow) {
        return bad('.layout', 'container settings require group', 'portable.containerKind');
      }
      if (p.grid != null) return bad('.grid', 'grid requires group', 'portable.containerKind');
      if (p.direction != null) return bad('.direction', 'group only', 'portable.containerKind');
      if (p.order != null) return bad('.order', 'group only', 'portable.containerKind');
      if (p.allowOverlap) return bad('.allowOverlap', 'group only', 'portable.containerKind');
    }
    if (!documentIsFlowRegion(e.region) &&
        (p.cell != null || p.grid != null || p.layout != DocumentGroupLayout.flow)) {
      return bad('.layout', 'containers require a flow region', 'portable.region');
    }
    if ((p.layout == DocumentGroupLayout.grid) != (p.grid != null)) {
      return bad('.grid', 'grid required exactly for grid layout', 'portable.gridRequired');
    }
    if (p.allowOverlap && p.layout != DocumentGroupLayout.free) {
      return bad('.allowOverlap', 'free layout only', 'portable.overlapPolicy');
    }
    if (p.layout != DocumentGroupLayout.flow &&
        (e.flow != DocumentFlow.column || e.style.gapMm != 0 || e.data?.repeat == true)) {
      return bad('.layout', 'grid/free requires column flow, zero style gap and no repeat on this group',
          'portable.layoutConflict');
    }
    if (p.layout == DocumentGroupLayout.free && e.style.heightMode != DocumentHeightMode.fixed) {
      return fail(e, '.style.heightMode', 'free group requires fixed height', 'portable.freeGroup');
    }
    if (p.layout == DocumentGroupLayout.free && p.order == DocumentLayoutOrder.logical) {
      return bad('.order', 'free group uses physical order', 'portable.freeGroup');
    }
    if (!text) {
      if (p.textDirection != DocumentTextDirection.inherit) {
        return bad('.textDirection', 'text or field only', 'portable.textKind');
      }
      if (p.textAlign != DocumentTextAlignment.inherit) {
        return bad('.textAlign', 'text or field only', 'portable.textKind');
      }
      if (p.rotation != 0) return bad('.rotation', 'text or field only', 'portable.textKind');
      if (p.translations.isNotEmpty) return bad('.translations', 'literal text only', 'portable.textKind');
    }
    if (!DocumentWireLimits.rotations.contains(p.rotation)) {
      return bad('.rotation', '0, 90, 180, 270 degrees clockwise', 'portable.rotation');
    }
    if (p.fontFamily != 'Vazir') {
      return bad('.fontFamily', 'Vazir only', 'portable.font');
    }
    if (p.translations.isNotEmpty &&
        (e.kind != DocumentElementKind.text || e.textMode != DocumentTextMode.literal ||
         e.sampleTitle || e.data?.binding != null)) {
      return bad('.translations', 'authored literal text only, no generated sample title or binding',
          'portable.translationKind');
    }
    for (final t in p.translations.values) {
      if (t.length > DocumentWireLimits.textUnits || RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F]').hasMatch(t)) {
        return bad('.translations', 'max 2000 UTF-16 units per text; no control characters',
            'portable.translationRange');
      }
      textUnits += t.length;
    }
    if (p.linePattern != DocumentStrokePattern.solid && e.kind != DocumentElementKind.line) {
      return bad('.linePattern', 'line element only', 'portable.lineKind');
    }
    for (final side in p.borderPatterns.keys) {
      if (e.style.border.at(side) <= 0) {
        return bad('.borderPatterns.${side.name}', 'positive width on the corresponding physical border',
            'portable.borderWidth');
      }
    }
    final g = p.grid;
    if (g == null) continue;
    if (g.rows.isEmpty || g.rows.length > DocumentPortableLimits.maxRows) {
      return bad('.grid.rows', '1..24 tracks', 'portable.trackCount');
    }
    if (g.columns.isEmpty || g.columns.length > DocumentPortableLimits.maxColumns) {
      return bad('.grid.columns', '1..16 tracks', 'portable.trackCount');
    }
    for (final axis in ['rows', 'columns']) {
      final tracks = axis == 'rows' ? g.rows : g.columns;
      for (var i = 0; i < tracks.length; i++) {
        final track = tracks[i];
        final path = '.grid.$axis[$i]';
        switch (track.mode) {
          case DocumentTrackMode.fixed:
            if (!range(track.value, DocumentWireLimits.trackMin,DocumentWireLimits.trackMax)) {
              return bad('$path.mm', '1..297 mm', 'portable.trackRange');
            }
            break;
          case DocumentTrackMode.weight:
            if (!range(track.value, DocumentWireLimits.weightMin,DocumentWireLimits.weightMax)) {
              return bad('$path.weight', '0.1..100', 'portable.trackRange');
            }
            if (axis == 'rows' && e.style.heightMode != DocumentHeightMode.fixed) {
              return bad(path, 'weighted rows require fixed group height', 'portable.trackSizing');
            }
            break;
          case DocumentTrackMode.auto:
            if (track.value != null || axis == 'columns' ||
                e.style.heightMode == DocumentHeightMode.fixed) {
              return bad(path, 'auto rows only in minimum/auto height group', 'portable.trackSizing');
            }
            break;
        }
      }
    }
    if (!range(g.rowGapMm, DocumentWireLimits.gapMin,DocumentWireLimits.gapMax) || !range(g.columnGapMm, DocumentWireLimits.gapMin,DocumentWireLimits.gapMax)) {
      return bad('.grid', 'row/column gap 0..30 mm', 'portable.gapRange');
    }
    if (g.borderPolicy == DocumentBorderPolicy.collapse &&
        (g.rowGapMm != 0 || g.columnGapMm != 0)) {
      return bad('.grid.borderPolicy', 'collapsed borders require zero grid gaps', 'portable.collapseGap');
    }
    slots += g.slotCount;
    if (slots > DocumentPortableLimits.maxSlots) {
      return bad('.grid', 'max 512 source grid slots', 'portable.slotBudget');
    }
    grids[e.id] = g;
    occupied[e.id] = <int>{};
  }
  if (textUnits > DocumentPortableLimits.maxTextUnits && elements.isNotEmpty) {
    return fail(elements.last, '', 'max 65536 base and translated text units', 'portable.textBudget');
  }
  for (final e in elements) {
    final parent = byId[e.parentId];
    if (e.data?.repeat == true) {
      var ancestor = parent;
      while (ancestor != null) {
        if (ancestor.data?.repeat == true) {
          return fail(e, '.data.repeat', 'nested data repeats forbidden', 'portable.nestedRepeat');
        }
        ancestor = byId[ancestor.parentId];
      }
    }
    final grid = grids[e.parentId];
    final cell = e.portable?.cell;
    if (grid == null) {
      if (cell != null) {
        return fail(e, '.portable.cell', 'direct child of grid only', 'portable.cellParent');
      }
    } else {
      if (cell == null) {
        return fail(e, '.portable', 'grid child requires explicit cell', 'portable.cellRequired');
      }
      if (cell.row < 0 || cell.column < 0 || cell.rowSpan < 1 ||
          cell.colSpan < 1 || cell.row + cell.rowSpan > grid.rows.length ||
          cell.column + cell.colSpan > grid.columns.length) {
        return fail(e, '.portable.cell', 'zero-based origin and positive spans within grid tracks',
            'portable.cellBounds');
      }
      if (e.position != null || e.style.widthPercent != 100 || e.style.widthWeight != 1) {
        return fail(e, '.portable.cell', 'cell owns position/width; widthPercent 100 and widthWeight 1',
            'portable.cellConflict');
      }
      if (grid.borderPolicy == DocumentBorderPolicy.collapse &&
          (e.style.marginMm != 0 || e.style.radiusMm != 0)) {
        return fail(e, '.style', 'collapsed cell requires zero margin and radius', 'portable.collapseCell');
      }
      for (var row = cell.row; row < cell.row + cell.rowSpan; row++) {
        for (var col = cell.column; col < cell.column + cell.colSpan; col++) {
          if (!occupied[parent!.id]!.add(row * grid.columns.length + col)) {
            return fail(e, '.portable.cell', 'grid spans may not overlap', 'portable.cellOverlap');
          }
        }
      }
    }
    final free = parent?.portable?.layout == DocumentGroupLayout.free;
    if (free && (e.position == null || e.style.heightMode != DocumentHeightMode.fixed ||
        e.style.marginMm != 0 || e.style.widthWeight != 1 || e.data?.repeat == true)) {
      return fail(e, '.position', 'free child requires position, fixed height, zero margin, weight 1 and no repeat',
          'portable.freeChild');
    }
  }

  // Data repeat remains the existing v3 sample-row contract. V4 additionally
  // reserves the full supported 20-row projection; do not silently truncate.
  var projectedNodes = elements.length;
  var projectedSlots = slots;
  for (final e in elements.where((e) => e.data?.repeat == true)) {
    var count = 0;
    var innerSlots = 0;
    void walk(int id) {
      for (final c in children[id] ?? const <DocumentElement>[]) {
        count++;
        innerSlots += grids[c.id]?.slotCount ?? 0;
        walk(c.id);
      }
    }
    walk(e.id);
    projectedNodes += (DocumentDataRegistry.maxRows - 1) * count;
    projectedSlots += (DocumentDataRegistry.maxRows - 1) * innerSlots;
    if (projectedNodes > DocumentPortableLimits.maxProjectedNodes ||
        projectedSlots > DocumentPortableLimits.maxProjectedSlots) {
      return fail(e, '.data.repeat', 'max 256 projected nodes and 512 projected slots at 20 rows',
          'portable.repeatBudget');
    }
  }
  return true;
}
