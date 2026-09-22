import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../model/app_models.dart';
import '../../utils/functions/print_state.dart';
import '../../utils/functions/service_locator.dart';

class TaskApis {
  static SupabaseClient get _client => sl<SupabaseClient>();

  static Future<Either<String, List<TaskModel>>> list(String stageId) {
    return logApi('task.list', params: {'stageId': stageId}, () async {
      final rows = await _client
          .from('tasks')
          .select()
          .eq('stage_id', stageId)
          .order('created_at');
      return Right(
        (rows as List)
            .map((e) => TaskModel.fromMap(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
    });
  }

  static Future<Either<String, TaskModel>> create(Map<String, dynamic> payload) {
    return logApi('task.create', params: payload, () async {
      final row = await _client.from('tasks').insert({
        'stage_id': payload['stageId'] ?? payload['stage_id'],
        'title': payload['title'],
        'description': payload['description'],
        'client_id': payload['clientId'] ?? payload['client_id'],
        'assigned_to_user_id':
            payload['assignedToUserId'] ?? payload['assigned_to_user_id'],
      }).select().single();
      return Right(TaskModel.fromMap(Map<String, dynamic>.from(row)));
    });
  }

  static Future<Either<String, Unit>> updateStatus(String id, String status) {
    return logApi('task.updateStatus', params: {'id': id, 'status': status}, () async {
      await _client.from('tasks').update({'status': status}).eq('id', id);
      return const Right(unit);
    });
  }
}
