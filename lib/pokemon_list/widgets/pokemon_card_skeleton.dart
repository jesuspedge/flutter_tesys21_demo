import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';

/// {@template pokemon_card_skeleton}
/// A placeholder card shown while Pokémon artwork/data loads.
///
/// Renders theme-colored blocks with a gentle opacity pulse — no external
/// shimmer dependency.
/// {@endtemplate}
class PokemonCardSkeleton extends StatelessWidget {
  /// {@macro pokemon_card_skeleton}
  const PokemonCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final blockColor = theme.colorScheme.onSurface.withValues(alpha: 0.12);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xs),
        child: AppShimmer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.topRight,
                child: AppSkeletonBlock(
                  width: 32,
                  height: 12,
                  color: blockColor,
                ),
              ),
              Expanded(
                child: Center(
                  child: AppSkeletonBlock(
                    width: 56,
                    height: 56,
                    color: blockColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Center(
                child: AppSkeletonBlock(
                  width: 64,
                  height: 12,
                  color: blockColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
