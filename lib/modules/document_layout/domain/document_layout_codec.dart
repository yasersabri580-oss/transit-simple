import 'dart:convert';

import 'document_layout.dart';

part 'document_portable_codec.dart';
part 'document_paper_codec.dart';

enum DocumentImportIssue {
  malformed,
  tooLarge,
  version,
  unknownField,
  invalidValue,
  structure,
  missingAsset,
}

class DocumentImportException implements Exception {
  const DocumentImportException(
    this.issue, {
    this.path = '',
    this.elementId,
    this.rule,
    this.stableCode,
    this.allowedMin,
    this.allowedMax,
  });
  final DocumentImportIssue issue;

  /// Only schema-owned segments, never imported property names or values.
  final String path;
  final int? elementId;
  final String? rule;
  final String? stableCode;
  final num? allowedMin, allowedMax;
  String get code => stableCode ?? issue.name;
  String get jsonPath => String.fromCharCode(36) + path;
  DocumentImportException at(String prefix, {int? id}) =>
      DocumentImportException(
        issue,
        path: prefix + path,
        elementId: id ?? elementId,
        rule: rule,
        stableCode: stableCode,
        allowedMin: allowedMin,
        allowedMax: allowedMax,
      );
}

/// Portable, reference-only v1/v2/v3 layout. No IO, Flutter types, tenant IDs, URLs,
/// asset bytes, calculations or executable expressions are part of this schema.
abstract final class DocumentLayoutCodec {
  // Highest version advertised by the existing renderer and AI prompt.
  static const version = 3;
  static const portableVersion = 4;
  static const universalPaperVersion = 5;
  static const geometryVersion = 2;
  static const legacyVersion = 1;
  static const maxJsonLength = 512 * 1024;
  static const maxJsonDepth = 12;
  static const maxElements = DocumentLayoutTree.maxNodes;

  // The decoder and prompt consume the very same wire-key sets.
  static Set<String> _rootKeys(bool isPortable) => {
    'schemaVersion',
    'paper',
    'orientation',
    'headerRepeat',
    'footerRepeat',
    'regions',
    'elements',
    if (isPortable) 'portable',
  };
  static Set<String> _elementKeys(int schema) => {
    'id',
    'kind',
    'region',
    'parentId',
    'position',
    'style',
    'text',
    'sampleTitle',
    'textMode',
    'field',
    'imageSource',
    'imageFit',
    'assetId',
    'flow',
    'columns',
    'columnWeights',
    'columnTitles',
    'headerColor',
    'stripeColor',
    'striped',
    'grid',
    'repeatTableHeader',
    if (schema >= version) 'data',
    if (schema >= portableVersion) 'portable',
    if (schema == universalPaperVersion) 'textRuns',
  };
  static Set<String> _styleKeys(bool v2) => {
    'ink',
    'fill',
    'borderColor',
    'border',
    'fontPt',
    'bold',
    'italic',
    'alignment',
    'paddingMm',
    'marginMm',
    'heightMm',
    'widthPercent',
    'opacity',
    if (v2) ...{
      'heightMode',
      'widthWeight',
      'gapMm',
      'radiusMm',
      'crossAlignment',
    },
  };
  static const _regionKeys = {'extentMm', 'style'};
  static const _positionKeys = {'xMm', 'yMm'};
  static const _borderKeys = {'top', 'right', 'bottom', 'left'};

  /// The prompt consumes the same canonical paper object as the encoder.
  static Map<String, Object?> universalPaperMap(DocumentPaperSpec spec) =>
      _paperSpecMap(spec);
  static Map<String, Set<String>> authoringKeys(int schema, {bool includeRichText = false}) {
    if (![
      legacyVersion,
      geometryVersion,
      version,
      portableVersion,
      universalPaperVersion,
    ].contains(schema)) {
      throw ArgumentError('Unsupported schema');
    }
    return Map.unmodifiable(<String, Set<String>>{
      'root': Set.unmodifiable(_rootKeys(schema >= portableVersion)),
      if (schema == universalPaperVersion) ...{
        'root.paper': _paperSpecKeys,
        'paper.insets': _paperInsetKeys,
      },
      'element': Set.unmodifiable(_elementKeys(schema)..removeWhere(
        (key) => key == 'textRuns' && !includeRichText,
      )),
      if (schema == universalPaperVersion && includeRichText)
        'element.textRuns': DocumentTextRun.wireKeys,
      if (schema == universalPaperVersion && includeRichText)
        'element.textRuns.rules': DocumentStyleRule.wireKeys,
      'element.style': Set.unmodifiable(_styleKeys(schema >= geometryVersion)),
      'region': _regionKeys,
      'region.style': Set.unmodifiable(_styleKeys(false)),
      'position': _positionKeys,
      'border': _borderKeys,
      if (schema >= version) ...{
        'data': DocumentDataSpec.wireKeys,
        'data.column': Set.unmodifiable(DocumentDataColumn.wireKeys.where((key)=>(key!='textRuns' || (schema==universalPaperVersion && includeRichText)) && (key!='choiceSymbols' || schema==universalPaperVersion))),
        if(schema==universalPaperVersion && includeRichText) 'data.column.textRuns': DocumentTextRun.wireKeys,
        if(schema==universalPaperVersion && includeRichText) 'data.column.textRuns.rules': DocumentStyleRule.wireKeys,
        'data.appearance': DocumentCellStyle.wireKeys,
        'data.rule': schema == universalPaperVersion
            ? DocumentStyleRule.wireKeys
            : Set.unmodifiable(
                {...DocumentStyleRule.wireKeys}
                  ..removeAll({'precision', 'conditionBinding', 'conditionRowBinding'}),
              ),
      },
      if (schema >= portableVersion) ...{
        'root.portable': _portableSettingsKeys,
        'element.portable': _portableElementKeys,
        'portable.grid': _portableGridKeys,
        'portable.track': _portableTrackKeys,
        'portable.cell': _portableCellKeys,
      },
    });
  }

  /// Preserve canonical v1 for legacy-only documents. Never flatten v2.
  static bool requiresV2(DocumentLayoutDraft draft) => draft.elements.any(
    (e) =>
        e.style.usesV2 ||
        (e.parentId != null &&
            (e.kind == DocumentElementKind.group ||
                e.kind == DocumentElementKind.table)),
  );

  static bool requiresV3(DocumentLayoutDraft draft) =>
      draft.elements.any((e) => e.data != null);
  static String encodeV2(DocumentLayoutDraft draft) {
    if (draft.portable != null || requiresV3(draft)) {
      _fail(DocumentImportIssue.version);
    }
    return encode(draft);
  }

  static String encodeV1(DocumentLayoutDraft draft) {
    if (draft.portable != null || requiresV2(draft) || requiresV3(draft)) {
      _fail(DocumentImportIssue.version);
    }
    return encode(draft);
  }

  /// Explicit opt-in migration: no locale guessed from the application and
  /// no IDs, data, source ordering, or draft-local assets dropped.
  static DocumentLayoutDraft upgradeToPortable(
    DocumentLayoutDraft draft,
    DocumentPortableSettings settings,
  ) {
    if (draft.portable != null) {
      throw const DocumentImportException(
        DocumentImportIssue.version,
        path: '.schemaVersion',
        rule: 'already v4',
        stableCode: 'portable.alreadyV4',
      );
    }
    encode(draft);
    final upgraded = draft.copyWith(portable: settings);
    encode(upgraded);
    return upgraded;
  }

  /// Unlike the historical minimal-version encoder, this API preserves the
  /// explicitly requested version. V4 is never exported as a legacy version.
  static String encodeAtVersion(DocumentLayoutDraft draft, int schema, {bool allowRichText = false}) {
    if (schema == universalPaperVersion && draft.usesUniversalPaper) {
      return encode(draft, allowRichText: allowRichText);
    }
    if (schema == portableVersion &&
        draft.portable != null &&
        !draft.usesUniversalPaper) {
      return encode(draft);
    }
    if (draft.portable != null ||
        ![legacyVersion, geometryVersion, version].contains(schema) ||
        (schema < version && requiresV3(draft)) ||
        (schema < geometryVersion && requiresV2(draft))) {
      throw const DocumentImportException(
        DocumentImportIssue.version,
        path: '.schemaVersion',
        rule: 'explicit compatible version; no implicit migration',
        stableCode: 'portable.incompatibleExport',
      );
    }
    encode(draft);
    final result = const JsonEncoder.withIndent(
      '  ',
    ).convert(_draftMap(draft, schema));
    decode(result, availableAssets: draft.assets);
    return result;
  }

  static String encode(DocumentLayoutDraft draft, {bool allowRichText = false}) {
    if (draft.elements.any(documentElementHasRichText) &&
        (!allowRichText || !draft.usesUniversalPaper)) {
      _fail(DocumentImportIssue.version, 'V5 rich text not enabled',
          'richText.notEnabled');
    }
    if (draft.portable != null) {
      return _encodePortable(draft, allowRichText: allowRichText);
    }
    if (!DocumentLayoutTree.valid(draft.elements) ||
        draft.regions.values.any((r) => r.style.usesV2)) {
      _fail(DocumentImportIssue.structure);
    }
    final json = const JsonEncoder.withIndent('  ').convert(
      _draftMap(
        draft,
        requiresV3(draft)
            ? version
            : requiresV2(draft)
            ? geometryVersion
            : legacyVersion,
      ),
    );
    // Never export something the same contract cannot import.
    decode(json, availableAssets: draft.assets);
    return json;
  }

  /// Local comparison projection using the same canonical field mapping.
  /// Normalize legacy style defaults to V3 for comparison only; never export,
  /// accept or migrate a schema through this projection.
  static Map<String, Object?> importComparisonMap(DocumentLayoutDraft draft) =>
      _draftMap(
        draft,
        draft.usesUniversalPaper
            ? universalPaperVersion
            : draft.portable != null
            ? portableVersion
            : version,
      );

  static Map<String, Object?> _draftMap(DocumentLayoutDraft d, int schema) => {
    'schemaVersion': schema,
    if (schema >= portableVersion)
      'portable': _portableSettingsMap(d.portable!),
    'paper': schema == universalPaperVersion
        ? _paperSpecMap(d.paperSpec)
        : d.paper.name,
    'orientation': d.orientation.name,
    'headerRepeat': d.headerRepeat.name,
    'footerRepeat': d.footerRepeat.name,
    'regions': {
      for (final region in DocumentRegion.values)
        if (d.regions.containsKey(region))
          region.name: {
            'extentMm': d.regions[region]!.extentMm,
            'style': _styleMap(d.regions[region]!.style),
          },
    },
    'elements': [for (final e in d.elements) _elementMap(e, schema)],
  };

  static Map<String, Object?> _styleMap(DocumentStyle s, {bool v2 = false}) => {
    'ink': s.ink,
    'fill': s.fill,
    'borderColor': s.borderColor,
    'border': {
      for (final side in DocumentSide.values) side.name: s.border.at(side),
    },
    'fontPt': s.fontPt,
    'bold': s.bold,
    'italic': s.italic,
    'alignment': s.alignment.name,
    'paddingMm': s.paddingMm,
    'marginMm': s.marginMm,
    'heightMm': s.heightMm,
    'widthPercent': s.widthPercent,
    'opacity': s.opacity,
    if (v2) ...{
      'heightMode': s.heightMode.name,
      'widthWeight': s.widthWeight,
      'gapMm': s.gapMm,
      'radiusMm': s.radiusMm,
      'crossAlignment': s.crossAlignment.name,
    },
  };

  static Map<String, Object?> _elementMap(DocumentElement e, int schema) => {
    'id': e.id,
    'kind': e.kind.name,
    'region': e.region.name,
    'parentId': e.parentId,
    'position': e.position == null
        ? null
        : {'xMm': e.position!.xMm, 'yMm': e.position!.yMm},
    'style': _styleMap(e.style, v2: schema >= geometryVersion),
    if (e.data != null) 'data': e.data!.toJson(),
    if (schema >= portableVersion && e.portable != null)
      'portable': _portableElementMap(e.portable!),
    'text': e.text,
    if (schema == universalPaperVersion && e.textRuns.isNotEmpty)
      'textRuns': [for (final run in e.textRuns) run.toJson()],
    'sampleTitle': e.sampleTitle,
    'textMode': e.textMode.name,
    'field': e.field.name,
    'imageSource': e.imageSource.name,
    'imageFit': e.imageFit.name,
    'assetId': e.assetId,
    'flow': e.flow.name,
    'columns': [for (final c in e.columns) c.name],
    'columnWeights': {
      for (final c in DocumentColumn.values)
        if (e.columnWeights.containsKey(c)) c.name: e.columnWeights[c],
    },
    'columnTitles': {
      for (final c in DocumentColumn.values)
        if (e.columnTitles.containsKey(c)) c.name: e.columnTitles[c],
    },
    'headerColor': e.headerColor,
    'stripeColor': e.stripeColor,
    'striped': e.striped,
    'grid': e.grid,
    'repeatTableHeader': e.repeatTableHeader,
  };

  static DocumentLayoutDraft decode(
    String source, {
    Map<String, DocumentDraftAsset> availableAssets = const {},
    bool allowPortable = false,
    bool allowUniversalPaper = false,
    bool allowRichText = false,
  }) {
    if (source.length > maxJsonLength) {
      throw const DocumentImportException(
        DocumentImportIssue.tooLarge,
        rule: 'max 524288 UTF-16 units',
        stableCode: 'syntax.inputLimit',
        allowedMax: maxJsonLength,
      );
    }
    // jsonDecode alone silently accepts duplicate object keys and can recurse on
    // adversarial input. Preflight before parsing; never log imported contents.
    _preflight(source);
    final Object? decoded;
    try {
      decoded = jsonDecode(source);
    } on FormatException {
      _fail(DocumentImportIssue.malformed);
    }
    final rawSchema = decoded is Map<String, dynamic>
        ? decoded['schemaVersion']
        : null;
    final isUniversal = rawSchema is int && rawSchema == universalPaperVersion;
    final isPortable =
        rawSchema is int && (rawSchema == portableVersion || isUniversal);
    if (isUniversal && !allowUniversalPaper) {
      throw const DocumentImportException(
        DocumentImportIssue.version,
        path: '.schemaVersion',
        rule: 'universal paper is experimental',
        stableCode: 'paper.notEnabled',
      );
    }
    if (isPortable && !allowPortable) {
      throw const DocumentImportException(
        DocumentImportIssue.version,
        path: '.schemaVersion',
        rule: 'v4 structure only; not enabled in editor or AI',
        stableCode: 'portable.notEnabled',
      );
    }
    final root = _object(decoded, _rootKeys(isPortable));
    final schema = root['schemaVersion'];
    if (schema is! int ||
        ![
          legacyVersion,
          geometryVersion,
          version,
          portableVersion,
          universalPaperVersion,
        ].contains(schema)) {
      throw DocumentImportException(
        DocumentImportIssue.version,
        path: '.schemaVersion',
        rule: allowPortable
            ? (allowUniversalPaper ? '1, 2, 3, 4, 5' : '1, 2, 3, 4')
            : '1, 2, 3',
        stableCode: 'schema.unsupportedVersion',
      );
    }
    final settings = isPortable
        ? _at('.portable', () => _parsePortableSettings(root['portable']))
        : null;
    final v2 = schema >= geometryVersion;
    final spec = isUniversal
        ? _at('.paper', () => _parsePaperSpec(root['paper']))
        : null;
    final paper =
        spec?.preset ??
        _at('.paper', () => _enum(DocumentPaper.legacyValues, root['paper']));
    final orientation = _at(
      '.orientation',
      () => _enum(DocumentOrientation.values, root['orientation']),
    );
    final DocumentLayoutDraft defaults;
    try {
      defaults = DocumentLayoutDraft(
        paper: paper,
        paperSpec: spec,
        orientation: orientation,
        portable: settings,
      );
    } on ArgumentError {
      throw const DocumentImportException(
        DocumentImportIssue.invalidValue,
        path: '.orientation',
        rule: 'invalid paper orientation or content area',
        stableCode: 'paper.orientation',
      );
    }
    final headerRepeat = _optional(
      root,
      'headerRepeat',
      DocumentRepeat.everyPage,
      (v) => _enum(DocumentRepeat.values, v),
    );
    final footerRepeat = _optional(
      root,
      'footerRepeat',
      DocumentRepeat.everyPage,
      (v) => _enum(DocumentRepeat.values, v),
    );
    final regionMap = _optional(
      root,
      'regions',
      <String, dynamic>{},
      (v) => _object(v, DocumentRegion.values.map((r) => r.name).toSet()),
    );
    final regions = <DocumentRegion, DocumentRegionStyle>{};
    for (final region in DocumentRegion.values) {
      if (!regionMap.containsKey(region.name)) continue;
      regions[region] = _at('.regions.${region.name}', () {
        final m = _object(regionMap[region.name], _regionKeys);
        final fallback = defaults.regionStyle(region);
        return DocumentRegionStyle(
          extentMm: _optional(
            m,
            'extentMm',
            fallback.extentMm,
            (v) => _number(
              v,
              DocumentWireLimits.regionMin,
              DocumentWireLimits.regionMax,
            ),
          ),
          style: _optional(
            m,
            'style',
            fallback.style,
            (v) => _style(v, fallback.style),
          ),
        );
      });
    }
    final rawElements = root['elements'];
    if (rawElements is! List) {
      throw const DocumentImportException(
        DocumentImportIssue.invalidValue,
        path: '.elements',
        rule: 'array',
        stableCode: 'schema.invalidType',
      );
    }
    final limit = isPortable ? DocumentPortableLimits.maxNodes : maxElements;
    if (rawElements.length > limit) {
      throw DocumentImportException(
        DocumentImportIssue.tooLarge,
        path: '.elements',
        rule: 'max $limit elements',
        stableCode: 'structure.elementLimit',
        allowedMax: limit,
      );
    }
    final elements = <DocumentElement>[
      for (var i = 0; i < rawElements.length; i++)
        _elementAt(rawElements[i], schema, i),
    ];
    if (!allowRichText || schema!=universalPaperVersion) {
      final i = elements.indexWhere(documentElementHasRichText);
      if (i >= 0) {
        throw DocumentImportException(
          DocumentImportIssue.version,
          path: elements[i].textRuns.isNotEmpty ? '.elements[$i].textRuns' : '.elements[$i].data.columns',
          elementId: elements[i].id,
          rule: 'rich text not enabled',
          stableCode: 'richText.notEnabled',
        );
      }
    }
    final seenIds = <int>{};
    for (var i = 0; i < elements.length; i++) {
      if (!seenIds.add(elements[i].id)) {
        throw DocumentImportException(
          DocumentImportIssue.structure,
          path: '.elements[$i].id',
          elementId: elements[i].id,
          rule: 'unique element ID',
          stableCode: 'structure.duplicateId',
        );
      }
    }
    DocumentImportException? structural;
    if (!DocumentLayoutTree.valid(
      elements,
      portable: isPortable,
      universalPaper: isUniversal,
      onInvalid: (id, property, rule) {
        final i = elements.indexWhere((e) => e.id == id);
        structural = DocumentImportException(
          DocumentImportIssue.structure,
          path: i < 0 ? '.elements' : '.elements[$i]$property',
          elementId: i < 0 ? null : id,
          rule: rule,
        );
      },
      onPortableInvalid: (id, property, rule, code) {
        final i = elements.indexWhere((e) => e.id == id);
        structural = DocumentImportException(
          DocumentImportIssue.structure,
          path: i < 0 ? '.elements' : '.elements[$i]$property',
          elementId: i < 0 ? null : id,
          rule: rule,
          stableCode: code,
        );
      },
    )) {
      throw structural ??
          const DocumentImportException(
            DocumentImportIssue.structure,
            path: '.elements',
          );
    }
    final byId = {for (final e in elements) e.id: e};
    if (byId.length != elements.length) _fail(DocumentImportIssue.structure);
    final assets = <String, DocumentDraftAsset>{};
    var assetBytes = 0;
    for (var i = 0; i < elements.length; i++) {
      final e = elements[i];
      _at('.elements[$i]', () {
        if (!v2 && e.parentId != null) {
          final parent = byId[e.parentId];
          if (parent == null ||
              parent.id == e.id ||
              parent.kind != DocumentElementKind.group ||
              parent.parentId != null ||
              parent.region != e.region ||
              e.kind == DocumentElementKind.group ||
              e.kind == DocumentElementKind.table ||
              e.position != null) {
            throw const DocumentImportException(
              DocumentImportIssue.structure,
              path: '.parentId',
              rule:
                  'v1: one group level, no nested group/table or positioned child',
            );
          }
        }
        if (e.position != null && !documentIsFlowRegion(e.region)) {
          throw const DocumentImportException(
            DocumentImportIssue.structure,
            path: '.position',
            rule: 'flow region only',
          );
        }
        if (e.assetId != null) {
          _at('.assetId', () {
            if (e.kind != DocumentElementKind.image) {
              _fail(DocumentImportIssue.structure);
            }
            final a = availableAssets[e.assetId];
            if (a == null || a.id != e.assetId) {
              _fail(DocumentImportIssue.missingAsset);
            }
            if (!assets.containsKey(a.id)) {
              if (a.byteLength <= 0 ||
                  a.byteLength > DocumentWireLimits.assetBytes) {
                _fail(DocumentImportIssue.missingAsset);
              }
              assetBytes += a.byteLength;
              if (assetBytes > DocumentWireLimits.draftAssetBytes) {
                _fail(DocumentImportIssue.tooLarge);
              }
              if (!a.hasValidPayload) _fail(DocumentImportIssue.missingAsset);
              assets[a.id] = a;
            }
          });
        }
        // A local image without a reference is the existing empty-image placeholder.
      }, id: e.id);
    }
    if (assets.values.fold<int>(0, (n, a) => n + a.byteLength) >
        DocumentWireLimits.draftAssetBytes) {
      _fail(DocumentImportIssue.tooLarge);
    }
    final draft = DocumentLayoutDraft(
      paper: paper,
      paperSpec: spec,
      orientation: orientation,
      headerRepeat: headerRepeat,
      footerRepeat: footerRepeat,
      regions: regions,
      elements: elements,
      assets: assets,
      portable: settings,
    );
    if (isUniversal && !draft.paperSpec.hasFixedHeight) {
      try {
        documentValidateContinuousPaper(draft);
      } on ArgumentError {
        throw const DocumentImportException(
          DocumentImportIssue.invalidValue,
          path: '.paper',
          rule: 'insufficient continuous physical region area',
          stableCode: 'paper.regionBounds',
        );
      }
    }
    if (isUniversal && draft.paperSpec.hasFixedHeight) {
      for (final region in DocumentRegion.values) {
        try {
          documentRegionContentRect(draft, region);
        } on ArgumentError {
          throw DocumentImportException(
            DocumentImportIssue.invalidValue,
            path: '.regions.${region.name}',
            rule: 'insufficient physical region area',
            stableCode: 'paper.regionBounds',
          );
        }
      }
    }
    return draft;
  }

  /// Bounded additional element-local failures, only after strict lexical preflight.
  /// Never returns a candidate or bypasses full decode/tree/asset validation.
  static List<DocumentImportException> elementDiagnostics(
    String source, {
    bool allowPortable = false,
    bool allowUniversalPaper = false,
  }) {
    if (source.length > maxJsonLength) return const [];
    try {
      _preflight(source);
      final root = jsonDecode(source);
      if (root is! Map<String, dynamic>) return const [];
      final schema = root['schemaVersion'], raw = root['elements'];
      if (schema is! int ||
          ![
            legacyVersion,
            geometryVersion,
            version,
            if (allowPortable) portableVersion,
            if (allowPortable && allowUniversalPaper) universalPaperVersion,
          ].contains(schema) ||
          raw is! List ||
          raw.length >
              (schema >= portableVersion
                  ? DocumentPortableLimits.maxNodes
                  : maxElements)) {
        return const [];
      }
      final issues = <DocumentImportException>[];
      for (var i = 0; i < raw.length && issues.length < 8; i++) {
        try {
          _elementAt(raw[i], schema, i);
        } on DocumentImportException catch (e) {
          issues.add(e);
        }
      }
      return issues;
    } on DocumentImportException {
      return const [];
    } on FormatException {
      return const [];
    }
  }

  static DocumentElement _elementAt(Object? raw, int schema, int i) {
    final id = raw is Map<String, dynamic> ? raw['id'] : null;
    return _at(
      '.elements[$i]',
      () => _element(raw, schema),
      id:
          id is int &&
              id >= DocumentWireLimits.idMin &&
              id <= DocumentWireLimits.idMax
          ? id
          : null,
    );
  }

  static List<DocumentStyleRule> _inlineRules(Object? raw) {
    if (raw is! List || raw.length > DocumentTextRun.maxRules) {
      _fail(DocumentImportIssue.invalidValue, 'bounded inline style rules',
          'richText.ruleLimit');
    }
    return List<DocumentStyleRule>.unmodifiable([
      for (var i = 0; i < raw.length; i++)
        _at('[$i]', () {
          try {
            return DocumentStyleRule.fromJson(raw[i]);
          } on DocumentUnknownDataField {
            _fail(DocumentImportIssue.unknownField, 'inline rule key',
                'richText.invalidRule');
          } on FormatException {
            _fail(DocumentImportIssue.invalidValue, 'typed inline rule',
                'richText.invalidRule');
          }
        }),
    ]);
  }

  static List<DocumentTextRun> parseInlineRuns(Object? raw) => _textRuns(raw);

  static List<DocumentTextRun> _textRuns(Object? raw) {
    if (raw is! List || raw.isEmpty || raw.length > DocumentTextRun.maxPerElement) {
      _fail(DocumentImportIssue.invalidValue, 'nonempty bounded inline runs',
          'richText.runLimit');
    }
    return List<DocumentTextRun>.unmodifiable([
      for (var i = 0; i < raw.length; i++)
        _at('[$i]', () {
          final m = _object(raw[i], DocumentTextRun.wireKeys);
          final run = DocumentTextRun(
            text: m.containsKey('text')
                ? _at('.text', () => _string(m['text'], DocumentWireLimits.textUnits))
                : null,
            binding: m.containsKey('binding')
                ? _at('.binding', () => _string(m['binding'], 128))
                : null,
            rowBinding: _optional(m, 'rowBinding', false, _bool),
            format: _optional(m, 'format', DocumentValueFormat.standard,
                (v) => _enum(DocumentValueFormat.values, v)),
            prefix: _optional(m, 'prefix', '',
                (v) => _string(v, DocumentWireLimits.titleUnits)),
            suffix: _optional(m, 'suffix', '',
                (v) => _string(v, DocumentWireLimits.titleUnits)),
            ink: m.containsKey('ink') ? _at('.ink', () => _color(m['ink'])) : null,
            fontPt: m.containsKey('fontPt') ? _at('.fontPt', () =>
                _number(m['fontPt'], DocumentWireLimits.fontMin, DocumentWireLimits.fontMax)) : null,
            bold: m.containsKey('bold') ? _at('.bold', () => _bool(m['bold'])) : null,
            italic: m.containsKey('italic') ? _at('.italic', () => _bool(m['italic'])) : null,
            underline: m.containsKey('underline') ? _at('.underline', () => _bool(m['underline'])) : null,
            requiredValue: _optional(m, 'requiredValue', false, _bool),
            rules: _optional(m, 'rules', const <DocumentStyleRule>[], _inlineRules),
          );
          if (!run.valid) {
            _fail(DocumentImportIssue.invalidValue, 'valid inline run',
                'richText.invalidRun');
          }
          return run;
        }),
    ]);
  }

  static DocumentElement _element(Object? raw, int schema) {
    final v2 = schema >= geometryVersion;
    final m = _object(raw, _elementKeys(schema));
    final id = _at(
      '.id',
      () =>
          _integer(m['id'], DocumentWireLimits.idMin, DocumentWireLimits.idMax),
    );
    final kind = _at(
      '.kind',
      () => _enum(DocumentElementKind.values, m['kind']),
    );
    final region = _at(
      '.region',
      () => _enum(DocumentRegion.values, m['region']),
    );
    final fallback = DocumentElement(
      id: id,
      kind: kind,
      region: region,
      textMode: kind == DocumentElementKind.field
          ? DocumentTextMode.binding
          : DocumentTextMode.literal,
    );
    final positionMap = m['position'] == null
        ? null
        : _at('.position', () => _object(m['position'], _positionKeys));
    final position = positionMap == null
        ? null
        : DocumentPosition(
            _at(
              '.position.xMm',
              () => _number(
                positionMap['xMm'],
                DocumentWireLimits.positionMin,
                schema == 5
                    ? DocumentPaperLimits.maxDimensionMm
                    : DocumentWireLimits.positionMax,
              ),
            ),
            _at(
              '.position.yMm',
              () => _number(
                positionMap['yMm'],
                DocumentWireLimits.positionMin,
                schema == 5
                    ? DocumentPaperLimits.maxDimensionMm
                    : DocumentWireLimits.positionMax,
              ),
            ),
          );
    final columns = _optional(m, 'columns', fallback.columns, (v) {
      if (v is! List || v.isEmpty || v.length > DocumentColumn.values.length) {
        _fail(DocumentImportIssue.invalidValue);
      }
      final values = [
        for (var i = 0; i < v.length; i++)
          _at('[$i]', () => _enum(DocumentColumn.values, v[i])),
      ];
      if (values.toSet().length != values.length) {
        _fail(DocumentImportIssue.invalidValue, 'unique columns');
      }
      return List<DocumentColumn>.unmodifiable(values);
    });
    final columnKeys = DocumentColumn.values.map((c) => c.name).toSet();
    final weights = _optional(m, 'columnWeights', <DocumentColumn, double>{}, (
      v,
    ) {
      final map = _object(v, columnKeys);
      return {
        for (final c in DocumentColumn.values)
          if (map.containsKey(c.name))
            c: _at(
              '.${c.name}',
              () => _number(
                map[c.name],
                DocumentWireLimits.legacyWeightMin,
                DocumentWireLimits.legacyWeightMax,
              ),
            ),
      };
    });
    final titles = _optional(m, 'columnTitles', <DocumentColumn, String>{}, (
      v,
    ) {
      final map = _object(v, columnKeys);
      return {
        for (final c in DocumentColumn.values)
          if (map.containsKey(c.name))
            c: _at(
              '.${c.name}',
              () => _string(map[c.name], DocumentWireLimits.titleUnits),
            ),
      };
    });
    final assetId = m['assetId'] == null
        ? null
        : _at(
            '.assetId',
            () => _string(m['assetId'], DocumentWireLimits.assetIdUnits),
          );
    if (assetId != null &&
        !RegExp(
          '^[A-Za-z0-9_-]{1,${DocumentWireLimits.assetIdUnits}}\$',
        ).hasMatch(assetId)) {
      throw const DocumentImportException(
        DocumentImportIssue.invalidValue,
        path: '.assetId',
        rule: 'ASCII identifier 1..100',
      );
    }
    DocumentDataSpec? data;
    if (m.containsKey('data')) {
      try {
        data = DocumentDataSpec.fromJson(m['data']);
      } on DocumentUnknownDataField catch (e) {
        throw DocumentImportException(
          DocumentImportIssue.unknownField,
          path: '.data${e.path}',
          rule: e.rule,
          stableCode: 'dataContract.unknownField',
        );
      } on DocumentDataFormatException catch (e) {
        throw DocumentImportException(
          DocumentImportIssue.invalidValue,
          path: '.data${e.path}',
          rule: e.rule,
          stableCode: 'dataContract.invalidValue',
        );
      } on FormatException {
        throw const DocumentImportException(
          DocumentImportIssue.invalidValue,
          path: '.data',
          rule: 'typed v3 contract',
          stableCode: 'dataContract.invalidValue',
        );
      }
      if (schema != universalPaperVersion &&
          (data.usesWaybillBindings ||
              data.usesReceiptBindings ||
              data.usesDisbursementBindings ||
              data.usesCommercialBindings ||
              data.usesLiveRules)) {
        throw const DocumentImportException(
          DocumentImportIssue.version,
          path: '.data',
          stableCode: 'schema.unsupportedVersion',
        );
      }
    }
    final portable = m.containsKey('portable')
        ? _at('.portable', () => _parsePortableElement(m['portable']))
        : null;
    return DocumentElement(
      id: id,
      kind: kind,
      region: region,
      data: data,
      portable: portable,
      textRuns: _optional(m, 'textRuns', const <DocumentTextRun>[], _textRuns),
      parentId: m['parentId'] == null
          ? null
          : _at(
              '.parentId',
              () => _integer(
                m['parentId'],
                DocumentWireLimits.idMin,
                DocumentWireLimits.idMax,
              ),
            ),
      position: position,
      style: _optional(
        m,
        'style',
        fallback.style,
        (v) => _style(v, fallback.style, v2: v2),
      ),
      text: _optional(
        m,
        'text',
        '',
        (v) => _string(v, DocumentWireLimits.textUnits),
      ),
      sampleTitle: _optional(m, 'sampleTitle', false, _bool),
      textMode: _optional(
        m,
        'textMode',
        fallback.textMode,
        (v) => _enum(DocumentTextMode.values, v),
      ),
      field: _optional(
        m,
        'field',
        fallback.field,
        (v) => _enum(DocumentField.values, v),
      ),
      imageSource: _optional(
        m,
        'imageSource',
        fallback.imageSource,
        (v) => _enum(DocumentImageSource.values, v),
      ),
      imageFit: _optional(
        m,
        'imageFit',
        fallback.imageFit,
        (v) => _enum(DocumentImageFit.values, v),
      ),
      assetId: assetId,
      flow: _optional(
        m,
        'flow',
        fallback.flow,
        (v) => _enum(DocumentFlow.values, v),
      ),
      columns: columns,
      columnWeights: Map.unmodifiable(weights),
      columnTitles: Map.unmodifiable(titles),
      headerColor: _optional(m, 'headerColor', fallback.headerColor, _color),
      stripeColor: _optional(m, 'stripeColor', fallback.stripeColor, _color),
      striped: _optional(m, 'striped', fallback.striped, _bool),
      grid: _optional(m, 'grid', fallback.grid, _bool),
      repeatTableHeader: _optional(
        m,
        'repeatTableHeader',
        fallback.repeatTableHeader,
        _bool,
      ),
    );
  }

  static DocumentStyle _style(
    Object? raw,
    DocumentStyle fallback, {
    bool v2 = false,
  }) {
    final m = _object(raw, _styleKeys(v2));
    final border = _optional(m, 'border', fallback.border, (v) {
      final b = _object(v, _borderKeys);
      var result = fallback.border;
      for (final side in DocumentSide.values) {
        if (b.containsKey(side.name)) {
          result = result.withSide(
            side,
            _at(
              '.${side.name}',
              () => _number(
                b[side.name],
                DocumentWireLimits.borderMin,
                DocumentWireLimits.borderMax,
              ),
            ),
          );
        }
      }
      return result;
    });
    return DocumentStyle(
      ink: _optional(m, 'ink', fallback.ink, _color),
      fill: _optional(m, 'fill', fallback.fill, _color),
      borderColor: _optional(m, 'borderColor', fallback.borderColor, _color),
      border: border,
      fontPt: _optional(
        m,
        'fontPt',
        fallback.fontPt,
        (v) =>
            _number(v, DocumentWireLimits.fontMin, DocumentWireLimits.fontMax),
      ),
      bold: _optional(m, 'bold', fallback.bold, _bool),
      italic: _optional(m, 'italic', fallback.italic, _bool),
      alignment: _optional(
        m,
        'alignment',
        fallback.alignment,
        (v) => _enum(DocumentAlignment.values, v),
      ),
      paddingMm: _optional(
        m,
        'paddingMm',
        fallback.paddingMm,
        (v) => _number(
          v,
          DocumentWireLimits.insetMin,
          DocumentWireLimits.insetMax,
        ),
      ),
      marginMm: _optional(
        m,
        'marginMm',
        fallback.marginMm,
        (v) => _number(
          v,
          DocumentWireLimits.insetMin,
          DocumentWireLimits.insetMax,
        ),
      ),
      heightMm: _optional(
        m,
        'heightMm',
        fallback.heightMm,
        (v) => _number(
          v,
          DocumentWireLimits.heightMin,
          DocumentWireLimits.heightMax,
        ),
      ),
      widthPercent: _optional(
        m,
        'widthPercent',
        fallback.widthPercent,
        (v) => _number(
          v,
          DocumentWireLimits.widthPercentMin,
          DocumentWireLimits.widthPercentMax,
        ),
      ),
      opacity: _optional(
        m,
        'opacity',
        fallback.opacity,
        (v) => _number(
          v,
          DocumentWireLimits.opacityMin,
          DocumentWireLimits.opacityMax,
        ),
      ),
      heightMode: _optional(
        m,
        'heightMode',
        fallback.heightMode,
        (v) => _enum(DocumentHeightMode.values, v),
      ),
      widthWeight: _optional(
        m,
        'widthWeight',
        fallback.widthWeight,
        (v) => _number(
          v,
          DocumentWireLimits.weightMin,
          DocumentWireLimits.weightMax,
        ),
      ),
      gapMm: _optional(
        m,
        'gapMm',
        fallback.gapMm,
        (v) => _number(v, DocumentWireLimits.gapMin, DocumentWireLimits.gapMax),
      ),
      radiusMm: _optional(
        m,
        'radiusMm',
        fallback.radiusMm,
        (v) => _number(
          v,
          DocumentWireLimits.radiusMin,
          DocumentWireLimits.radiusMax,
        ),
      ),
      crossAlignment: _optional(
        m,
        'crossAlignment',
        fallback.crossAlignment,
        (v) => _enum(DocumentCrossAlignment.values, v),
      ),
    );
  }

  static Never _fail(DocumentImportIssue issue, [String? rule, String? code]) =>
      throw DocumentImportException(issue, rule: rule, stableCode: code);
  static T _at<T>(String path, T Function() parse, {int? id}) {
    try {
      return parse();
    } on DocumentImportException catch (e) {
      throw e.at(path, id: id);
    }
  }

  static Map<String, dynamic> _object(Object? value, Set<String> keys) {
    if (value is! Map<String, dynamic>) {
      _fail(DocumentImportIssue.invalidValue, 'object', 'schema.invalidType');
    }
    if (value.keys.any((k) => !keys.contains(k))) {
      _fail(
        DocumentImportIssue.unknownField,
        'allowed keys: ${keys.join(', ')}',
        'schema.unknownField',
      );
    }
    return value;
  }

  static T _optional<T>(
    Map<String, dynamic> m,
    String key,
    T fallback,
    T Function(Object?) parse,
  ) => m.containsKey(key) ? _at('.$key', () => parse(m[key])) : fallback;
  static T _enum<T extends Enum>(List<T> values, Object? v) {
    for (final e in values) {
      if (e.name == v) return e;
    }
    _fail(
      DocumentImportIssue.invalidValue,
      values.map((e) => e.name).join(', '),
      'schema.invalidEnum',
    );
  }

  static int _integer(Object? v, int min, int max) {
    if (v is! int || v < min || v > max) {
      throw DocumentImportException(
        DocumentImportIssue.invalidValue,
        rule: 'integer $min..$max',
        stableCode: v is! int ? 'schema.invalidType' : 'schema.outOfRange',
        allowedMin: min,
        allowedMax: max,
      );
    }
    return v;
  }

  static int _color(Object? v) => _integer(v, 0, DocumentWireLimits.colorMax);
  static double _number(Object? v, double min, double max) {
    if (v is! num || !v.isFinite || v < min || v > max) {
      throw DocumentImportException(
        DocumentImportIssue.invalidValue,
        rule: 'number $min..$max',
        stableCode: v is! num ? 'schema.invalidType' : 'schema.outOfRange',
        allowedMin: min,
        allowedMax: max,
      );
    }
    return v.toDouble();
  }

  static String _string(Object? v, int max) {
    if (v is! String ||
        v.length > max ||
        RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F]').hasMatch(v)) {
      throw DocumentImportException(
        DocumentImportIssue.invalidValue,
        rule: 'string, max $max UTF-16 units, no control characters',
        stableCode: v is! String ? 'schema.invalidType' : 'schema.textLimit',
        allowedMax: max,
      );
    }
    return v;
  }

  static bool _bool(Object? v) {
    if (v is! bool) {
      _fail(DocumentImportIssue.invalidValue, 'boolean', 'schema.invalidType');
    }
    return v;
  }

  static void _preflight(String source) {
    final stack = <Set<String>?>[];
    for (var i = 0; i < source.length; i++) {
      final c = source.codeUnitAt(i);
      if (c == 34) {
        final start = i;
        var closed = false;
        for (i++; i < source.length; i++) {
          final ch = source.codeUnitAt(i);
          if (ch == 92) {
            i++;
            continue;
          }
          if (ch == 34) {
            closed = true;
            break;
          }
        }
        if (!closed) _fail(DocumentImportIssue.malformed);
        var j = i + 1;
        while (j < source.length &&
            [9, 10, 13, 32].contains(source.codeUnitAt(j))) {
          j++;
        }
        if (j < source.length &&
            source.codeUnitAt(j) == 58 &&
            stack.isNotEmpty &&
            stack.last != null) {
          final Object? key;
          try {
            key = jsonDecode(source.substring(start, i + 1));
          } on FormatException {
            _fail(DocumentImportIssue.malformed);
          }
          if (key is! String || !stack.last!.add(key)) {
            throw const DocumentImportException(
              DocumentImportIssue.malformed,
              rule: 'unique object keys',
              stableCode: 'syntax.duplicateKey',
            );
          }
        }
      } else if (c == 123 || c == 91) {
        stack.add(c == 123 ? <String>{} : null);
        if (stack.length > maxJsonDepth) {
          throw const DocumentImportException(
            DocumentImportIssue.tooLarge,
            rule: 'max JSON depth $maxJsonDepth',
            stableCode: 'syntax.depthLimit',
            allowedMax: maxJsonDepth,
          );
        }
      } else if (c == 125 || c == 93) {
        if (stack.isEmpty || (c == 125) != (stack.last != null)) {
          _fail(DocumentImportIssue.malformed);
        }
        stack.removeLast();
      }
    }
    if (stack.isNotEmpty) _fail(DocumentImportIssue.malformed);
  }
}
