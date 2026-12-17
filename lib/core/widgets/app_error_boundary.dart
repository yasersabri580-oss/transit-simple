import 'package:flutter/material.dart';
import 'app_tokens.dart';

/// Installs one localized fallback for Flutter build failures. The existing
/// FlutterError.onError handler remains responsible for reporting details.
class AppErrorBoundary extends StatefulWidget {
  const AppErrorBoundary({super.key, required this.builder, this.showBack = true});

  final WidgetBuilder builder;
  /// Embedded sections can retry locally without offering to pop the route.
  final bool showBack;

  static void installFallback() {
    ErrorWidget.builder = (details) => const _AppBuildErrorFallback();
  }

  @override
  State<AppErrorBoundary> createState() => _AppErrorBoundaryState();
}

class _AppErrorBoundaryState extends State<AppErrorBoundary> {
  int _attempt = 0;

  void retry() => setState(() => _attempt++);

  @override
  Widget build(BuildContext context) => KeyedSubtree(
    key: ValueKey(_attempt),
    child: Builder(builder: widget.builder),
  );
}

class _AppBuildErrorFallback extends StatelessWidget {
  const _AppBuildErrorFallback();

  @override
  Widget build(BuildContext context) {
    final language = Localizations.maybeLocaleOf(context)?.languageCode ?? 'en';
    final title = switch (language) {
      'fa' => 'این بخش باز نشد',
      'ps' || 'pa' => 'دا برخه پرانیستل نه شوه',
      _ => 'This section could not open',
    };
    final retry = switch (language) {
      'fa' => 'دوباره تلاش کنید',
      'ps' || 'pa' => 'بیا هڅه وکړئ',
      _ => 'Try again',
    };
    final back = switch (language) {
      'fa' => 'بازگشت',
      'ps' || 'pa' => 'بېرته',
      _ => 'Back',
    };
    final boundary = context.findAncestorStateOfType<_AppErrorBoundaryState>();
    return Material(
      color: Theme.of(context).colorScheme.surface,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              alignment: WrapAlignment.center,
              children: [
                if (boundary != null)
                  TextButton(onPressed: boundary.retry, child: Text(retry)),
                if (boundary?.widget.showBack ?? true) TextButton(
                  onPressed: () => Navigator.maybePop(context),
                  child: Text(back),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
