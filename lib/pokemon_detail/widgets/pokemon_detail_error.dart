import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tesys21_demo/l10n/l10n.dart';
import 'package:flutter_tesys21_demo/pokemon_detail/cubit/pokemon_detail_cubit.dart';

/// {@template pokemon_detail_error}
/// Shown when a Pokémon fails to load, with a button that retries.
///
/// Reads the failure message straight from [PokemonDetailCubit].
/// {@endtemplate}
class PokemonDetailError extends StatelessWidget {
  /// {@macro pokemon_detail_error}
  const PokemonDetailError({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final l10n = context.l10n;
    final message = context.select<PokemonDetailCubit, String?>(
      (cubit) => cubit.state.errorMessage,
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
              onPressed: () => context.read<PokemonDetailCubit>().retry(),
              child: Text(l10n.retry),
            ),
          ],
        ),
      ),
    );
  }
}
