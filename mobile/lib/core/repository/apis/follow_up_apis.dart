import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../model/app_models.dart';
import '../../utils/functions/print_state.dart';
import '../../utils/functions/service_locator.dart';

class FollowUpApis {
  static SupabaseClient get _client => sl<SupabaseClient>();

  static Future<Either<String, List<FollowUpNoteModel>>> notes({
    required String propertyId,
    String? stageId,
    String? expenseId,
  }) {
    return logApi(
      'followUp.notes',
      params: {'propertyId': propertyId, 'stageId': stageId, 'expenseId': expenseId},
      () async {
        var query = _client
            .from('follow_up_notes')
            .select('*, profiles!author_id(full_name, email)')
            .eq('property_id', propertyId);
        if (stageId != null) query = query.eq('stage_id', stageId);
        if (expenseId != null) query = query.eq('expense_id', expenseId);
        final rows = await query.order('created_at', ascending: false);
        return Right(
          (rows as List)
              .map((e) => FollowUpNoteModel.fromMap(Map<String, dynamic>.from(e as Map)))
              .toList(),
        );
      },
    );
  }

  static Future<Either<String, FollowUpNoteModel>> addNote({
    required String propertyId,
    required String body,
    String? stageId,
    String? taskId,
    String? expenseId,
  }) {
    return logApi(
      'followUp.addNote',
      params: {
        'propertyId': propertyId,
        'stageId': stageId,
        'taskId': taskId,
        'expenseId': expenseId,
      },
      () async {
        final row = await _client.rpc(
          'add_follow_up_note',
          params: {
            'p_property_id': propertyId,
            'p_body': body,
            'p_stage_id': stageId,
            'p_task_id': taskId,
            'p_expense_id': expenseId,
          },
        );
        return Right(
          FollowUpNoteModel.fromMap(Map<String, dynamic>.from(row as Map)),
        );
      },
    );
  }

  static Future<Either<String, List<ActivityLogModel>>> activity(
    String propertyId,
  ) {
    return logApi('followUp.activity', params: {'propertyId': propertyId}, () async {
      final rows = await _client
          .from('activity_logs')
          .select('*, profiles!user_id(full_name, email)')
          .eq('property_id', propertyId)
          .order('created_at', ascending: false)
          .limit(40);
      return Right(
        (rows as List)
            .map((e) => ActivityLogModel.fromMap(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
    });
  }
}
