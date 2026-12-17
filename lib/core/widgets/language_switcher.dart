import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:transit/core/extension/app_context_extension.dart';

import '../locale/language_cubit.dart';

/// A compact dropdown widget that lets the user switch the app language.
///
/// Wraps [LanguageCubit] to emit the new [Locale] immediately when the
/// user picks a language.
class LanguageSwitcher extends StatefulWidget {
  const LanguageSwitcher({super.key});

  @override
  State<LanguageSwitcher> createState() => _LanguageSwitcherState();
}

class _LanguageSwitcherState extends State<LanguageSwitcher> {


  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;
    final cubit = context.watch<LanguageCubit>();
    final currentCode = cubit.state.locale.languageCode;

    // Localized label → language code mapping.
    final languages = {
      l10n.lang_english: 'en',
      l10n.lang_dari: 'fa',
      l10n.lang_pashto: 'pa',
    };

    // Reverse lookup: languageCode → label
    final currentLabel = languages.entries
        .firstWhere(
          (e) => e.value == currentCode,
          orElse: () => MapEntry(l10n.lang_english, 'en'),
        )
        .key;

    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withAlpha(40),
        border: Border.all(color: colorScheme.outline),
        borderRadius: BorderRadius.circular(6),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: currentLabel,
          isExpanded: true,
          icon: Icon(
            Icons.arrow_drop_down,
            color: colorScheme.onSurfaceVariant,
          ),
          items: languages.keys
              .map(
                (label) => DropdownMenuItem<String>(
                  value: label,
                  child: Text(label, style: const TextStyle(fontSize: 14)),
                ),
              )
              .toList(),
          onChanged: (label) {
            if (label == null) return;
            final code = languages[label]!;
            context.read<LanguageCubit>().changeLanguage(code);
           
          },
        ),
      ),
    );
  }
}

/// A compact icon-button language switcher that cycles through all
/// supported languages.  Useful for placing inside an [AppBar].
class LanguageSwitcherIconButton extends StatelessWidget {
  const LanguageSwitcherIconButton({super.key});

  static const _order = ['en', 'fa', 'pa'];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.watch<LanguageCubit>();
    final current = cubit.state.locale.languageCode;

    final label = switch (current) {
      'fa' => l10n.lang_dari,
      'pa' => l10n.lang_pashto,
      _ => l10n.lang_english,
    };

    return TextButton.icon(
      onPressed: () {
        final idx = _order.indexOf(current);
        final next = _order[(idx + 1) % _order.length];
        context.read<LanguageCubit>().changeLanguage(next);
      },
      icon: const Icon(Icons.language),
      label: Text(label),
    );
  }
}
