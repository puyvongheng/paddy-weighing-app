import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/database_provider.dart';
import '../data/weighing_repository.dart';
import '../domain/weighing_controller.dart';
import '../domain/weighing_session_model.dart';

final weighingRepositoryProvider = Provider<WeighingRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return WeighingRepository(db);
});

final weighingControllerProvider =
    StateNotifierProvider<WeighingController, WeighingSessionState>((ref) {
  return WeighingController();
});

final allSessionsStreamProvider = StreamProvider<List<WeighingSessionModel>>((ref) {
  final repo = ref.watch(weighingRepositoryProvider);
  return repo.watchAllSessions();
});

final recentSessionsProvider = FutureProvider<List<WeighingSessionModel>>((ref) {
  final repo = ref.watch(weighingRepositoryProvider);
  return repo.getRecentSessions(limit: 10);
});

