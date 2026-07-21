import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tesys21_demo/l10n/l10n.dart';
import 'package:flutter_tesys21_demo/pokemon_list/bloc/pokemon_list_bloc.dart';
import 'package:flutter_tesys21_demo/pokemon_list/widgets/widgets.dart';

/// {@template pokemon_list_view}
/// The Pokédex list screen: a title app bar, a persistent search/sort bar, and
/// a paginated grid of Pokémon.
///
/// Marked `@visibleForTesting` so tests can pump it directly with a mocked
/// [PokemonListBloc].
/// {@endtemplate}
@visibleForTesting
class PokemonListView extends StatelessWidget {
  /// {@macro pokemon_list_view}
  const PokemonListView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.all(AppSpacing.sm),
          child: AppLogo(),
        ),
        title: Text(l10n.appTitle),
        actions: const [AppSettingsActions()],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(64),
          child: PokemonSearchSortBar(),
        ),
      ),
      body: Container(
        padding: const EdgeInsets.all(AppSpacing.xs),
        color: context.theme.primaryColor,
        child: SafeArea(
          child: Container(
            decoration: BoxDecoration(
              color: context.theme.scaffoldBackgroundColor,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: BlocBuilder<PokemonListBloc, PokemonListState>(
              // Only picks which widget to show; PokemonGrid selects its own
              // data from the bloc.
              buildWhen: (previous, current) =>
                  previous.status != current.status ||
                  previous.pokemons.isEmpty != current.pokemons.isEmpty,
              builder: (context, state) => switch (state.status) {
                PokemonListStatus.loading when state.pokemons.isEmpty =>
                  const PokemonGridSkeleton(),
                PokemonListStatus.failure when state.pokemons.isEmpty =>
                  const PokemonListError(),
                _ =>
                  state.pokemons.isEmpty
                      ? PokemonListEmpty(message: l10n.emptyResults)
                      : const PokemonGrid(),
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Shown when a load fails and there is nothing to display. Reads the failure
/// message straight from [PokemonListBloc].
class PokemonListError extends StatelessWidget {
  /// {@macro pokemon_list_error}
  const PokemonListError({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final l10n = context.l10n;
    final message = context.select<PokemonListBloc, String?>(
      (bloc) => bloc.state.errorMessage,
    );

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 48, color: theme.colorScheme.error),
            const SizedBox(height: AppSpacing.sm),
            Text(
              message ?? l10n.genericError,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton(
              onPressed: () => context.read<PokemonListBloc>().add(
                const PokemonListStarted(),
              ),
              child: Text(l10n.retry),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shown when a search returns no Pokémon.
class PokemonListEmpty extends StatelessWidget {
  /// {@macro pokemon_list_empty}
  const PokemonListEmpty({required this.message, super.key});

  /// The empty-state message.
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;

    return Center(child: Text(message, style: theme.textTheme.bodyLarge));
  }
}
