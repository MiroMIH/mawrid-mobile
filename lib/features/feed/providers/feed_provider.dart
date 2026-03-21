import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../data/feed_repository.dart';
import '../data/models/demande_summary.dart';

final feedRepositoryProvider = Provider(
  (ref) => FeedRepository(ref.watch(dioProvider)),
);

// Feed filter state
class FeedFilter {
  final String? wilaya;
  final String sortBy; // score | deadline | date

  const FeedFilter({this.wilaya, this.sortBy = 'score'});

  FeedFilter copyWith({String? wilaya, String? sortBy}) => FeedFilter(
        wilaya: wilaya ?? this.wilaya,
        sortBy: sortBy ?? this.sortBy,
      );

  FeedFilter clearWilaya() => FeedFilter(sortBy: sortBy);
}

final feedFilterProvider = StateProvider((ref) => const FeedFilter());

// Paginated feed
class FeedState {
  final List<DemandeSummary> items;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMore;
  final String? error;
  final int currentPage;

  const FeedState({
    this.items = const [],
    this.isLoading = false,
    this.isLoadingMore = false,
    this.hasMore = true,
    this.error,
    this.currentPage = 0,
  });

  FeedState copyWith({
    List<DemandeSummary>? items,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasMore,
    String? error,
    int? currentPage,
  }) =>
      FeedState(
        items: items ?? this.items,
        isLoading: isLoading ?? this.isLoading,
        isLoadingMore: isLoadingMore ?? this.isLoadingMore,
        hasMore: hasMore ?? this.hasMore,
        error: error,
        currentPage: currentPage ?? this.currentPage,
      );
}

final feedProvider = StateNotifierProvider<FeedNotifier, FeedState>(
  (ref) {
    final repo = ref.watch(feedRepositoryProvider);
    final filter = ref.watch(feedFilterProvider);
    return FeedNotifier(repo, filter);
  },
);

class FeedNotifier extends StateNotifier<FeedState> {
  final FeedRepository _repo;
  final FeedFilter _filter;

  FeedNotifier(this._repo, this._filter) : super(const FeedState()) {
    load();
  }

  Future<void> load() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final result = await _repo.getFeed(
        page: 0,
        wilaya: _filter.wilaya,
        sortBy: _filter.sortBy == 'score' ? null : _filter.sortBy,
      );
      state = FeedState(
        items: result.content,
        hasMore: result.page + 1 < result.totalPages,
        currentPage: 0,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadMore() async {
    if (state.isLoadingMore || !state.hasMore) return;
    state = state.copyWith(isLoadingMore: true);
    try {
      final nextPage = state.currentPage + 1;
      final result = await _repo.getFeed(
        page: nextPage,
        wilaya: _filter.wilaya,
        sortBy: _filter.sortBy == 'score' ? null : _filter.sortBy,
      );
      state = state.copyWith(
        items: [...state.items, ...result.content],
        isLoadingMore: false,
        hasMore: nextPage + 1 < result.totalPages,
        currentPage: nextPage,
      );
    } catch (e) {
      state = state.copyWith(isLoadingMore: false, error: e.toString());
    }
  }

  Future<void> refresh() => load();
}

final demandeDetailProvider =
    FutureProvider.family<DemandeSummary, String>((ref, id) async {
  final repo = ref.watch(feedRepositoryProvider);
  return repo.getFeedDetail(id);
});
