import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../data/category_repository.dart';
import '../data/models/category_tree.dart';

final categoryRepositoryProvider = Provider(
  (ref) => CategoryRepository(ref.watch(dioProvider)),
);

final categoryTreeProvider = FutureProvider<List<CategoryNode>>((ref) async {
  final repo = ref.watch(categoryRepositoryProvider);
  return repo.getCategoryTree();
});

final subscribedIdsProvider = FutureProvider<List<String>>((ref) async {
  final repo = ref.watch(categoryRepositoryProvider);
  return repo.getSubscribedIds();
});

// For the subscription editing screen
class SubscriptionState {
  final Set<String> selectedIds;
  final bool isSaving;
  final String? error;
  final bool success;

  const SubscriptionState({
    this.selectedIds = const {},
    this.isSaving = false,
    this.error,
    this.success = false,
  });

  SubscriptionState copyWith({
    Set<String>? selectedIds,
    bool? isSaving,
    String? error,
    bool? success,
  }) =>
      SubscriptionState(
        selectedIds: selectedIds ?? this.selectedIds,
        isSaving: isSaving ?? this.isSaving,
        error: error,
        success: success ?? this.success,
      );
}

final subscriptionProvider =
    StateNotifierProvider<SubscriptionNotifier, SubscriptionState>(
  (ref) => SubscriptionNotifier(ref.watch(categoryRepositoryProvider), ref),
);

class SubscriptionNotifier extends StateNotifier<SubscriptionState> {
  final CategoryRepository _repo;
  final Ref _ref;

  SubscriptionNotifier(this._repo, this._ref) : super(const SubscriptionState()) {
    _loadInitial();
  }

  Future<void> _loadInitial() async {
    try {
      final ids = await _repo.getSubscribedIds();
      state = state.copyWith(selectedIds: ids.toSet());
    } catch (_) {}
  }

  void toggle(String id) {
    final updated = Set<String>.from(state.selectedIds);
    if (updated.contains(id)) {
      updated.remove(id);
    } else {
      updated.add(id);
    }
    state = state.copyWith(selectedIds: updated);
  }

  Future<void> save() async {
    state = state.copyWith(isSaving: true, error: null);
    try {
      await _repo.updateSubscriptions(state.selectedIds.toList());
      _ref.invalidate(subscribedIdsProvider);
      state = state.copyWith(isSaving: false, success: true);
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
    }
  }
}
