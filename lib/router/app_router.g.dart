// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_router.dart';

// **************************************************************************
// GoRouterGenerator
// **************************************************************************

List<RouteBase> get $appRoutes => [$pokedexRoute];

RouteBase get $pokedexRoute => GoRouteData.$route(
  path: '/',
  factory: $PokedexRoute._fromState,
  routes: [
    GoRouteData.$route(
      path: 'pokemon/:number',
      factory: $PokemonDetailRoute._fromState,
    ),
  ],
);

mixin $PokedexRoute on GoRouteData {
  static PokedexRoute _fromState(GoRouterState state) => const PokedexRoute();

  @override
  String get location => GoRouteData.$location('/');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $PokemonDetailRoute on GoRouteData {
  static PokemonDetailRoute _fromState(GoRouterState state) =>
      PokemonDetailRoute(number: int.parse(state.pathParameters['number']!));

  PokemonDetailRoute get _self => this as PokemonDetailRoute;

  @override
  String get location => GoRouteData.$location(
    '/pokemon/${Uri.encodeComponent(_self.number.toString())}',
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}
