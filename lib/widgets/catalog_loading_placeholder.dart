import 'package:flutter/material.dart';

/// Lightweight shimmer-ish placeholder rows (bonus spec) without third-party deps.
class CatalogLoadingPlaceholder extends StatelessWidget {
  final int tileCount;

  const CatalogLoadingPlaceholder({super.key, this.tileCount = 6});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      itemCount: tileCount,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              const _PulseBox(
                width: 72,
                height: 72,
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _PulseBox(
                      height: 16,
                      width: double.infinity,
                      borderRadius: BorderRadius.circular(8),
                      color: theme.dividerColor,
                    ),
                    const SizedBox(height: 8),
                    _PulseBox(
                      height: 14,
                      width: 140,
                      borderRadius: BorderRadius.circular(8),
                      color: theme.dividerColor,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Two-column-ish grid placeholders for product browse.
class CatalogGridShimmer extends StatelessWidget {
  const CatalogGridShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.7,
      ),
      itemCount: 6,
      itemBuilder: (context, i) => const _PulseBox(
        width: double.infinity,
        height: double.infinity,
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
    );
  }
}

final class _PulseBox extends StatefulWidget {
  final double width;
  final double height;
  final BorderRadius borderRadius;
  final Color? color;

  const _PulseBox({
    required this.width,
    required this.height,
    required this.borderRadius,
    this.color,
  });

  @override
  State<_PulseBox> createState() => _PulseBoxState();
}

class _PulseBoxState extends State<_PulseBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).colorScheme.surfaceContainerHighest;
    final c = widget.color ?? base;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = CurvedAnimation(
          parent: _controller,
          curve: Curves.easeInOut,
        ).value;
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: widget.borderRadius,
            color: Color.lerp(base, c.withValues(alpha: 0.6), t),
          ),
        );
      },
    );
  }
}
