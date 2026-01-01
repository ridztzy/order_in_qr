import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/report_models.dart';
import '../repository/report_repository.dart';

final reportRepositoryProvider = Provider(
  (ref) => ReportRepository(Supabase.instance.client),
);

final reportDataProvider =
    FutureProvider.family<ReportData, ReportFilter>((ref, filter) async {
  final repository = ref.watch(reportRepositoryProvider);
  return repository.getReportData(filter);
});
