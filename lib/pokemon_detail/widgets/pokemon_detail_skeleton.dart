import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';

/// {@template pokemon_detail_skeleton}
/// A full-screen placeholder shown while the first Pokémon loads.
///
/// Renders theme-colored blocks with a gentle opacity pulse — matching the
/// list feature's skeleton style, with no external shimmer dependency.
/// {@endtemplate}
class PokemonDetailSkeleton extends StatelessWidget {
  /// {@macro pokemon_detail_skeleton}
  const PokemonDetailSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final blockColor =
        context.colorScheme.onSurface.withValues(alpha: 0.12);

    return AppShimmer(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: AppSkeletonBlock(
                width: 140,
                height: 140,
                color: blockColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Center(
              child: Wrap(
                spacing: AppSpacing.xs,
                children: [
                  AppSkeletonBlock(width: 72, height: 28, color: blockColor),
                  AppSkeletonBlock(width: 72, height: 28, color: blockColor),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                for (var i = 0; i < 3; i++) ...[
                  Expanded(
                    child: Center(
                      child: AppSkeletonBlock(
                        width: 56,
                        height: 16,
                        color: blockColor,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            AppSkeletonBlock(
              width: double.infinity,
              height: 14,
              color: blockColor,
            ),
            const SizedBox(height: AppSpacing.xs),
            AppSkeletonBlock(
              width: double.infinity,
              height: 14,
              color: blockColor,
            ),
            const SizedBox(height: AppSpacing.xs),
            AppSkeletonBlock(width: 200, height: 14, color: blockColor),
            const SizedBox(height: AppSpacing.lg),
            for (var i = 0; i < 6; i++) ...[
              AppSkeletonBlock(
                width: double.infinity,
                height: 12,
                color: blockColor,
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ],
        ),
      ),
    );
  }
}
