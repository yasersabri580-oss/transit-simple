part of 'document_layout.dart';

/// One literal or binding in an ordered paragraph. Null styles inherit.
/// Contains no executable expression or resolved customer data.
class DocumentTextRun {
  const DocumentTextRun({
    this.text,
    this.binding,
    this.rowBinding = false,
    this.format = DocumentValueFormat.standard,
    this.prefix = '',
    this.suffix = '',
    this.ink,
    this.fontPt,
    this.bold,
    this.italic,
    this.underline,
    this.requiredValue = false,
    this.rules = const [],
  });
  static const maxPerElement = 64;
  static const maxPerDocument = 2048;
  static const maxRules = 8;
  static const wireKeys = {
    'text', 'binding', 'rowBinding', 'format', 'prefix', 'suffix',
    'ink', 'fontPt', 'bold', 'italic', 'underline', 'requiredValue', 'rules',
  };
  final String? text, binding;
  final bool rowBinding;
  final DocumentValueFormat format;
  final String prefix, suffix;
  final int? ink;
  final double? fontPt;
  final bool? bold, italic, underline;
  final bool requiredValue;
  final List<DocumentStyleRule> rules;

  DocumentTextRun copyWith({String? text, String? binding, bool? rowBinding,
      DocumentValueFormat? format, String? prefix, String? suffix, int? ink,
      double? fontPt, bool? bold, bool? italic, bool? underline,
      bool? requiredValue, List<DocumentStyleRule>? rules}) => DocumentTextRun(
    text: text ?? this.text, binding: binding ?? this.binding,
    rowBinding: rowBinding ?? this.rowBinding, format: format ?? this.format,
    prefix: prefix ?? this.prefix, suffix: suffix ?? this.suffix,
    ink: ink ?? this.ink, fontPt: fontPt ?? this.fontPt, bold: bold ?? this.bold,
    italic: italic ?? this.italic, underline: underline ?? this.underline,
    requiredValue: requiredValue ?? this.requiredValue,
    rules: List.unmodifiable(rules ?? this.rules));

  DocumentTextRun frozen() => DocumentTextRun(
    text: text, binding: binding, rowBinding: rowBinding, format: format,
    prefix: prefix, suffix: suffix, ink: ink, fontPt: fontPt, bold: bold,
    italic: italic, underline: underline, requiredValue: requiredValue,
    rules: List.unmodifiable(rules),
  );

  Iterable<String> bindings({required bool row}) sync* {
    if (binding != null && rowBinding == row) yield binding!;
    for (final rule in rules) {
      if (rule.conditionBinding != null && rule.conditionRowBinding == row) {
        yield rule.conditionBinding!;
      }
    }
  }

  bool validInScope(String? dataset) {
    final rowFields = documentWireRowFields(dataset);
    final type = rowBinding ? rowFields[binding] :
        DocumentDataRegistry.wireScalars[binding];
    if (binding != null && (type == null || !documentFormatAllowed(format, type))) {
      return false;
    }
    return rules.every((rule) => rule.validForSource(type, rowFields) &&
        (rule.conditionBinding != null || binding != null));
  }

  int get authoredUnits => (text?.length ?? 0) + prefix.length + suffix.length;

  bool get valid =>
      ((text != null && binding == null &&
          text!.isNotEmpty && !rowBinding && !requiredValue &&
          format == DocumentValueFormat.standard &&
          prefix.isEmpty && suffix.isEmpty &&
          documentValidDataText(text!, DocumentWireLimits.textUnits)) ||
       (text == null && binding != null &&
          documentBindingIdentifier(binding!) &&
          documentValidDataText(prefix, DocumentWireLimits.titleUnits) &&
          documentValidDataText(suffix, DocumentWireLimits.titleUnits))) &&
      rules.length <= maxRules &&
      rules.every((rule) =>
          rule.operand is! DocumentRuntimeValue &&
          rule.validFor(rule.operand.type) &&
          (rule.conditionBinding != null || !rule.conditionRowBinding) &&
          (rule.conditionBinding == null || documentBindingIdentifier(rule.conditionBinding!)) &&
          (rule.operand.type != DocumentValueType.money || rule.operand.precision != null) &&
          rule.style.fill == null && rule.style.align == null &&
          rule.style.lineHeight == null && rule.style.wrap == null &&
          rule.style.maxLines == null && rule.style.overflow == null) &&
      (ink == null || (ink! >= 0 && ink! <= DocumentWireLimits.colorMax)) &&
      (fontPt == null || (fontPt!.isFinite &&
          fontPt! >= DocumentWireLimits.fontMin &&
          fontPt! <= DocumentWireLimits.fontMax));

  Map<String, Object?> toJson() => {
    if (text != null) 'text': text,
    if (binding != null) 'binding': binding,
    if (rowBinding) 'rowBinding': true,
    if (format != DocumentValueFormat.standard) 'format': format.name,
    if (prefix.isNotEmpty) 'prefix': prefix,
    if (suffix.isNotEmpty) 'suffix': suffix,
    if (ink != null) 'ink': ink,
    if (fontPt != null) 'fontPt': fontPt,
    if (bold != null) 'bold': bold,
    if (italic != null) 'italic': italic,
    if (underline != null) 'underline': underline,
    if (requiredValue) 'requiredValue': true,
    if (rules.isNotEmpty) 'rules': [for (final rule in rules) rule.toJson()],
  };
}
