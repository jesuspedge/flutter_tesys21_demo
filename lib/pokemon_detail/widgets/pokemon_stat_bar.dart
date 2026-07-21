import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';

/// {@template pokemon_stat_bar}
/// A single base-stat row: a label, its numeric value, and a horizontal bar
/// graph scaled against the maximum possible base stat.
///
/// The value counts up and the bar fills with a short animation whenever the
/// value changes (or the row first appears).
/// {@endtemplate}
class PokemonStatBar extends StatelessWidget {
  /// {@macro pokemon_stat_bar}
  const PokemonStatBar({
    required this.label,
    required this.value,
    required this.color,
    super.key,
  });

  /// The localized stat label (e.g. "HP", "Sp. Atk").
  final String label;

  /// The base value of the stat.
  final int value;

  /// The accent color used to fill the bar.
  final Color color;

  /// The highest base stat any Pokémon reaches, used to scale the bar.
  static const _maxStat = 255.0;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: value.toDouble()),
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOutCubic,
        builder: (context, animatedValue, _) => Row(
          children: [
            SizedBox(
              width: 52,
              child: Text(
                label,
                textAlign: TextAlign.right,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            const _StatDivider(),
            SizedBox(
              width: 32,
              child: Text(
                '${animatedValue.round()}',
                textAlign: TextAlign.left,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Expanded(
              child: LinearProgressIndicator(
                value: (animatedValue / _maxStat).clamp(0.0, 1.0),
                minHeight: 8,
                backgroundColor: color.withValues(alpha: 0.15),
                valueColor: AlwaysStoppedAnimation<Color>(color),
                borderRadius: BorderRadius.circular(AppRadius.xs),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider();

  @override
  Widget build(BuildContext context) {
    // VerticalDivider has no intrinsic height; inside a centered Row with an
    // unbounded vertical constraint it collapses to nothing. Give it a height.
    return SizedBox(
      height: 18,
      child: VerticalDivider(
        width: 10,
        thickness: 1,
        color: context.colorScheme.outlineVariant,
      ),
    );
  }
}
