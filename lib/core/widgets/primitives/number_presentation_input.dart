import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../preferences/number_display_preferences.dart';

/// Parses canonical editing and strictly validated pasted numbers.
/// Financial controllers never receive display grouping.
class ScopedNumberPasteFormatter extends TextInputFormatter {
  const ScopedNumberPasteFormatter(this.preferences);
  final NumberDisplayPreferences preferences;

  static String normalizeDigits(String text) {
    for (var i = 0; i < 10; i++) {
      text = text
          .replaceAll(String.fromCharCode(0x06f0 + i), '$i')
          .replaceAll(String.fromCharCode(0x0660 + i), '$i');
    }
    return text;
  }

  static bool _matches(RegExp pattern, String text) =>
      pattern.firstMatch(text)?.end == text.length;
  static final _partial = RegExp(r'^-?[0-9]*(?:\.[0-9]*)?$');
  static final _complete = RegExp(r'^-?[0-9]+(?:\.[0-9]+)?$');

  static int _insertedLength(String oldText, String newText) {
    var start = 0;
    while (start < oldText.length && start < newText.length &&
        oldText[start] == newText[start]) {
      start++;
    }
    var end = 0;
    while (end < oldText.length - start && end < newText.length - start &&
        oldText[oldText.length - end - 1] == newText[newText.length - end - 1]) {
      end++;
    }
    return newText.length - start - end;
  }

  String? _parseDisplay(String text) {
    try {
      return NumberFormattingService(preferences).parseDisplay(text);
    } on FormatException {
      return null;
    }
  }

  String _displayPrefix(String prefix) {
    final group = preferences.groupSeparator;
    final stripped = group.isEmpty ? prefix : prefix.replaceAll(group, '');
    return stripped.replaceAll(preferences.decimalSeparator, '.');
  }

  TextEditingValue _mapped(
    TextEditingValue value,
    String canonical,
    String Function(String) prefix,
  ) {
    int map(int offset) => offset < 0 ? offset :
        prefix(normalizeDigits(value.text.substring(0, offset.clamp(0, value.text.length)))).length.clamp(0, canonical.length);
    return value.copyWith(
      text: canonical,
      selection: value.selection.copyWith(
        baseOffset: map(value.selection.baseOffset),
        extentOffset: map(value.selection.extentOffset),
      ),
      composing: TextRange.empty,
    );
  }

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    if (!newValue.composing.isCollapsed) return oldValue;
    final text = normalizeDigits(newValue.text);
    final inserted = _insertedLength(oldValue.text, newValue.text);
    if (inserted <= 1) {
      if (_matches(_partial, text)) return _mapped(newValue, text, (p) => p);
      final localized = text.replaceAll(preferences.decimalSeparator, '.');
      if (_matches(_partial, localized)) {
        return _mapped(newValue, localized,
            (p) => p.replaceAll(preferences.decimalSeparator, '.'));
      }
      return oldValue;
    }
    // Reject a pasted value if canonical and configured conventions would
    // interpret it differently. Do not guess an external locale.
    final canonical = _matches(_complete, text) ? text : null;
    final displayed = _parseDisplay(text);
    if (canonical != null && displayed != null && canonical != displayed) {
      return oldValue;
    }
    if (canonical != null) return _mapped(newValue, canonical, (p) => p);
    if (displayed != null) return _mapped(newValue, displayed, _displayPrefix);
    return oldValue;
  }
}

/// Live display formatting around the existing canonical validation chain.
class LiveNumberPresentationFormatter extends TextInputFormatter {
  const LiveNumberPresentationFormatter(this.preferences, [this.canonicalFormatters = const []]);
  final NumberDisplayPreferences preferences;
  final List<TextInputFormatter> canonicalFormatters;

  String decode(String text) {
    final group = preferences.groupSeparator;
    final raw = group.isEmpty ? text : text.replaceAll(group, '');
    return ScopedNumberPasteFormatter.normalizeDigits(raw)
        .replaceAll(preferences.decimalSeparator, '.');
  }

  String display(String raw) {
    if (!RegExp(r'^-?[0-9]*(?:\.[0-9]*)?$').hasMatch(raw)) return raw;
    final sign = raw.startsWith('-') ? '-' : '';
    final parts = raw.substring(sign.length).split('.');
    final integer = parts.first;
    final out = StringBuffer(sign);
    for (var i = 0; i < integer.length; i++) {
      if (i > 0 && (integer.length - i) % 3 == 0) {
        out.write(preferences.groupSeparator);
      }
      out.write(integer[i]);
    }
    if (parts.length == 2) {
      out.write(preferences.decimalSeparator);
      out.write(parts.last);
    }
    return out.toString();
  }

  int rawOffset(String visible, int offset) => offset < 0 ? offset :
      decode(visible.substring(0, offset.clamp(0, visible.length))).length;

  int displayOffset(String visible, int offset) {
    if (offset < 0) return offset;
    if (offset == 0) return 0;
    for (var i = 1; i <= visible.length; i++) {
      if (rawOffset(visible, i) >= offset) return i;
    }
    return visible.length;
  }

  TextEditingValue toDisplay(TextEditingValue raw) {
    final text = display(raw.text);
    return raw.copyWith(
      text: text,
      selection: raw.selection.copyWith(
        baseOffset: displayOffset(text, raw.selection.baseOffset),
        extentOffset: displayOffset(text, raw.selection.extentOffset),
      ),
      composing: TextRange.empty,
    );
  }

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    if (!newValue.composing.isCollapsed) return oldValue;
    if (newValue.text == oldValue.text) return newValue;
    final oldText = oldValue.text;
    final newText = newValue.text;
    final oldRaw = decode(oldText);
    var start = 0;
    while (start < oldText.length && start < newText.length &&
        oldText[start] == newText[start]) {
      start++;
    }
    var end = 0;
    while (end < oldText.length - start && end < newText.length - start &&
        oldText[oldText.length - end - 1] == newText[newText.length - end - 1]) {
      end++;
    }
    final removed = oldText.substring(start, oldText.length - end);
    final inserted = newText.substring(start, newText.length - end);
    var left = rawOffset(oldText, start);
    var right = rawOffset(oldText, oldText.length - end);
    var addition = ScopedNumberPasteFormatter.normalizeDigits(inserted);
    if (inserted.length > 1) {
      final pasted = ScopedNumberPasteFormatter(preferences).formatEditUpdate(
        TextEditingValue.empty,
        TextEditingValue(text: inserted, selection: TextSelection.collapsed(offset: inserted.length)),
      ).text;
      if (pasted.isEmpty) return oldValue;
      addition = pasted;
    } else if (addition == preferences.decimalSeparator || addition == '.') {
      addition = '.';
    } else if (addition.isNotEmpty && !RegExp(r'^[0-9-]$').hasMatch(addition)) {
      return oldValue;
    }
    // Removing only a visual grouping separator removes the adjacent digit.
    if (inserted.isEmpty && removed.isNotEmpty && left == right) {
      final backspace = oldValue.selection.isValid &&
          oldValue.selection.isCollapsed && oldValue.selection.extentOffset > start;
      if (backspace && left > 0) {
        left--;
      } else if (right < oldRaw.length) {
        right++;
      }
    }
    final candidate = oldRaw.replaceRange(left, right, addition);
    if (!RegExp(r'^-?[0-9]*(?:\.[0-9]*)?$').hasMatch(candidate)) return oldValue;
    final previous = TextEditingValue(
      text: oldRaw,
      selection: TextSelection.collapsed(offset: rawOffset(oldText, oldValue.selection.extentOffset)),
    );
    var next = TextEditingValue(
      text: candidate,
      selection: TextSelection.collapsed(offset: left + addition.length),
    );
    for (final formatter in canonicalFormatters) {
      next = formatter.formatEditUpdate(previous, next);
    }
    return toDisplay(next);
  }
}

class NumberInputBindings {
  const NumberInputBindings({
    required this.controller,
    required this.focusNode,
    required this.formatters,
    required this.onChanged,
    required this.validator,
    required this.onSubmitted,
    required this.onSaved,
  });
  final TextEditingController controller;
  final FocusNode focusNode;
  final List<TextInputFormatter> formatters;
  final ValueChanged<String> onChanged;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onSubmitted;
  final FormFieldSetter<String>? onSaved;
}

/// Separate presentation controller; existing business controllers retain
/// canonical values, including exact fractional digits and temporary input.
class NumberPresentationInput extends StatefulWidget {
  const NumberPresentationInput({
    super.key,
    required this.preferences,
    required this.builder,
    this.controller,
    this.initialValue,
    this.focusNode,
    this.formatters,
    this.onChanged,
    this.validator,
    this.onSubmitted,
    this.onSaved,
  });
  final NumberDisplayPreferences preferences;
  final Widget Function(BuildContext, NumberInputBindings) builder;
  final TextEditingController? controller;
  final String? initialValue;
  final FocusNode? focusNode;
  final List<TextInputFormatter>? formatters;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onSubmitted;
  final FormFieldSetter<String>? onSaved;

  @override
  State<NumberPresentationInput> createState() => _NumberPresentationInputState();
}

class _NumberPresentationInputState extends State<NumberPresentationInput> {
  late TextEditingController _canonical;
  late FocusNode _focus;
  final _display = TextEditingController();
  bool _writingCanonical = false;

  @override
  void initState() {
    super.initState();
    _canonical = widget.controller ?? TextEditingController(text: widget.initialValue);
    _focus = widget.focusNode ?? FocusNode();
    _canonical.addListener(_syncDisplay);
    _focus.addListener(_syncDisplay);
    _syncDisplay();
  }

  @override
  void didUpdateWidget(covariant NumberPresentationInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      final previous = _canonical;
      previous.removeListener(_syncDisplay);
      _canonical = widget.controller ?? TextEditingController(text: previous.text);
      if (oldWidget.controller == null) previous.dispose();
      _canonical.addListener(_syncDisplay);
    }
    if (oldWidget.focusNode != widget.focusNode) {
      _focus.removeListener(_syncDisplay);
      if (oldWidget.focusNode == null) _focus.dispose();
      _focus = widget.focusNode ?? FocusNode();
      _focus.addListener(_syncDisplay);
    }
    _syncDisplay();
  }

  LiveNumberPresentationFormatter get _live => LiveNumberPresentationFormatter(
    widget.preferences, widget.formatters ?? const [],
  );

  void _syncDisplay() {
    if (_writingCanonical) return;
    final visible = _live.toDisplay(_canonical.value);
    if (_display.text == visible.text) return;
    _display.value = visible.copyWith(
      selection: visible.selection.isValid ? visible.selection :
          TextSelection.collapsed(offset: visible.text.length),
    );
  }

  void _changed(String value) {
    final canonical = _live.decode(value);
    _writingCanonical = true;
    try {
      _canonical.value = TextEditingValue(
        text: canonical,
        selection: TextSelection.collapsed(offset: _display.selection.isValid
            ? _live.rawOffset(value, _display.selection.extentOffset) : canonical.length),
      );
    } finally {
      _writingCanonical = false;
    }
    widget.onChanged?.call(canonical);
  }

  @override
  Widget build(BuildContext context) => widget.builder(
    context,
    NumberInputBindings(
      controller: _display,
      focusNode: _focus,
      formatters: [_live],
      onChanged: _changed,
      validator: widget.validator == null ? null : (_) => widget.validator!(_canonical.text),
      onSubmitted: widget.onSubmitted == null ? null : (_) => widget.onSubmitted!(_canonical.text),
      onSaved: widget.onSaved == null ? null : (_) => widget.onSaved!(_canonical.text),
    ),
  );

  @override
  void dispose() {
    _canonical.removeListener(_syncDisplay);
    _focus.removeListener(_syncDisplay);
    if (widget.controller == null) _canonical.dispose();
    if (widget.focusNode == null) _focus.dispose();
    _display.dispose();
    super.dispose();
  }
}
