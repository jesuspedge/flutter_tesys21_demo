import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tesys21_demo/pokemon_list/widgets/pokemon_card_skeleton.dart';

/// {@template pokemon_grid_skeleton}
/// A full-screen grid of [PokemonCardSkeleton]s shown during the first load.
/// {@endtemplate}
class PokemonGridSkeleton extends StatelessWidget {
  /// {@macro pokemon_grid_skeleton}
  const PokemonGridSkeleton({this.itemCount = 12, super.key});

  /// The number of skeleton cards to render.
  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(AppSpacing.sm),
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: AppSpacing.sm,
        crossAxisSpacing: AppSpacing.sm,
        childAspectRatio: 0.78,
      ),
      itemCount: itemCount,
      itemBuilder: (context, index) => const PokemonCardSkeleton(),
    );
  }
}
