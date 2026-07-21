import 'package:app_core/app_core.dart';
import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';
import 'package:pokemon_repository/pokemon_repository.dart';

/// Height of the tinted strip along the card's bottom edge, sized to sit behind
/// the name label.
const double _nameStripHeight = 60;

/// {@template pokemon_card}
/// A single grid cell showing a Pokémon: its dex number (top-right), official
/// artwork (center), and name (bottom).
/// {@endtemplate}
class PokemonCard extends StatelessWidget {
  /// {@macro pokemon_card}
  const PokemonCard({required this.pokemon, super.key});

  /// The Pokémon summary rendered by this card.
  final PokemonSummary pokemon;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;

    return Card(
      child: Stack(
        alignment: AlignmentGeometry.bottomCenter,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.08),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppRadius.sm),
              ),
            ),
            child: const SizedBox(
              height: _nameStripHeight,
              width: double.infinity,
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(AppSpacing.xs),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: Text(
                    pokemon.formattedNumber,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: Hero(
                      tag: 'pokemon-artwork-${pokemon.number}',
                      // Fly the source (already-painted) child in both
                      // directions so the forward list → detail flight isn't a
                      // blank network image.
                      flightShuttleBuilder:
                          (
                            flightContext,
                            animation,
                            direction,
                            fromContext,
                            _,
                          ) => (fromContext.widget as Hero).child,
                      child: Image.network(
                        pokemon.imageUrl,
                        fit: BoxFit.contain,
                        loadingBuilder: (context, child, progress) {
                          if (progress == null) return child;
                          return _ArtworkPlaceholder(
                            color: theme.colorScheme.onSurface,
                          );
                        },
                        errorBuilder: (context, error, stackTrace) => Icon(
                          Icons.catching_pokemon,
                          size: 48,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xxs),
                  child: Text(
                    pokemon.name.capitalized,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A subtle circular placeholder shown while a card's artwork downloads.
class _ArtworkPlaceholder extends StatelessWidget {
  const _ArtworkPlaceholder({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        shape: BoxShape.circle,
      ),
    );
  }
}
