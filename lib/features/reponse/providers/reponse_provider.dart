import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../data/reponse_repository.dart';
import '../data/models/reponse_request.dart';
import '../../feed/data/models/demande_summary.dart';

final reponseRepositoryProvider = Provider(
  (ref) => ReponseRepository(ref.watch(dioProvider)),
);

// Submit/update response state
class ReponseSubmitState {
  final bool isLoading;
  final String? error;
  final bool success;

  const ReponseSubmitState({
    this.isLoading = false,
    this.error,
    this.success = false,
  });
}

final reponseSubmitProvider =
    StateNotifierProvider.family<ReponseSubmitNotifier, ReponseSubmitState, String>(
  (ref, demandeId) => ReponseSubmitNotifier(
    ref.watch(reponseRepositoryProvider),
    demandeId,
  ),
);

class ReponseSubmitNotifier extends StateNotifier<ReponseSubmitState> {
  final ReponseRepository _repo;
  final String _demandeId;

  ReponseSubmitNotifier(this._repo, this._demandeId)
      : super(const ReponseSubmitState());

  Future<void> submit(ReponseRequest request) async {
    state = const ReponseSubmitState(isLoading: true);
    try {
      await _repo.submitReponse(_demandeId, request);
      state = const ReponseSubmitState(success: true);
    } catch (e) {
      state = ReponseSubmitState(error: e.toString());
    }
  }

  Future<void> update(ReponseRequest request) async {
    state = const ReponseSubmitState(isLoading: true);
    try {
      await _repo.updateReponse(_demandeId, request);
      state = const ReponseSubmitState(success: true);
    } catch (e) {
      state = ReponseSubmitState(error: e.toString());
    }
  }

  void reset() => state = const ReponseSubmitState();
}

// My responses list
final myReponsesProvider = FutureProvider<List<DemandeSummary>>((ref) async {
  final repo = ref.watch(reponseRepositoryProvider);
  final result = await repo.getMyReponses();
  return result.content;
});
