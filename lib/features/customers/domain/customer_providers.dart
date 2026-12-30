import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/database_provider.dart';
import '../data/customer_repository.dart';
import 'customer_model.dart';

final customerRepositoryProvider = Provider<CustomerRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return CustomerRepository(db);
});

final customersStreamProvider = StreamProvider<List<CustomerModel>>((ref) {
  final repo = ref.watch(customerRepositoryProvider);
  return repo.watchAll();
});

final customerSummaryProvider = FutureProvider.family<CustomerTransactionSummary, int>((ref, customerId) {
  final repo = ref.watch(customerRepositoryProvider);
  return repo.getCustomerSummary(customerId);
});

