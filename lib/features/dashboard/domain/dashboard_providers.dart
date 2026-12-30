import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/database_provider.dart';
import '../data/dashboard_repository.dart';
import '../../weighing/domain/weighing_session_model.dart';

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return DashboardRepository(db);
});

final dashboardStatsProvider = StreamProvider<DashboardStats>((ref) {
  final repo = ref.watch(dashboardRepositoryProvider);
  return repo.watchDashboardStats();
});

final todaySessionsProvider = StreamProvider<List<WeighingSessionModel>>((ref) {
  final repo = ref.watch(dashboardRepositoryProvider);
  return repo.watchTodaySessions();
});

