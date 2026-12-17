part of 'document_layout_codec.dart';

const _paperSpecKeys = {
  'preset',
  'widthMm',
  'heightMode',
  'heightMm',
  'margins',
  'printableInsets',
};
const _paperInsetKeys = {'top', 'right', 'bottom', 'left'};

Map<String, Object?> _paperInsetsMap(DocumentInsets i) => {
  'top': i.top,
  'right': i.right,
  'bottom': i.bottom,
  'left': i.left,
};

Map<String, Object?> _paperSpecMap(DocumentPaperSpec s) => {
  'preset': s.preset.name,
  'widthMm': s.baseWidthMm,
  'heightMode': s.heightMode.name,
  if (s.hasFixedHeight) 'heightMm': s.baseHeightMm,
  'margins': _paperInsetsMap(s.margins),
  if (s.printableInsets != null)
    'printableInsets': _paperInsetsMap(s.printableInsets!),
};

DocumentInsets _parsePaperInsets(Object? raw) {
  final m = DocumentLayoutCodec._object(raw, _paperInsetKeys);
  double side(String name) => DocumentLayoutCodec._at(
    '.$name',
    () =>
        DocumentLayoutCodec._number(m[name], 0, DocumentPaperLimits.maxInsetMm),
  );
  return DocumentInsets(
    top: side('top'),
    right: side('right'),
    bottom: side('bottom'),
    left: side('left'),
  );
}

DocumentPaperSpec _parsePaperSpec(Object? raw) {
  final m = DocumentLayoutCodec._object(raw, _paperSpecKeys);
  final preset = DocumentLayoutCodec._at(
    '.preset',
    () => DocumentLayoutCodec._enum(DocumentPaper.values, m['preset']),
  );
  final mode = DocumentLayoutCodec._at(
    '.heightMode',
    () => DocumentLayoutCodec._enum(
      DocumentPaperHeightMode.values,
      m['heightMode'],
    ),
  );
  final width = DocumentLayoutCodec._at(
    '.widthMm',
    () => DocumentLayoutCodec._number(
      m['widthMm'],
      DocumentPaperLimits.minDimensionMm,
      DocumentPaperLimits.maxDimensionMm,
    ),
  );
  if (mode == DocumentPaperHeightMode.automatic && m.containsKey('heightMm')) {
    throw const DocumentImportException(
      DocumentImportIssue.invalidValue,
      path: '.heightMm',
      rule: 'automatic paper must omit height',
      stableCode: 'paper.heightMode',
    );
  }
  final height = mode == DocumentPaperHeightMode.fixed
      ? DocumentLayoutCodec._at(
          '.heightMm',
          () => DocumentLayoutCodec._number(
            m['heightMm'],
            DocumentPaperLimits.minDimensionMm,
            DocumentPaperLimits.maxDimensionMm,
          ),
        )
      : null;
  final margins = DocumentLayoutCodec._at(
    '.margins',
    () => _parsePaperInsets(m['margins']),
  );
  final printable = m.containsKey('printableInsets')
      ? DocumentLayoutCodec._at(
          '.printableInsets',
          () => _parsePaperInsets(m['printableInsets']),
        )
      : null;
  try {
    return DocumentPaperSpec(
      preset: preset,
      widthMm: width,
      heightMm: height,
      heightMode: mode,
      margins: margins,
      printableInsets: printable,
    );
  } on ArgumentError {
    throw const DocumentImportException(
      DocumentImportIssue.invalidValue,
      rule: 'invalid paper dimensions, mode or insets',
      stableCode: 'paper.invalidSpec',
    );
  }
}
