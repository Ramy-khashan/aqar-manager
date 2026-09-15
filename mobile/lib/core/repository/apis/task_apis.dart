import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../model/app_models.dart';
import '../../utils/functions/service_locator.dart';

class TaskApis {
  static SupabaseClient get _client => sl<SupabaseClient>();

  static Future<Either<String, List<TaskModel>>> list(String stageId) async {
    try {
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
    } catch (_) {
      return const Left('error_generic');
    }
  }

  static Future<Either<String, TaskModel>> create(Map<String, dynamic> payload) async {
    try {
      final row = await _client.from('tasks').insert({
        'stage_id': payload['stageId'] ?? payload['stage_id'],
        'title': payload['title'],
        'description': payload['description'],
        'client_id': payload['clientId'] ?? payload['client_id'],
        'assigned_to_user_id':
            payload['assignedToUserId'] ?? payload['assigned_to_user_id'],
      }).select().single();
      return Right(TaskModel.fromMap(Map<String, dynamic>.from(row)));
    } catch (_) {
      return const Left('error_generic');
    }
  }

  static Future<Either<String, Unit>> updateStatus(String id, String status) async {
    try {
      await _client.from('tasks').update({'status': status}).eq('id', id);
      return const Right(unit);
    } catch (_) {
      return const Left('error_generic');
    }
  }
}
