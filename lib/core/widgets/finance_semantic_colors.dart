import 'package:flutter/material.dart';
import 'package:transit/core/widgets/app_tokens.dart';
import 'package:transit/theme_builder/palettes/app_colors.dart';

/// Protected operation colors. Dark tints are composed against the approved
/// dark surface, independent of the selected decorative palette.
abstract final class FinanceSemanticPalette {
  static const blue = Color(0xff086bc9);
  // Preserve financial blue in dark mode independently of brand primary.
  static const darkBlue = Color(0xff7fa9ff);
  static const onDarkBlue = Color(0xff00265f);
  static const onBlue = Color(0xffffffff);
  static const ink = Color(0xff14213a);
  static const muted = Color(0xff657285);
  static const canvas = Color(0xfff4f6fa);
  static const surface = Color(0xfff5f9fd);
  static const red = Color(0xffb81325);
  static const green = Color(0xff08784d);
  static const purple = Color(0xff6818ba);
  static const gold = Color(0xff8a6800);
  static const teal = Color(0xff0f766e);
  static const indigo = Color(0xff4338ca);
  static const slate = Color(0xff475569);
  static const orange = Color(0xffad510c);
  static const paleRed = Color(0xfffff0f1);
  static const paleGreen = Color(0xffedf9f3);
  static const palePurple = Color(0xfff3edff);
  static const paleOrange = Color(0xfffff4e8);
  static const paleBlue = Color(0xffeaf4ff);
}

class FinanceSemanticColors {
  const FinanceSemanticColors(this.theme);
  final ThemeData theme;

  bool get dark => theme.brightness == Brightness.dark;
  Color get ink => dark ? DarkColors.onSurface : FinanceSemanticPalette.ink;
  Color get muted =>
      dark ? DarkColors.onSurfaceVariant : FinanceSemanticPalette.muted;
  Color get canvas =>
      dark ? theme.colorScheme.surface : FinanceSemanticPalette.canvas;
  Color get surface =>
      dark ? DarkColors.surfaceContainerHigh : FinanceSemanticPalette.surface;
  Color get card => dark ? DarkColors.surfaceContainerLow : Colors.white;
  Color get border =>
      dark ? DarkColors.outlineVariant : const Color(0xffe6edf5);
  Color get shadow => dark ? Colors.black26 : const Color(0x080d3874);
  Color get blue => dark ? FinanceSemanticPalette.darkBlue : FinanceSemanticPalette.blue;
  Color get onBlue => dark ? FinanceSemanticPalette.onDarkBlue : FinanceSemanticPalette.onBlue;
  Color _accent(Color light) =>
      dark ? Color.lerp(light, Colors.white, .32)! : light;
  Color _tint(Color light, Color accent) => dark
      ? Color.alphaBlend(
          accent.withValues(alpha: .17),
          DarkColors.surfaceContainerHigh,
        )
      : light;
  Color get red => _accent(FinanceSemanticPalette.red);
  Color get green => _accent(FinanceSemanticPalette.green);
  Color get purple => _accent(FinanceSemanticPalette.purple);
  Color get orange => _accent(FinanceSemanticPalette.orange);
  Color get paleRed => _tint(FinanceSemanticPalette.paleRed, red);
  Color get paleGreen => _tint(FinanceSemanticPalette.paleGreen, green);
  Color get palePurple => _tint(FinanceSemanticPalette.palePurple, purple);
  Color get paleOrange => _tint(FinanceSemanticPalette.paleOrange, orange);
  Color get paleBlue => _tint(FinanceSemanticPalette.paleBlue, blue);
  Color get balanceBackground => _tint(const Color(0xfffff1f2), red);
  Color get balanceBorder =>
      dark ? red.withValues(alpha: .22) : const Color(0xfff6dde0);
  Color get avatarBackground => _tint(const Color(0xffe2f1ff), blue);
  Color get avatarForeground => dark ? blue : const Color(0xff4d9fe9);

  Color readableOn(Color accent, Color background) =>
      AppDesignTheme.contrast(accent, background) >= 4.5 ? accent : ink;

  /// Use the same financial meaning in Accounts and operational records.
  /// The operation name is presentation metadata; balances remain authoritative.
  ({Color accent, Color surface, IconData icon}) operation(String operation) {
    final (accent, icon) = operationIdentity(operation);
    final color = accent == FinanceSemanticPalette.blue
        ? blue
        : _accent(accent);
    return (
      accent: color,
      surface: Color.alphaBlend(color.withValues(alpha: .11), card),
      icon: icon,
    );
  }

  /// Compact desktop table amount using the same identity as journal cards.
  /// Pass the already localized/formatted amount; never change ledger values.
  Widget tableAmount(
    String amount, {
    required String operation,
    bool inactive = false,
    bool showIcon = true,
  }) {
    final identity = this.operation(operation);
    final accent = inactive ? muted : identity.accent;
    final foreground = readableOn(accent, theme.colorScheme.surface);
    final label = Tooltip(
      message: amount,
      child: Text(
        amount,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: foreground,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
    if (!showIcon) return label;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(identity.icon, size: 18, color: foreground),
        const SizedBox(width: AppSpacing.xxs),
        Flexible(child: label),
      ],
    );
  }

  /// Leading operation icon beside a desktop row's primary label.
  Widget tableOperationLabel(
    String label, {
    required String operation,
    bool inactive = false,
  }) {
    final identity = this.operation(operation);
    final foreground = readableOn(
      inactive ? muted : identity.accent,
      theme.colorScheme.surface,
    );
    return Row(
      children: [
        Icon(identity.icon, size: 18, color: foreground),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall,
          ),
        ),
      ],
    );
  }

  static (Color, IconData) operationIdentity(String operation) =>
      switch (operation) {
        'payment' ||
        'salarySettlement' ||
        'mixedSalaryPayment' ||
        'expenseSettlement' ||
        'mixedExpensePayment' ||
        'refundReceipt' => (FinanceSemanticPalette.green, Icons.south_rounded),
        'receipt' || 'receive' || 'freightReceipt' || 'mixedFreightReceipt' ||
        'previousDetailReceipt' => (
          FinanceSemanticPalette.red,
          Icons.north_east_rounded,
        ),
        'salary' => (FinanceSemanticPalette.gold, Icons.badge_outlined),
        'damagePaid' => (FinanceSemanticPalette.gold, Icons.gpp_bad_outlined),
        'damageReceived' => (
          FinanceSemanticPalette.gold,
          Icons.verified_user_outlined,
        ),
        'expense' ||
        'driverExpense' ||
        'driverOwnExpense' ||
        'recoverableExpense' ||
        'contractorHire' ||
        'depositExpense' => (
          FinanceSemanticPalette.gold,
          Icons.receipt_long_outlined,
        ),
        'income' => (FinanceSemanticPalette.blue, Icons.trending_up_rounded),
        'driverAdvance' ||
        'customerAdvance' ||
        'advance' ||
        'customerDeposit' ||
        'applyAdvance' => (
          FinanceSemanticPalette.purple,
          Icons.account_balance_wallet_outlined,
        ),
        'driverReturn' ||
        'refundAdvance' ||
        'refundDeposit' => (FinanceSemanticPalette.purple, Icons.undo_rounded),
        'remittance' => (FinanceSemanticPalette.teal, Icons.send_outlined),
        'receiveRemittance' => (
          FinanceSemanticPalette.teal,
          Icons.download_outlined,
        ),
        'cancelRemittance' => (FinanceSemanticPalette.teal, Icons.undo_rounded),
        'ownerLoan' || 'loanGiven' => (
          FinanceSemanticPalette.indigo,
          Icons.handshake_outlined,
        ),
        'loanCollected' => (
          FinanceSemanticPalette.indigo,
          Icons.call_received_rounded,
        ),
        'loanRepaid' => (
          FinanceSemanticPalette.indigo,
          Icons.call_made_rounded,
        ),
        'previousBalanceDebtor' => (
          FinanceSemanticPalette.green, Icons.person_add_alt_1_outlined,
        ),
        'previousBalanceCreditor' => (
          FinanceSemanticPalette.red, Icons.person_remove_outlined,
        ),
        'opening' || 'ownerCapital' => (
          FinanceSemanticPalette.slate,
          Icons.account_balance_wallet_outlined,
        ),
        'transfer' => (FinanceSemanticPalette.slate, Icons.swap_horiz_rounded),
        _ => (FinanceSemanticPalette.blue, Icons.receipt_outlined),
      };
}
