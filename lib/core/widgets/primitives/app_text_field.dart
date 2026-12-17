import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_tokens.dart';
import '../../preferences/currency_display.dart';
import 'number_presentation_input.dart';

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.controller,
    this.initialValue,
    this.hint,
    this.helperText,
    this.errorText,
    this.prefixIcon,
    this.prefix,
    this.suffixIcon,
    this.suffix,
    this.enabled = true,
    this.readOnly = false,
    this.labelAbove = false,
    this.required = false,
    this.validating = false,
    this.obscureText = false,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.enableInteractiveSelection = true,
    this.keyboardType,
    this.inputFormatters,
    this.maxLength,
    this.showCounter = true,
    this.minLines,
    this.maxLines = 1,
    this.textInputAction,
    this.focusNode,
    this.autofocus = false,
    this.onTap,
    this.onSubmitted,
    this.onChanged,
    this.validator,
    this.onSaved,
    this.autofillHints,
    this.semanticLabel,
    this.textDirection,
    this.numericPresentation = false,
  }) : assert(controller == null || initialValue == null);

  final String label;
  final TextEditingController? controller;
  final String? initialValue;
  final String? hint;
  final String? helperText;
  final String? errorText;
  final IconData? prefixIcon;
  final Widget? prefix;
  final Widget? suffixIcon;
  final Widget? suffix;
  final bool enabled;
  final bool readOnly;
  final bool labelAbove;
  final bool required;
  final bool validating;
  final bool obscureText,
      autocorrect,
      enableSuggestions,
      enableInteractiveSelection;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final int? maxLength;

  /// Keep length enforcement while omitting routine counters in compact forms.
  final bool showCounter;
  final int? minLines;
  final int? maxLines;
  final TextInputAction? textInputAction;
  final FocusNode? focusNode;
  final bool autofocus;
  final VoidCallback? onTap;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;
  final FormFieldSetter<String>? onSaved;
  final Iterable<String>? autofillHints;
  final String? semanticLabel;
  final TextDirection? textDirection;
  /// Opt in for true numerical values, never identifiers or phone numbers.
  final bool numericPresentation;

  @override
  Widget build(BuildContext context) {
    final scope = numericPresentation
        ? context.dependOnInheritedWidgetOfExactType<CurrencyDisplayScope>()
        : null;
    if (scope != null) {
      return NumberPresentationInput(
        preferences: scope.state.numberDisplay,
        controller: controller,
        initialValue: initialValue,
        focusNode: focusNode,
        formatters: inputFormatters,
        onChanged: onChanged,
        validator: validator,
        onSubmitted: onSubmitted,
        onSaved: onSaved,
        builder: (context, input) => _buildField(context,
          controller: input.controller,
          focusNode: input.focusNode,
          inputFormatters: input.formatters,
          onChanged: input.onChanged,
          validator: input.validator,
          onSubmitted: input.onSubmitted,
          onSaved: input.onSaved,
        ),
      );
    }
    return _buildField(context, controller: controller, initialValue: initialValue,
        focusNode: focusNode, inputFormatters: inputFormatters,
        onChanged: onChanged, validator: validator, onSubmitted: onSubmitted,
        onSaved: onSaved);
  }

  Widget _buildField(BuildContext context, {
    TextEditingController? controller,
    String? initialValue,
    FocusNode? focusNode,
    List<TextInputFormatter>? inputFormatters,
    ValueChanged<String>? onChanged,
    FormFieldValidator<String>? validator,
    ValueChanged<String>? onSubmitted,
    FormFieldSetter<String>? onSaved,
  }) {
    final cs = Theme.of(context).colorScheme;
    final design = AppDesignTheme.of(context);
    final effectiveLabel = required ? '$label *' : label;
    final field = TextFormField(
      controller: controller,
      initialValue: initialValue,
      enabled: enabled,
      readOnly: readOnly,
      obscureText: obscureText,
      autocorrect: autocorrect,
      enableSuggestions: enableSuggestions,
      enableInteractiveSelection: enableInteractiveSelection,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      maxLength: maxLength,
      minLines: minLines,
      maxLines: maxLines,
      textInputAction: textInputAction,
      focusNode: focusNode,
      autofocus: autofocus,
      onTap: onTap,
      onFieldSubmitted: onSubmitted,
      onChanged: onChanged,
      validator: validator,
      onSaved: onSaved,
      autofillHints: autofillHints,
      textDirection: textDirection,
      decoration: InputDecoration(
        labelText: labelAbove ? null : effectiveLabel,
        helperMaxLines: 3,
        errorMaxLines: 3,
        hintText: hint,
        helperText: helperText,
        errorText: errorText,
        counterText: showCounter ? null : '',
        isDense: labelAbove ? true : null,
        constraints: labelAbove
            ? BoxConstraints(minHeight: design.config.controlHeight)
            : null,
        prefixIcon: prefixIcon == null ? null : Icon(prefixIcon),
        prefix: prefix,
        suffix: suffix,
        suffixIcon: validating
            ? const Padding(
                padding: EdgeInsets.all(13),
                child: SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            : suffixIcon,
        filled: true,
        fillColor: readOnly ? cs.surfaceContainerLow : null,
      ),
    );
    return Semantics(
      label: semanticLabel ?? effectiveLabel,
      textField: true,
      readOnly: readOnly,
      enabled: enabled,
      child: labelAbove
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  effectiveLabel,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                SizedBox(height: design.fieldSpacing(AppSpacing.xxs * 1.5)),
                field,
              ],
            )
          : field,
    );
  }
}
