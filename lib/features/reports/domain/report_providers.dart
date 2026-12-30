import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/database_provider.dart';
import '../data/report_repository.dart';
import '../domain/daily_trend_model.dart';
import '../domain/report_summary_model.dart';

final reportRepositoryProvider = Provider<ReportRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return ReportRepository(db);
});

final selectedDateRangeProvider = StateProvider<DateTimeRange>((ref) {
  final now = DateTime.now();
  final startOfMonth = DateTime(now.year, now.month, 1);
  return DateTimeRange(start: startOfMonth, end: now);
});

final reportSummaryProvider = FutureProvider<ReportSummaryModel>((ref) {
  final repo = ref.watch(reportRepositoryProvider);
  final range = ref.watch(selectedDateRangeProvider);
  return repo.getSummary(range.start, range.end);
});

final dailyTrendsProvider = FutureProvider<List<DailyTrendModel>>((ref) {
  final repo = ref.watch(reportRepositoryProvider);
  final range = ref.watch(selectedDateRangeProvider);
  return repo.getDailyTrends(range.start, range.end);
});

final riceTypeDistributionProvider = FutureProvider<List<RiceTypeDistributionModel>>((ref) {
  final repo = ref.watch(reportRepositoryProvider);
  final range = ref.watch(selectedDateRangeProvider);
  return repo.getRiceTypeDistribution(range.start, range.end);
});
