import 'package:flutter/material.dart';
import 'package:transit/core/widgets/compound/app_feedback_states.dart';

/// Backwards-compatible adapter to the shared [AppEmptyState].
class EmptyStateWidget extends StatelessWidget {
  const EmptyStateWidget({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.onClearFilters,
    required this.clearFiltersLabel,
    this.verticalPadding = 48,
    this.onRefresh,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onClearFilters;
  final String clearFiltersLabel;
  final double verticalPadding;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: EdgeInsets.symmetric(vertical: verticalPadding),
      child: AppEmptyState(
        icon: icon,
        title: title,
        message: subtitle,
        actionLabel: onClearFilters == null ? null : clearFiltersLabel,
        onAction: onClearFilters,
      ),
    );
    if (onRefresh == null) return content;
    return RefreshIndicator(
      onRefresh: onRefresh!,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: content,
      ),
    );
  }
}
