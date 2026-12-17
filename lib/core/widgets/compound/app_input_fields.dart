import 'package:transit/core/preferences/currency_names.dart';
import 'package:transit/core/preferences/currency_display.dart';
import 'dart:async';

import 'package:flutter/material.dart' hide SearchBarThemeData;
import 'package:flutter/services.dart';
import 'package:search_plus/search_plus.dart';
import 'package:transit/l10n/app_localizations.dart';

import '../app_tokens.dart';
import '../primitives/app_text_field.dart';

class AppMultilineField extends StatelessWidget {
  const AppMultilineField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.helperText,
    this.errorText,
    this.enabled = true,
    this.readOnly = false,
    this.required = false,
    this.minLines = 3,
    this.maxLines = 6,
    this.maxLength,
    this.labelAbove = false,
    this.onChanged,
    this.validator,
  });
  final String label;
  final TextEditingController? controller;
  final String? hint;
  final String? helperText;
  final String? errorText;
  final bool enabled;
  final bool readOnly;
  final bool required;
  final int minLines;
  final int maxLines;
  final int? maxLength;
  final bool labelAbove;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context) => AppTextField(
    label: label,
    labelAbove: labelAbove,
    controller: controller,
    hint: hint,
    helperText: helperText,
    errorText: errorText,
    enabled: enabled,
    readOnly: readOnly,
    required: required,
    minLines: minLines,
    maxLines: maxLines,
    maxLength: maxLength,
    keyboardType: TextInputType.multiline,
    textInputAction: TextInputAction.newline,
    onChanged: onChanged,
    validator: validator,
  );
}

class _ConfigurableNumberFormatter extends TextInputFormatter {
  const _ConfigurableNumberFormatter({
    required this.allowDecimal,
    required this.allowNegative,
    this.decimalPrecision,
  });
  final bool allowDecimal;
  final bool allowNegative;
  final int? decimalPrecision;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final escaped = allowDecimal ? r'\d*(?:[\.,]\d*)?' : r'\d*';
    final pattern = RegExp('^${allowNegative ? '-?' : ''}$escaped\$');
    if (!pattern.hasMatch(newValue.text)) return oldValue;
    if (allowDecimal && decimalPrecision != null) {
      final separator = newValue.text.contains(',') ? ',' : '.';
      final parts = newValue.text.split(separator);
      if (parts.length > 1 && parts.last.length > decimalPrecision!) {
        return oldValue;
      }
    }
    return newValue;
  }
}

class AppNumberField extends StatelessWidget {
  const AppNumberField({
    super.key,
    required this.label,
    this.labelAbove = false,
    this.controller,
    this.inputFormatters = const [],
    this.hint,
    this.helperText,
    this.errorText,
    this.enabled = true,
    this.readOnly = false,
    this.required = false,
    this.allowDecimal = true,
    this.allowNegative = false,
    this.min,
    this.max,
    this.decimalPrecision,
    this.prefix,
    this.suffix,
    this.suffixIcon,
    this.onChanged,
    this.validator,
    this.textInputAction,
    this.focusNode,
    this.useNumberPreferences = false,
  });
  final List<TextInputFormatter> inputFormatters;
  final String label;
  final bool labelAbove;
  final TextEditingController? controller;
  final String? hint;
  final String? helperText;
  final String? errorText;
  final bool enabled;
  final bool readOnly;
  final bool required;
  final bool allowDecimal;
  final bool allowNegative;
  final bool useNumberPreferences;
  final num? min;
  final num? max;
  final int? decimalPrecision;
  final Widget? prefix;
  final Widget? suffix;
  final Widget? suffixIcon;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;
  final TextInputAction? textInputAction;
  final FocusNode? focusNode;

  String? _validate(String? value) {
    final external = validator?.call(value);
    if (external != null) return external;
    if (value == null || value.trim().isEmpty) return null;
    final number = num.tryParse(value.replaceAll(',', '.'));
    if (number == null) return errorText;
    if (min != null && number < min!) return errorText;
    if (max != null && number > max!) return errorText;
    return null;
  }

  @override
  Widget build(BuildContext context) => AppTextField(
    label: label,
    labelAbove: labelAbove,
    controller: controller,
    hint: hint,
    helperText: helperText,
    errorText: errorText,
    enabled: enabled,
    readOnly: readOnly,
    required: required,
    numericPresentation: useNumberPreferences,
    keyboardType: TextInputType.numberWithOptions(
      decimal: allowDecimal,
      signed: allowNegative,
    ),
    inputFormatters: [
      ...inputFormatters,
      _ConfigurableNumberFormatter(
        allowDecimal: allowDecimal,
        allowNegative: allowNegative,
        decimalPrecision: decimalPrecision,
      ),
    ],
    prefix: prefix,
    suffix: suffix,
    suffixIcon: suffixIcon,
    onChanged: onChanged,
    validator: _validate,
    textInputAction: textInputAction,
    focusNode: focusNode,
    textDirection: TextDirection.ltr,
  );
}

class AppPhoneField extends StatelessWidget {
  const AppPhoneField({
    super.key,
    required this.label,
    this.controller,
    this.countryPrefix,
    this.hint,
    this.errorText,
    this.enabled = true,
    this.readOnly = false,
    this.required = false,
    this.onChanged,
    this.validator,
    this.inputFormatters = const [],
  });
  final String label;
  final TextEditingController? controller;
  final String? countryPrefix;
  final String? hint;
  final String? errorText;
  final bool enabled;
  final bool readOnly;
  final bool required;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;
  final List<TextInputFormatter> inputFormatters;

  @override
  Widget build(BuildContext context) => AppTextField(
    label: label,
    controller: controller,
    hint: hint,
    errorText: errorText,
    enabled: enabled,
    readOnly: readOnly,
    required: required,
    keyboardType: TextInputType.phone,
    textInputAction: TextInputAction.next,
    autofillHints: const [AutofillHints.telephoneNumber],
    prefixIcon: Icons.phone_outlined,
    prefix: countryPrefix == null ? null : Text('$countryPrefix '),
    inputFormatters: inputFormatters,
    onChanged: onChanged,
    validator: validator,
    textDirection: TextDirection.ltr,
  );
}

class AppCurrencyOption {
  const AppCurrencyOption(this.id, this.code);
  final int id;
  final String code;
}

class AppCurrencyField extends StatelessWidget {
  const AppCurrencyField({
    super.key,
    required this.label,
    this.labelAbove = false,
    required this.currencyCode,
    this.controller,
    this.inputFormatters = const [],
    this.hint,
    this.decimalPrecision = 2,
    this.errorText,
    this.enabled = true,
    this.readOnly = false,
    this.required = false,
    this.currencyAtStart = false,
    this.currencyChoices = const [],
    this.selectedCurrencyId,
    this.onCurrencyChanged,
    this.currencyTooltip,
    this.onChanged,
    this.validator,
    this.focusNode,
  });
  final List<TextInputFormatter> inputFormatters;
  final String label;
  final bool labelAbove;
  final String currencyCode;
  final TextEditingController? controller;
  final String? hint;
  final int decimalPrecision;
  final String? errorText;
  final bool enabled;
  final bool readOnly;
  final bool required;
  final bool currencyAtStart;
  final List<AppCurrencyOption> currencyChoices;
  final int? selectedCurrencyId;
  final ValueChanged<int>? onCurrencyChanged;
  final String? currencyTooltip;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    context.dependOnInheritedWidgetOfExactType<CurrencyDisplayScope>();
    String labelFor(int? id, String value) => CurrencyNames.byId(id, value);
    final displayCurrency = labelFor(selectedCurrencyId, currencyCode);
    final visibleChoices = currencyChoices.where((choice) {
      final code = CurrencyNames.codes[choice.id] ??
          CurrencyNames.knownCode(choice.code) ?? choice.code;
      return code.trim().toUpperCase() != 'IRR';
    }).toList();
    final canChoose =
        visibleChoices.isNotEmpty &&
        (visibleChoices.length > 1 ||
            !visibleChoices.any((choice) => choice.id == selectedCurrencyId)) &&
        onCurrencyChanged != null;
    final currencyPicker = canChoose
        ? PopupMenuButton<int>(
            tooltip: currencyTooltip ?? label,
            enabled: enabled && !readOnly,
            onSelected: onCurrencyChanged,
            itemBuilder: (_) => [
              for (final choice in visibleChoices)
                PopupMenuItem(
                  value: choice.id,
                  child: Text(labelFor(choice.id, choice.code)),
                ),
            ],
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 54, minHeight: 44),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    displayCurrency,
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  const Icon(Icons.arrow_drop_down, size: 18),
                ],
              ),
            ),
          )
        : null;
    return AppNumberField(
      useNumberPreferences: true,
      inputFormatters: inputFormatters,
      label: label,
      labelAbove: labelAbove,
      controller: controller,
      focusNode: focusNode,
      hint: hint,
      errorText: errorText,
      enabled: enabled,
      readOnly: readOnly,
      required: required,
      allowDecimal: true,
      decimalPrecision: decimalPrecision,
      prefix: !canChoose && currencyAtStart ? Text('$displayCurrency ') : null,
      suffixIcon:
          currencyPicker ??
          (currencyCode.isEmpty || currencyAtStart
              ? null
              : ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 128),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Center(
                      widthFactor: 1,
                      child: Text(
                        displayCurrency,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                    ),
                  ),
                )),
      onChanged: onChanged,
      validator: validator,
    );
  }
}

class AppSearchField extends StatefulWidget {
  // SearchPlusBar's text field sets a 50 px intrinsic minimum even when its
  // compact height argument is 44. Share the effective surface height with
  // controls placed beside the search field.
  static const double compactSurfaceHeight = 50;

  const AppSearchField({
    super.key,
    required this.hint,
    this.label,
    this.controller,
    this.focusNode,
    this.initialValue,
    this.onChanged,
    this.onSubmitted,
    this.onFilterPressed,
    this.debounce = const Duration(milliseconds: 300),
    this.enabled = true,
    this.readOnly = false,
    this.compact = false,
    this.autofocus = false,
    this.textStyle,
    this.hintStyle,
  });
  final String hint;
  final String? label;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? initialValue;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onFilterPressed;
  final Duration debounce;
  final bool enabled;
  final bool readOnly;
  final bool compact;
  final bool autofocus;
  final TextStyle? textStyle, hintStyle;

  @override
  State<AppSearchField> createState() => _AppSearchFieldState();
}

class _AppSearchFieldState extends State<AppSearchField> {
  TextEditingController? _ownedController;
  Timer? _timer;

  TextEditingController get _controller =>
      widget.controller ?? _ownedController!;

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _ownedController = TextEditingController(text: widget.initialValue);
    } else if (widget.initialValue != null && widget.controller!.text.isEmpty) {
      widget.controller!.text = widget.initialValue!;
    }
  }

  @override
  void didUpdateWidget(covariant AppSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      _timer?.cancel();
      if (widget.controller == null) {
        _ownedController = TextEditingController(
          text: oldWidget.controller?.text ?? widget.initialValue,
        );
      } else {
        _ownedController?.dispose();
        _ownedController = null;
      }
    }
    if (widget.controller != null ||
        widget.initialValue == oldWidget.initialValue) {
      return;
    }
    final next = widget.initialValue ?? '';
    if (_ownedController!.text == next) return;
    _ownedController!.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: next.length),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ownedController?.dispose();
    super.dispose();
  }

  void _changed(String value) {
    _timer?.cancel();
    if (widget.onChanged == null) return;
    if (widget.debounce == Duration.zero) {
      widget.onChanged!(value);
    } else {
      _timer = Timer(widget.debounce, () => widget.onChanged?.call(value));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final search = SearchTheme(
      data: SearchPlusThemeData(
        searchBarTheme: SearchBarThemeData(
          backgroundColor:
              theme.inputDecorationTheme.fillColor ?? theme.colorScheme.surface,
          focusedBackgroundColor:
              theme.inputDecorationTheme.fillColor ?? theme.colorScheme.surface,
          padding: const EdgeInsetsDirectional.only(
            start: AppSpacing.xs,
            end: AppSpacing.xs,
          ),
          borderColor:
              theme.inputDecorationTheme.enabledBorder?.borderSide.color ??
              theme.colorScheme.outlineVariant,
          focusedBorderColor:
              theme.inputDecorationTheme.focusedBorder?.borderSide.color ??
              theme.colorScheme.primary,
        ),
      ),
      child: SearchLocalizationsProvider(
        localizations: SearchLocalizations(
          clearSearchTooltip: l10n?.common_clear ?? 'Clear',
          filterSearchTooltip: l10n?.common_filter ?? 'Filter',
        ),
        child: SearchPlusBar(
          controller: _controller,
          focusNode: widget.focusNode,
          hintText: widget.hint,
          textStyle: widget.textStyle,
          hintStyle: widget.hintStyle,
          // Vazir's glyphs sit above the center of its 1.55 line box.
          // Bias the editable line within the shared compact/52 px search surface.
          contentPadding: const EdgeInsetsDirectional.only(top: AppSpacing.sm),
          onChanged: _changed,
          onSubmitted: widget.onSubmitted,
          onFilterPressed: widget.onFilterPressed,
          showDebounceIndicator: widget.debounce != Duration.zero,
          enabled: widget.enabled,
          readOnly: widget.readOnly,
          autofocus: widget.autofocus,
          elevation: 0,
          height: widget.compact ? AppSearchField.compactSurfaceHeight : 52,
          borderRadius: BorderRadius.circular(AppRadius.medium),
          backgroundColor:
              theme.inputDecorationTheme.fillColor ?? theme.colorScheme.surface,
        ),
      ),
    );
    if (widget.label == null) return search;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label!, style: theme.textTheme.labelMedium),
        const SizedBox(height: AppSpacing.xxs),
        search,
      ],
    );
  }
}
