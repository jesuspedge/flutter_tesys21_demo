import 'package:app_core/app_core.dart';
import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tesys21_demo/l10n/l10n.dart';
import 'package:pokemon_repository/pokemon_repository.dart';

/// {@template pokemon_about_section}
/// The "About" block: three columns showing the Pokémon's weight, height, and
/// a few representative moves.
/// {@endtemplate}
class PokemonAboutSection extends StatelessWidget {
  /// {@macro pokemon_about_section}
  const PokemonAboutSection({required this.pokemon, super.key});

  /// The Pokémon whose measurements are shown.
  final Pokemon pokemon;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _AboutColumn(
              icon: Icons.shopping_bag_outlined,
              values: [
                l10n.detailWeightValue(
                  pokemon.weightInKilograms.toStringAsFixed(1),
                ),
              ],
              label: l10n.detailWeight,
            ),
          ),
          const _AboutDivider(),
          Expanded(
            child: _AboutColumn(
              icon: Icons.straighten_outlined,
              values: [
                l10n.detailHeightValue(
                  pokemon.heightInMeters.toStringAsFixed(1),
                ),
              ],
              label: l10n.detailHeight,
            ),
          ),
          const _AboutDivider(),
          Expanded(
            child: _AboutColumn(
              values: pokemon.moves.isEmpty
                  ? const ['-']
                  : [for (final move in pokemon.moves) move.titleCased],
              label: l10n.detailMoves,
            ),
          ),
        ],
      ),
    );
  }
}

/// A single label/values/icon column within [PokemonAboutSection].
///
/// [values] are stacked one per line, so the moves column can list several
/// while the measurement columns pass a single entry. The label is pinned to
/// the bottom so all three labels line up however tall the tallest column is.
class _AboutColumn extends StatelessWidget {
  const _AboutColumn({required this.values, required this.label, this.icon});

  final List<String> values;
  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;

    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Row(
          children: [
            if (icon != null) Icon(icon),
            Expanded(
              child: Column(
                children: [
                  for (final value in values)
                    Text(
                      value,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        Text(
          label,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// A thin vertical separator between about columns.
class _AboutDivider extends StatelessWidget {
  const _AboutDivider();

  @override
  Widget build(BuildContext context) {
    return VerticalDivider(
      width: 24,
      thickness: 1,
      color: context.colorScheme.outlineVariant,
    );
  }
}
