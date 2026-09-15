import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../model/app_models.dart';
import '../../utils/functions/service_locator.dart';

class TeamApis {
  static SupabaseClient get _client => sl<SupabaseClient>();

  static Future<Either<String, List<MemberModel>>> members(String orgId) async {
    try {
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
    } catch (_) {
      return const Left('error_generic');
    }
  }

  static Future<Either<String, Unit>> invite({
    required String email,
    required String role,
    String? specialty,
  }) async {
    try {
      await _client.rpc(
        'invite_member',
        params: {
          'p_email': email,
          'p_role': role,
          'p_specialty': specialty,
        },
      );
      return const Right(unit);
    } catch (_) {
      return const Left('error_generic');
    }
  }

  static Future<Either<String, Unit>> accept(String token) async {
    try {
      await _client.rpc('accept_invitation', params: {'p_token': token});
      return const Right(unit);
    } catch (_) {
      return const Left('error_generic');
    }
  }
}
