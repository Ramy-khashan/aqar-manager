import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../model/app_models.dart';
import '../../utils/functions/print_state.dart';
import '../../utils/functions/service_locator.dart';

class StageApis {
  static SupabaseClient get _client => sl<SupabaseClient>();

  static Future<Either<String, StageModel>> create({
    required String propertyId,
    required String name,
    num? budgetMin,
    num? budgetMax,
    DateTime? deadline,
  }) {
    return logApi(
      'stage.create',
      params: {'propertyId': propertyId, 'name': name},
      () async {
        final row = await _client.from('stages').insert({
          'property_id': propertyId,
          'name': name,
          'budget_min': budgetMin,
          'budget_max': budgetMax,
          'deadline': deadline?.toIso8601String().split('T').first,
        }).select().single();
        return Right(StageModel.fromMap(Map<String, dynamic>.from(row)));
      },
    );
  }

  static Future<Either<String, Unit>> updateStatus(String id, String status) {
    return logApi('stage.updateStatus', params: {'id': id, 'status': status}, () async {
      await _client.from('stages').update({'status': status}).eq('id', id);
      return const Right(unit);
    });
  }
}
