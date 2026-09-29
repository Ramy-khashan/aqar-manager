import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../model/app_models.dart';
import '../../utils/functions/print_state.dart';
import '../../utils/functions/service_locator.dart';
import 'close_apis.dart';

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

  /// Reads one stage plus its parent's `closed_at`, because a stage inside a
  /// closed property is locked even when the stage itself is still open.
  static Future<Either<String, StageModel>> getById(String id) {
    return logApi('stage.getById', params: {'id': id}, () async {
      final row = await _client
          .from('stages')
          .select('*, properties!inner(closed_at)')
          .eq('id', id)
          .single();
      final map = Map<String, dynamic>.from(row);
      final parent = map.remove('properties');
      if (parent is Map && parent['closed_at'] != null) {
        map['property_closed_at'] = parent['closed_at'];
      }
      return Right(StageModel.fromMap(map));
    });
  }

  /// Marks a stage as started. Closing goes through [CloseApis].
  static Future<Either<String, Unit>> markStarted(String id) {
    return logApi('stage.markStarted', params: {'id': id}, () async {
      await _client
          .from('stages')
          .update({'started_at': DateTime.now().toUtc().toIso8601String()})
          .eq('id', id)
          .isFilter('started_at', null);
      return const Right(unit);
    });
  }
}
