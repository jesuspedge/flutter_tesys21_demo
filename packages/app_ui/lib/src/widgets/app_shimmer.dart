import 'package:flutter/material.dart';

/// {@template app_shimmer}
/// Wraps [child] in a gentle opacity pulse, used to animate loading skeletons
/// without an external shimmer dependency.
/// {@endtemplate}
class AppShimmer extends StatefulWidget {
  /// {@macro app_shimmer}
  const AppShimmer({required this.child, super.key});

  /// The content to pulse (typically a tree of `AppSkeletonBlock`s).
  final Widget child;

  @override
  State<AppShimmer> createState() => _AppShimmerState();
}

class _AppShimmerState extends State<AppShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  late final Animation<double> _opacity =
      Tween<double>(begin: 0.35, end: 0.85).animate(
    CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(opacity: _opacity, child: widget.child);
  }
}
