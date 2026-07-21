import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tesys21_demo/l10n/l10n.dart';
import 'package:flutter_tesys21_demo/pokemon_list/bloc/pokemon_list_bloc.dart';
import 'package:pokemon_repository/pokemon_repository.dart';

/// {@template pokemon_search_sort_bar}
/// The persistent secondary app bar: a search field plus a sort menu.
///
/// Designed to sit in an [AppBar.bottom] slot.
/// {@endtemplate}
class PokemonSearchSortBar extends StatelessWidget {
  /// {@macro pokemon_search_sort_bar}
  const PokemonSearchSortBar({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.sm,
        0,
        AppSpacing.xs,
        AppSpacing.sm,
      ),
      child: Row(
        spacing: AppSpacing.md,
        children: [
          Expanded(
            child: TextField(
              onChanged: (value) => context.read<PokemonListBloc>().add(
                PokemonListSearchChanged(value),
              ),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                isDense: true,
                filled: true,
                hintText: l10n.searchHint,
                prefixIcon: const Icon(Icons.search),
              ),
              onTapOutside: (_) =>
                  FocusManager.instance.primaryFocus?.unfocus(),
              onSubmitted: (_) => FocusManager.instance.primaryFocus?.unfocus(),
            ),
          ),
          const _SortMenu(),
        ],
      ),
    );
  }
}

class _SortMenu extends StatelessWidget {
  const _SortMenu();

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final l10n = context.l10n;
    final currentSort = context.select<PokemonListBloc, PokemonSort>(
      (bloc) => bloc.state.sort,
    );

    return CircleAvatar(
      backgroundColor: theme.colorScheme.surface,
      child: PopupMenuButton<PokemonSort>(
        tooltip: l10n.sortTooltip,
        iconColor: theme.colorScheme.primary,
        // Style this menu as the red panel from the mockup, overriding the
        // global (surface-colored) popupMenuTheme just here.
        color: theme.colorScheme.primary,
        shape: const RoundedSuperellipseBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppRadius.lg)),
        ),
        icon: Icon(switch (currentSort) {
          PokemonSort.number => Icons.numbers,
          PokemonSort.name => Icons.sort_by_alpha_outlined,
        }),
        itemBuilder: (context) => [
          PopupMenuItem(
            enabled: false,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xxs),
              child: Text(
                l10n.sortByTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          PopupMenuItem<PokemonSort>(
            padding: EdgeInsets.zero,
            child: _SortMenuContent(
              currentSort: currentSort,
              onSortTapped: (sortSelected) => context
                  .read<PokemonListBloc>()
                  .add(PokemonListSortChanged(sortSelected)),
            ),
          ),
        ],
      ),
    );
  }
}

/// The styled sort-menu panel: a "Sort by:" header over a white card holding
/// the sort options.
class _SortMenuContent extends StatelessWidget {
  const _SortMenuContent({
    required this.currentSort,
    required this.onSortTapped,
  });

  final PokemonSort currentSort;
  final void Function(PokemonSort sortSelected) onSortTapped;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final sort in PokemonSort.values)
                  _SortOption(
                    sort: sort,
                    selected: sort == currentSort,
                    onSortTapped: onSortTapped,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A single tappable sort option: a red radio (filled when [selected]) and its
/// label. Returns the [PokemonSort] option tapped and closes the menu.
class _SortOption extends StatelessWidget {
  const _SortOption({
    required this.sort,
    required this.selected,
    required this.onSortTapped,
  });

  final PokemonSort sort;
  final bool selected;
  final void Function(PokemonSort sortSelected) onSortTapped;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final l10n = context.l10n;
    final label = switch (sort) {
      PokemonSort.number => l10n.sortByNumber,
      PokemonSort.name => l10n.sortByName,
    };

    return InkWell(
      onTap: () {
        onSortTapped(sort);
        Navigator.of(context).pop();
      },
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xs),
        child: Row(
          spacing: AppSpacing.xs,
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: theme.colorScheme.primary,
            ),
            Text(label, style: theme.textTheme.bodyLarge),
          ],
        ),
      ),
    );
  }
}
