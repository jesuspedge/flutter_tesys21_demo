import 'package:flutter/widgets.dart';
import 'package:flutter_tesys21_demo/pokemon_detail/pokemon_detail.dart';
import 'package:flutter_tesys21_demo/pokemon_list/pokemon_list.dart';
import 'package:go_router/go_router.dart';

part 'app_router.g.dart';

/// The application's route configuration.
final GoRouter appRouter = GoRouter(routes: $appRoutes);

/// The root route, showing the Pokédex list.
@TypedGoRoute<PokedexRoute>(
  path: '/',
  routes: [
    TypedGoRoute<PokemonDetailRoute>(path: 'pokemon/:number'),
  ],
)
@immutable
class PokedexRoute extends GoRouteData with $PokedexRoute {
  /// {@macro pokedex_route}
  const PokedexRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const PokemonListPage();
}

/// The Pokémon detail route, keyed by national dex [number].
@immutable
class PokemonDetailRoute extends GoRouteData with $PokemonDetailRoute {
  /// {@macro pokemon_detail_route}
  const PokemonDetailRoute({required this.number});

  /// The national dex number of the Pokémon to show.
  final int number;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      PokemonDetailPage(number: number);
}
