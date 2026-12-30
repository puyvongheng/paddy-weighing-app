import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/database_provider.dart';
import '../data/rice_type_repository.dart';
import 'rice_type_model.dart';

final riceTypeRepositoryProvider = Provider<RiceTypeRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return RiceTypeRepository(db);
});

final activeRiceTypesStreamProvider = StreamProvider<List<RiceTypeModel>>((ref) {
  final repo = ref.watch(riceTypeRepositoryProvider);
  return repo.watchActive();
});

final allRiceTypesStreamProvider = StreamProvider<List<RiceTypeModel>>((ref) {
  final repo = ref.watch(riceTypeRepositoryProvider);
  return repo.watchAll();
});

