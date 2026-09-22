import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../model/app_models.dart';
import '../../utils/functions/print_state.dart';
import '../../utils/functions/service_locator.dart';

class TeamApis {
  static SupabaseClient get _client => sl<SupabaseClient>();

  static Future<Either<String, List<MemberModel>>> members(String orgId) {
    return logApi('team.members', params: {'orgId': orgId}, () async {
      final rows = await _client
          .from('organization_members')
          .select('*, profiles(full_name, email)')
          .eq('organization_id', orgId)
          .neq('status', 'removed')
          .order('invited_at');
      return Right(
        (rows as List)
            .map((e) => MemberModel.fromMap(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
    });
  }

  static Future<Either<String, Map<String, dynamic>>> invite({
    required String email,
    required String role,
    String? specialty,
    String? propertyId,
  }) {
    return logApi(
      'team.invite',
      params: {
        'email': email,
        'role': role,
        'specialty': specialty,
        'propertyId': propertyId,
      },
      () async {
        final data = await _client.rpc(
          'invite_member',
          params: {
            'p_email': email,
            'p_role': role,
            'p_specialty': specialty,
            'p_property_id': propertyId,
          },
        );
        return Right(Map<String, dynamic>.from(data as Map? ?? const {}));
      },
    );
  }

  static Future<Either<String, Unit>> accept(String token) {
    return logApi('team.accept', params: {'token': token}, () async {
      await _client.rpc('accept_invitation', params: {'p_token': token});
      return const Right(unit);
    });
  }
}
