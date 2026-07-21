import 'package:equatable/equatable.dart';
import 'package:pokemon_repository/src/models/pokemon_summary.dart';

/// {@template pokemon_page}
/// A single page of [PokemonSummary] results, plus the metadata needed to
/// drive pagination in the UI.
/// {@endtemplate}
class PokemonPage extends Equatable {
  /// {@macro pokemon_page}
  const PokemonPage({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.totalCount,
    required this.hasMore,
  });

  /// The summaries contained in this page.
  final List<PokemonSummary> items;

  /// The zero-based index of this page.
  final int page;

  /// The maximum number of items per page.
  final int pageSize;

  /// The total number of items across all pages (after any search filter).
  final int totalCount;

  /// Whether at least one more page is available after this one.
  final bool hasMore;

  @override
  List<Object?> get props => [items, page, pageSize, totalCount, hasMore];
}
