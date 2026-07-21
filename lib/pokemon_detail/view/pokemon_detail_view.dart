import 'package:app_core/app_core.dart';
import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tesys21_demo/l10n/l10n.dart';
import 'package:flutter_tesys21_demo/pokemon_detail/cubit/pokemon_detail_cubit.dart';
import 'package:flutter_tesys21_demo/pokemon_detail/pokemon_detail_accent.dart';
import 'package:flutter_tesys21_demo/pokemon_detail/widgets/widgets.dart';
import 'package:pokemon_repository/pokemon_repository.dart';

/// {@template pokemon_detail_view}
/// The Pokémon detail screen: a type-tinted app bar, a persistent artwork pager
/// with prev/next arrows, and a scrollable body (types, about, description, and
/// base stats).
///
/// The header (app bar + artwork Hero) renders as soon as a dex number is known
/// — before the detail finishes loading — so the list → detail Hero flight has
/// a destination to fly to. The body swaps between skeleton, error, and
/// content.
///
/// Marked `@visibleForTesting` so tests can pump it directly with a mocked
/// [PokemonDetailCubit].
/// {@endtemplate}
@visibleForTesting
class PokemonDetailView extends StatelessWidget {
  /// {@macro pokemon_detail_view}
  const PokemonDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PokemonDetailCubit, PokemonDetailState>(
      builder: (context, state) => _DetailScaffold(state: state),
    );
  }
}

/// The detail scaffold. Handles the loading (no pokemon yet), error, and
/// success states while always showing the artwork header for a seamless Hero
/// flight.
class _DetailScaffold extends StatelessWidget {
  const _DetailScaffold({required this.state});

  final PokemonDetailState state;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final pokemon = state.pokemon;

    // Until the types are known, this tints the header with the app's primary
    // color.
    final accent = context.pokemonAccent;
    final onAccent = accent.onColor;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: accent,
        foregroundColor: onAccent,
        title: Text(pokemon == null ? '' : pokemon.name.capitalized),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Text(
                pokemon?.formattedNumber ?? '#${state.number.padZeros()}',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: onAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
        bottom: PokemonImagePager.forAppBar(context),
      ),
      // Sides/bottom framed with accent; the top is flush so the body panel
      // continues the pager's surface strip as one seamless panel.
      body: Container(
        color: accent,
        padding: const EdgeInsets.only(
          left: AppSpacing.xs,
          right: AppSpacing.xs,
          bottom: AppSpacing.xs,
        ),
        child: SafeArea(
          top: false,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(AppRadius.lg),
              ),
            ),
            child: _DetailBody(state: state, accent: accent),
          ),
        ),
      ),
    );
  }
}

/// The body region: error, skeleton, or the animated content column.
class _DetailBody extends StatelessWidget {
  const _DetailBody({required this.state, required this.accent});

  final PokemonDetailState state;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final pokemon = state.pokemon;

    if (pokemon == null) {
      return state.status == PokemonDetailStatus.failure
          ? const PokemonDetailError()
          : const PokemonDetailSkeleton();
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: Offset.zero,
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      ),
      child: _DetailContent(
        key: ValueKey(pokemon.number),
        pokemon: pokemon,
        accent: accent,
      ),
    );
  }
}

/// The scrollable content for a loaded Pokémon, filling the available height so
/// the surface panel always reaches the bottom of the screen.
class _DetailContent extends StatelessWidget {
  const _DetailContent({
    required this.pokemon,
    required this.accent,
    super.key,
  });

  final Pokemon pokemon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final l10n = context.l10n;

    return Padding(
      padding: const EdgeInsets.only(
        left: AppSpacing.md,
        right: AppSpacing.md,
        bottom: AppSpacing.md,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              spacing: AppSpacing.lg,
              children: [
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    for (final type in pokemon.types)
                      PokemonTypeChip(type: type),
                  ],
                ),
                Text(
                  l10n.detailAbout,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: accent.readableOn(theme.colorScheme.surface),
                  ),
                ),
                PokemonAboutSection(pokemon: pokemon),
                Text(
                  pokemon.descriptionFor(context.languageCode),
                  style: theme.textTheme.bodyMedium,
                ),
                PokemonBaseStats(stats: pokemon.stats, accentColor: accent),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
