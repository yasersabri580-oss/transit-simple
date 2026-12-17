part of 'document_layout_codec.dart';

const _portableSettingsKeys = {
  'locale',
  'direction',
  'order',
  'allowRootOverlap',
};
const _portableElementKeys = {
  'layout',
  'grid',
  'cell',
  'direction',
  'order',
  'allowOverlap',
  'textDirection',
  'textAlign',
  'rotation',
  'fontFamily',
  'translations',
  'linePattern',
  'borderPatterns',
};
const _portableTrackKeys = {'mode', 'mm', 'weight'};
const _portableGridKeys = {
  'rows',
  'columns',
  'rowGapMm',
  'columnGapMm',
  'borderPolicy',
};
const _portableCellKeys = {'row', 'column', 'rowSpan', 'colSpan'};

// Internal extensions of the single existing codec. All lexical, legacy
// style, graph, asset and typed-data checks still pass through that codec.
String _encodePortable(DocumentLayoutDraft draft, {bool allowRichText = false}) {
  DocumentImportException? failure;
  if (!DocumentLayoutTree.valid(
        draft.elements,
        portable: true,
        universalPaper: draft.usesUniversalPaper,
        onInvalid: (id, path, rule) {
          final index = draft.elements.indexWhere((e) => e.id == id);
          failure = DocumentImportException(
            DocumentImportIssue.structure,
            path: index < 0 ? '.elements' : '.elements[$index]$path',
            elementId: id,
            rule: rule,
          );
        },
        onPortableInvalid: (id, path, rule, code) {
          final index = draft.elements.indexWhere((e) => e.id == id);
          failure = DocumentImportException(
            DocumentImportIssue.structure,
            path: index < 0 ? '.elements' : '.elements[$index]$path',
            elementId: id,
            rule: rule,
            stableCode: code,
          );
        },
      ) ||
      draft.regions.values.any(
        (r) =>
            r.style.usesV2 ||
            !DocumentLayoutTree.validStyle(r.style) ||
            !r.extentMm.isFinite ||
            r.extentMm < DocumentWireLimits.regionMin ||
            r.extentMm > DocumentWireLimits.regionMax,
      )) {
    throw failure ??
        const DocumentImportException(
          DocumentImportIssue.structure,
          path: '.elements',
        );
  }
  final result = const JsonEncoder.withIndent('  ').convert(
    DocumentLayoutCodec._draftMap(
      draft,
      draft.usesUniversalPaper
          ? DocumentLayoutCodec.universalPaperVersion
          : DocumentLayoutCodec.portableVersion,
    ),
  );
  DocumentLayoutCodec.decode(
    result,
    availableAssets: draft.assets,
    allowPortable: true,
    allowUniversalPaper: draft.usesUniversalPaper,
    allowRichText: allowRichText,
  );
  return result;
}

String _localeKey(DocumentLocale locale) => switch (locale) {
  DocumentLocale.faAf => 'fa-AF',
  DocumentLocale.psAf => 'ps-AF',
  DocumentLocale.en => 'en',
};
DocumentLocale _parseLocale(Object? raw) {
  for (final locale in DocumentLocale.values) {
    if (_localeKey(locale) == raw) return locale;
  }
  throw const DocumentImportException(
    DocumentImportIssue.invalidValue,
    rule: 'fa-AF, ps-AF, en',
    stableCode: 'portable.locale',
  );
}

String _patternKey(DocumentStrokePattern pattern) =>
    pattern == DocumentStrokePattern.doubleLine ? 'double' : pattern.name;
DocumentStrokePattern _parsePattern(Object? raw) {
  for (final p in DocumentStrokePattern.values) {
    if (_patternKey(p) == raw) return p;
  }
  throw const DocumentImportException(
    DocumentImportIssue.invalidValue,
    rule: 'solid, dashed, dotted, double',
    stableCode: 'portable.strokePattern',
  );
}

Map<String, Object?> _portableSettingsMap(DocumentPortableSettings p) => {
  'locale': _localeKey(p.locale),
  'direction': p.direction.name,
  'order': p.order.name,
  'allowRootOverlap': p.allowRootOverlap,
};

DocumentPortableSettings _parsePortableSettings(Object? raw) {
  final m = DocumentLayoutCodec._object(raw, _portableSettingsKeys);
  return DocumentPortableSettings(
    locale: DocumentLayoutCodec._at('.locale', () => _parseLocale(m['locale'])),
    direction: DocumentLayoutCodec._at(
      '.direction',
      () => DocumentLayoutCodec._enum(DocumentDirection.values, m['direction']),
    ),
    order: DocumentLayoutCodec._optional(
      m,
      'order',
      DocumentLayoutOrder.physical,
      (v) => DocumentLayoutCodec._enum(DocumentLayoutOrder.values, v),
    ),
    allowRootOverlap: DocumentLayoutCodec._optional(
      m,
      'allowRootOverlap',
      false,
      DocumentLayoutCodec._bool,
    ),
  );
}

Map<String, Object?> _trackMap(DocumentGridTrack t) => {
  'mode': t.mode.name,
  if (t.mode == DocumentTrackMode.fixed) 'mm': t.value,
  if (t.mode == DocumentTrackMode.weight) 'weight': t.value,
};
DocumentGridTrack _parseTrack(Object? raw) {
  final m = DocumentLayoutCodec._object(raw, _portableTrackKeys);
  final mode = DocumentLayoutCodec._at(
    '.mode',
    () => DocumentLayoutCodec._enum(DocumentTrackMode.values, m['mode']),
  );
  switch (mode) {
    case DocumentTrackMode.fixed:
      if (m.containsKey('weight')) {
        throw const DocumentImportException(
          DocumentImportIssue.invalidValue,
          path: '.weight',
          rule: 'fixed track uses mm only',
          stableCode: 'portable.trackShape',
        );
      }
      return DocumentGridTrack.fixed(
        DocumentLayoutCodec._at(
          '.mm',
          () => DocumentLayoutCodec._number(
            m['mm'],
            DocumentWireLimits.trackMin,
            DocumentWireLimits.trackMax,
          ),
        ),
      );
    case DocumentTrackMode.weight:
      if (m.containsKey('mm')) {
        throw const DocumentImportException(
          DocumentImportIssue.invalidValue,
          path: '.mm',
          rule: 'weighted track uses weight only',
          stableCode: 'portable.trackShape',
        );
      }
      return DocumentGridTrack.weight(
        DocumentLayoutCodec._at(
          '.weight',
          () => DocumentLayoutCodec._number(
            m['weight'],
            DocumentWireLimits.weightMin,
            DocumentWireLimits.weightMax,
          ),
        ),
      );
    case DocumentTrackMode.auto:
      if (m.containsKey('mm') || m.containsKey('weight')) {
        throw const DocumentImportException(
          DocumentImportIssue.invalidValue,
          rule: 'auto track has no numeric value',
          stableCode: 'portable.trackShape',
        );
      }
      return const DocumentGridTrack.auto();
  }
}

Map<String, Object?> _gridMap(DocumentGridSpec g) => {
  'rows': [for (final t in g.rows) _trackMap(t)],
  'columns': [for (final t in g.columns) _trackMap(t)],
  'rowGapMm': g.rowGapMm,
  'columnGapMm': g.columnGapMm,
  'borderPolicy': g.borderPolicy.name,
};
DocumentGridSpec _parseGrid(Object? raw) {
  final m = DocumentLayoutCodec._object(raw, _portableGridKeys);
  List<DocumentGridTrack> tracks(String key, int limit) =>
      DocumentLayoutCodec._at('.$key', () {
        final v = m[key];
        if (v is! List || v.isEmpty || v.length > limit) {
          throw DocumentImportException(
            DocumentImportIssue.invalidValue,
            rule: '1..$limit tracks',
            stableCode: 'portable.trackCount',
          );
        }
        return [
          for (var i = 0; i < v.length; i++)
            DocumentLayoutCodec._at('[$i]', () => _parseTrack(v[i])),
        ];
      });
  return DocumentGridSpec(
    rows: tracks('rows', DocumentPortableLimits.maxRows),
    columns: tracks('columns', DocumentPortableLimits.maxColumns),
    rowGapMm: DocumentLayoutCodec._optional(
      m,
      'rowGapMm',
      0.0,
      (v) => DocumentLayoutCodec._number(
        v,
        DocumentWireLimits.gapMin,
        DocumentWireLimits.gapMax,
      ),
    ),
    columnGapMm: DocumentLayoutCodec._optional(
      m,
      'columnGapMm',
      0.0,
      (v) => DocumentLayoutCodec._number(
        v,
        DocumentWireLimits.gapMin,
        DocumentWireLimits.gapMax,
      ),
    ),
    borderPolicy: DocumentLayoutCodec._optional(
      m,
      'borderPolicy',
      DocumentBorderPolicy.separate,
      (v) => DocumentLayoutCodec._enum(DocumentBorderPolicy.values, v),
    ),
  );
}

Map<String, Object?> _portableElementMap(DocumentPortableElement p) => {
  if (p.layout != DocumentGroupLayout.flow) 'layout': p.layout.name,
  if (p.grid != null) 'grid': _gridMap(p.grid!),
  if (p.cell != null)
    'cell': {
      'row': p.cell!.row,
      'column': p.cell!.column,
      'rowSpan': p.cell!.rowSpan,
      'colSpan': p.cell!.colSpan,
    },
  if (p.direction != null) 'direction': p.direction!.name,
  if (p.order != null) 'order': p.order!.name,
  if (p.allowOverlap) 'allowOverlap': true,
  if (p.textDirection != DocumentTextDirection.inherit)
    'textDirection': p.textDirection.name,
  if (p.textAlign != DocumentTextAlignment.inherit)
    'textAlign': p.textAlign.name,
  if (p.rotation != 0) 'rotation': p.rotation,
  if (p.fontFamily != 'Vazir') 'fontFamily': p.fontFamily,
  if (p.translations.isNotEmpty)
    'translations': {
      for (final l in DocumentLocale.values)
        if (p.translations.containsKey(l)) _localeKey(l): p.translations[l],
    },
  if (p.linePattern != DocumentStrokePattern.solid)
    'linePattern': _patternKey(p.linePattern),
  if (p.borderPatterns.isNotEmpty)
    'borderPatterns': {
      for (final side in DocumentSide.values)
        if (p.borderPatterns.containsKey(side))
          side.name: _patternKey(p.borderPatterns[side]!),
    },
};

DocumentPortableElement _parsePortableElement(Object? raw) {
  final m = DocumentLayoutCodec._object(raw, _portableElementKeys);
  final cell = m.containsKey('cell')
      ? DocumentLayoutCodec._at('.cell', () {
          final c = DocumentLayoutCodec._object(m['cell'], _portableCellKeys);
          return DocumentGridCell(
            row: DocumentLayoutCodec._at(
              '.row',
              () => DocumentLayoutCodec._integer(
                c['row'],
                0,
                DocumentPortableLimits.maxRows - 1,
              ),
            ),
            column: DocumentLayoutCodec._at(
              '.column',
              () => DocumentLayoutCodec._integer(
                c['column'],
                0,
                DocumentPortableLimits.maxColumns - 1,
              ),
            ),
            rowSpan: DocumentLayoutCodec._optional(
              c,
              'rowSpan',
              1,
              (v) => DocumentLayoutCodec._integer(
                v,
                1,
                DocumentPortableLimits.maxRows,
              ),
            ),
            colSpan: DocumentLayoutCodec._optional(
              c,
              'colSpan',
              1,
              (v) => DocumentLayoutCodec._integer(
                v,
                1,
                DocumentPortableLimits.maxColumns,
              ),
            ),
          );
        })
      : null;
  return DocumentPortableElement(
    layout: DocumentLayoutCodec._optional(
      m,
      'layout',
      DocumentGroupLayout.flow,
      (v) => DocumentLayoutCodec._enum(DocumentGroupLayout.values, v),
    ),
    grid: m.containsKey('grid')
        ? DocumentLayoutCodec._at('.grid', () => _parseGrid(m['grid']))
        : null,
    cell: cell,
    direction: m.containsKey('direction')
        ? DocumentLayoutCodec._at(
            '.direction',
            () => DocumentLayoutCodec._enum(
              DocumentDirection.values,
              m['direction'],
            ),
          )
        : null,
    order: m.containsKey('order')
        ? DocumentLayoutCodec._at(
            '.order',
            () => DocumentLayoutCodec._enum(
              DocumentLayoutOrder.values,
              m['order'],
            ),
          )
        : null,
    allowOverlap: DocumentLayoutCodec._optional(
      m,
      'allowOverlap',
      false,
      DocumentLayoutCodec._bool,
    ),
    textDirection: DocumentLayoutCodec._optional(
      m,
      'textDirection',
      DocumentTextDirection.inherit,
      (v) => DocumentLayoutCodec._enum(DocumentTextDirection.values, v),
    ),
    textAlign: DocumentLayoutCodec._optional(
      m,
      'textAlign',
      DocumentTextAlignment.inherit,
      (v) => DocumentLayoutCodec._enum(DocumentTextAlignment.values, v),
    ),
    rotation: DocumentLayoutCodec._optional(m, 'rotation', 0, (v) {
      if (v is! int || !DocumentWireLimits.rotations.contains(v)) {
        throw const DocumentImportException(
          DocumentImportIssue.invalidValue,
          rule: '0, 90, 180, 270 degrees clockwise',
          stableCode: 'portable.rotation',
        );
      }
      return v;
    }),
    fontFamily: DocumentLayoutCodec._optional(m, 'fontFamily', 'Vazir', (v) {
      if (v != 'Vazir') {
        throw const DocumentImportException(
          DocumentImportIssue.invalidValue,
          rule: 'Vazir only',
          stableCode: 'portable.font',
        );
      }
      return 'Vazir';
    }),
    translations: DocumentLayoutCodec._optional(
      m,
      'translations',
      <DocumentLocale, String>{},
      (v) {
        final t = DocumentLayoutCodec._object(
          v,
          DocumentLocale.values.map(_localeKey).toSet(),
        );
        return {
          for (final l in DocumentLocale.values)
            if (t.containsKey(_localeKey(l)))
              l: DocumentLayoutCodec._at(
                '.${_localeKey(l)}',
                () => DocumentLayoutCodec._string(
                  t[_localeKey(l)],
                  DocumentWireLimits.textUnits,
                ),
              ),
        };
      },
    ),
    linePattern: DocumentLayoutCodec._optional(
      m,
      'linePattern',
      DocumentStrokePattern.solid,
      _parsePattern,
    ),
    borderPatterns: DocumentLayoutCodec._optional(
      m,
      'borderPatterns',
      <DocumentSide, DocumentStrokePattern>{},
      (v) {
        final b = DocumentLayoutCodec._object(
          v,
          DocumentSide.values.map((s) => s.name).toSet(),
        );
        return {
          for (final side in DocumentSide.values)
            if (b.containsKey(side.name))
              side: DocumentLayoutCodec._at(
                '.${side.name}',
                () => _parsePattern(b[side.name]),
              ),
        };
      },
    ),
  );
}
