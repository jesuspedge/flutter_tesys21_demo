import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tesys21_demo/theme/pokemon_type_x.dart';
import 'package:pokemon_repository/pokemon_repository.dart';

/// {@template pokemon_type_chip}
/// A pill showing a single Pokémon type, colored with that type's brand color.
/// {@endtemplate}
class PokemonTypeChip extends StatelessWidget {
  /// {@macro pokemon_type_chip}
  const PokemonTypeChip({required this.type, super.key});

  /// The type rendered by this chip.
  final PokemonType type;

  @override
  Widget build(BuildContext context) {
    final color = type.color;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        type.label,
        style: context.textTheme.labelMedium?.copyWith(
          color: color.onColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
