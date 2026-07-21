import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tesys21_demo/pokemon_detail/cubit/pokemon_detail_cubit.dart';
import 'package:flutter_tesys21_demo/pokemon_detail/pokemon_detail_accent.dart';
import 'package:pokemon_repository/pokemon_repository.dart';

/// A [Hero.flightShuttleBuilder] that always flies the *source* hero's child.
///
/// The default builder flies the destination child, which on a forward push is
/// a still-loading network image — so the artwork appears to pop in only at the
/// end. Flying the source child (already painted in both directions) keeps the
/// transition seamless.
Widget flyFromSourceHero(
  BuildContext flightContext,
  Animation<double> animation,
  HeroFlightDirection flightDirection,
  BuildContext fromHeroContext,
  BuildContext toHeroContext,
) {
  final hero = fromHeroContext.widget as Hero;
  return hero.child;
}

/// {@template pokemon_image_pager}
/// The persistent header band: prev/next arrows flanking the Hero artwork, over
/// a two-tone background (accent on top, a rounded-top surface strip below).
///
/// The artwork is centered so ~3/4 of it sits over the accent band and ~1/4
/// dips onto the surface strip — which is drawn to match (and merge flush with)
/// the body panel, so the image appears to overlap into the body while staying
/// inside the app bar. Each arrow is hidden (keeping its space) when there is
/// no Pokémon in that direction.
///
/// Everything else it renders comes from the [PokemonDetailCubit] above it
/// (artwork, dex number, arrow availability) and the theme, so [height] is its
/// only argument.
/// {@endtemplate}
class PokemonImagePager extends StatelessWidget implements PreferredSizeWidget {
  /// {@macro pokemon_image_pager}
  const PokemonImagePager({required this.height, super.key});

  /// Sizes the pager from the ambient screen metrics.
  ///
  /// Use this when handing the pager to [AppBar.bottom]: it implements
  /// [PreferredSizeWidget], so the bar reserves exactly the height the pager
  /// goes on to paint.
  PokemonImagePager.forAppBar(BuildContext context, {super.key})
    : height = _totalHeightFor(context);

  /// Full pager height: the whole artwork plus a little breathing room below.
  final double height;

  @override
  Size get preferredSize => Size.fromHeight(height);

  /// The rendered height of the artwork: a share of the screen height, so short
  /// devices keep more room for the body below. Capped at 175 so anything from
  /// a regular phone upwards renders the header it always has.
  static double _totalHeightFor(BuildContext context) =>
      (context.height * 0.22).clamp(120.0, 175.0) + AppSpacing.sm;

  /// The artwork itself — [height] less the breathing room below it.
  double get _artworkHeight => height - AppSpacing.sm;

  /// Height of the accent band — 3/4 of the artwork sits above this line.
  double get _bandHeight => _artworkHeight * 3 / 4;

  /// Side inset of the surface strip, matching the body panel's accent framing.
  static const double _sideInset = AppSpacing.xs;

  @override
  Widget build(BuildContext context) {
    final artworkHeight = _artworkHeight;
    final bandHeight = _bandHeight;

    final accentColor = context.pokemonAccent;
    final foregroundColor = accentColor.onColor;
    final backgroundColor = context.theme.scaffoldBackgroundColor;

    final number = context.select<PokemonDetailCubit, int>(
      (cubit) => cubit.state.number,
    );
    final imageUrl = context.select<PokemonDetailCubit, String>((cubit) {
      final state = cubit.state;
      return state.pokemon?.imageUrl ?? pokemonArtworkUrl(state.number);
    });
    // Arrows only navigate once a Pokémon is loaded and settled.
    final canGoPrevious = context.select<PokemonDetailCubit, bool>(
      (cubit) => cubit.state.canNavigate && cubit.state.canGoPrevious,
    );
    final canGoNext = context.select<PokemonDetailCubit, bool>(
      (cubit) => cubit.state.canNavigate && cubit.state.canGoNext,
    );

    // The AppBar lays out its `bottom` with an unbounded height (it
    // shrink-wraps to the intrinsic size), so pin the pager to a definite
    // height for the inner Column's Expanded to resolve.
    return SizedBox(
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Two-tone background: accent band over a rounded-top surface strip.
          Column(
            children: [
              Container(height: bandHeight, color: accentColor),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: _sideInset),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: backgroundColor,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(AppRadius.lg),
                      ),
                    ),
                    child: const SizedBox(width: double.infinity),
                  ),
                ),
              ),
            ],
          ),
          // Faint logo watermark, kept within the accent band (top-right).
          Positioned(
            top: -80,
            right: -32,
            bottom: height - bandHeight,
            child: const IgnorePointer(
              child: AppLogo(opacity: 0.15),
            ),
          ),
          // Arrows, vertically centered within the accent band.
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: bandHeight,
            child: Row(
              children: [
                _NavArrow(
                  icon: Icons.chevron_left,
                  visible: canGoPrevious,
                  onPressed: context.read<PokemonDetailCubit>().previous,
                  color: foregroundColor,
                ),
                const Spacer(),
                _NavArrow(
                  icon: Icons.chevron_right,
                  visible: canGoNext,
                  onPressed: context.read<PokemonDetailCubit>().next,
                  color: foregroundColor,
                ),
              ],
            ),
          ),
          // Artwork, centered, straddling the band → surface boundary.
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Center(
              child: Hero(
                tag: 'pokemon-artwork-$number',
                flightShuttleBuilder: flyFromSourceHero,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: Image.network(
                    imageUrl,
                    key: ValueKey(imageUrl),
                    height: artworkHeight,
                    fit: BoxFit.contain,
                    loadingBuilder: (context, child, progress) {
                      if (progress == null) return child;
                      return SizedBox(height: artworkHeight);
                    },
                    errorBuilder: (context, error, stackTrace) => SizedBox(
                      height: artworkHeight,
                      child: Icon(
                        Icons.catching_pokemon,
                        size: 64,
                        color: foregroundColor,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A navigation arrow that reserves its footprint even when hidden, keeping the
/// artwork horizontally centered.
class _NavArrow extends StatelessWidget {
  const _NavArrow({
    required this.icon,
    required this.visible,
    required this.onPressed,
    required this.color,
  });

  final IconData icon;
  final bool visible;
  final VoidCallback onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) {
    if (!visible) return const SizedBox(width: 48);
    return IconButton(
      icon: Icon(icon),
      iconSize: 32,
      color: color,
      onPressed: onPressed,
    );
  }
}
