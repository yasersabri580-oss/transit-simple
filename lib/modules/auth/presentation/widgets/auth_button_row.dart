import 'package:flutter/material.dart';

/// A row with a **secondary** (left) and **primary** (right) [ElevatedButton].
///
/// Used across auth pages for action pairs like Back/Next or Back/Register.
///
/// ### Theme compliance
/// Both buttons resolve colours exclusively from [ThemeData] — there is no
/// dependency on any Cubit, design-token file, or hardcoded colour. This
/// means the pair automatically adapts to light mode, dark mode, and any
/// branded colour scheme defined in the app's [MaterialApp.theme].
///
/// - Primary  → uses the default [ElevatedButton] style (i.e. [ColorScheme.primary]).
/// - Secondary → uses [ColorScheme.secondaryContainer] / [ColorScheme.onSecondaryContainer]
///   for a soft, clearly-subordinate appearance that doesn't compete with the
///   primary action.
class AuthButtonRow extends StatelessWidget {
  const AuthButtonRow({
    super.key,
    required this.primaryLabel,
    required this.secondaryLabel,
    this.onPrimary,
    this.onSecondary,
    this.height = 50.0,
  });

  final String primaryLabel;
  final String secondaryLabel;
  final VoidCallback? onPrimary;
  final VoidCallback? onSecondary;

  /// Height of both buttons in logical pixels.
  final double height;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        // Secondary action (Back / Cancel)
        Expanded(
          child: SizedBox(
            height: height,
            child: ElevatedButton(
              onPressed: onSecondary,
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.secondaryContainer,
                foregroundColor: colorScheme.onSecondaryContainer,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                secondaryLabel,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ),

        const SizedBox(width: 16),

        // Primary action (Next / Submit / Register)
        Expanded(
          child: SizedBox(
            height: height,
            child: ElevatedButton(
              onPressed: onPrimary,
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                primaryLabel,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
