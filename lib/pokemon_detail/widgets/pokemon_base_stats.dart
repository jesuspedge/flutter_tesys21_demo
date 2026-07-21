import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tesys21_demo/l10n/l10n.dart';
import 'package:flutter_tesys21_demo/pokemon_detail/widgets/pokemon_stat_bar.dart';
import 'package:pokemon_repository/pokemon_repository.dart';

/// {@template pokemon_base_stats}
/// The "Base Stats" section: a titled column of [PokemonStatBar] rows, one per
/// stat, tinted with the Pokémon's accent color.
/// {@endtemplate}
class PokemonBaseStats extends StatelessWidget {
  /// {@macro pokemon_base_stats}
  const PokemonBaseStats({
    required this.stats,
    required this.accentColor,
    super.key,
  });

  /// The Pokémon's base stats.
  final List<PokemonStat> stats;

  /// The accent color used to fill the stat bars.
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final l10n = context.l10n;

    return Column(
      children: [
        Text(
          l10n.detailBaseStats,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: accentColor.readableOn(theme.colorScheme.surface),
          ),
        ),
        for (final stat in stats)
          PokemonStatBar(
            label: switch (stat.name) {
              'hp' => l10n.statHp,
              'attack' => l10n.statAttack,
              'defense' => l10n.statDefense,
              'special-attack' => l10n.statSpecialAttack,
              'special-defense' => l10n.statSpecialDefense,
              'speed' => l10n.statSpeed,
              _ => stat.name,
            },
            value: stat.baseValue,
            color: accentColor,
          ),
      ],
    );
  }
}
