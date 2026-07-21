import 'package:app_ui/src/spacing/app_radius.dart';
import 'package:flutter/material.dart';

/// {@template app_skeleton_block}
/// A single placeholder block used to build loading skeletons.
///
/// Rectangular blocks use [AppRadius.sm]; pass [BoxShape.circle] for round
/// placeholders (e.g. an avatar or artwork slot). Pair with `AppShimmer` for
/// the pulse animation.
/// {@endtemplate}
class AppSkeletonBlock extends StatelessWidget {
  /// {@macro app_skeleton_block}
  const AppSkeletonBlock({
    required this.width,
    required this.height,
    required this.color,
    this.shape = BoxShape.rectangle,
    super.key,
  });

  /// The block width.
  final double width;

  /// The block height.
  final double height;

  /// The block fill color (typically a low-opacity `onSurface`).
  final Color color;

  /// The block shape; rectangles are rounded with [AppRadius.sm].
  final BoxShape shape;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        shape: shape,
        borderRadius: shape == BoxShape.rectangle
            ? BorderRadius.circular(AppRadius.sm)
            : null,
      ),
    );
  }
}
