import 'package:flutter/material.dart';

import '../app_tokens.dart';
import 'app_surfaces.dart';

class AppLoading extends StatelessWidget {
  const AppLoading({super.key, this.label, this.compact = false});
  final String? label;
  final bool compact;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    liveRegion: true,
    child: Center(
      child: Padding(
        padding: EdgeInsets.all(compact ? AppSpacing.xs : AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: compact ? 22 : 32,
              child: const CircularProgressIndicator(strokeWidth: 2.5),
            ),
            if (label != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(label!, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ],
        ),
      ),
    ),
  );
}

class AppSkeleton extends StatefulWidget {
  const AppSkeleton({
    super.key,
    this.width = double.infinity,
    this.height = 16,
    this.borderRadius = AppRadius.small,
  });
  final double width;
  final double height;
  final double borderRadius;

  @override
  State<AppSkeleton> createState() => _AppSkeletonState();
}

class _AppSkeletonState extends State<AppSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final period = AppDesignTheme.of(context).motion(context, 1100);
    if (period == Duration.zero) {
      _controller.stop();
    } else if (_controller.duration != period || !_controller.isAnimating) {
      _controller.duration = period;
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    if (!_controller.isAnimating) {
      return _box(cs.surfaceContainerHighest);
    }
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) => _box(
        Color.lerp(
          cs.surfaceContainerHigh,
          cs.surfaceContainerHighest,
          _controller.value,
        )!,
      ),
    );
  }

  Widget _box(Color color) => ExcludeSemantics(
    child: Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(widget.borderRadius),
      ),
    ),
  );
}

class AppSkeletonCard extends StatelessWidget {
  const AppSkeletonCard({super.key});

  @override
  Widget build(BuildContext context) => const AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSkeleton(width: 180, height: 18),
        SizedBox(height: AppSpacing.sm),
        AppSkeleton(height: 14),
        SizedBox(height: AppSpacing.xs),
        AppSkeleton(width: 240, height: 14),
      ],
    ),
  );
}

class AppSkeletonTableRow extends StatelessWidget {
  const AppSkeletonTableRow({super.key, this.columns = 4, this.height = 48});

  final int columns;
  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: Row(
      children: List.generate(
        columns,
        (index) => Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: AppSkeleton(height: index == 0 ? 16 : 12),
          ),
        ),
      ),
    ),
  );
}
