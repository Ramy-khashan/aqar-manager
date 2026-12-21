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
          .from('org_members')
          .select('*, profiles(full_name, email, avatar_url)')
          .eq('org_id', orgId)
          .neq('status', 'removed')
          .order('created_at');
      return Right(
        (rows as List)
            .map((e) => MemberModel.fromMap(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
    });
  }

  static Future<Either<String, Map<String, dynamic>>> invite({
    required String orgId,
    required String email,
    required AccessLevel level,
    String? jobTitle,
    String? phone,
    List<String> propertyIds = const [],
  }) {
    return logApi(
      'team.invite',
      params: {
        'orgId': orgId,
        'email': email,
        'level': level.wire,
        'jobTitle': jobTitle,
        'properties': propertyIds.length,
      },
      () async {
        final data = await _client.rpc(
          'invite_member',
          params: {
            'p_org': orgId,
            'p_email': email,
            'p_level': level.wire,
            'p_job_title': jobTitle,
            'p_phone': phone,
            'p_properties': propertyIds,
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

  /// Replaces the whole seat list for a property in one call.
  static Future<Either<String, Unit>> setPropertyTeam({
    required String propertyId,
    required List<String> userIds,
  }) {
    return logApi(
      'team.setPropertyTeam',
      params: {'propertyId': propertyId, 'users': userIds.length},
      () async {
        await _client.rpc(
          'set_property_team',
          params: {'p_property': propertyId, 'p_users': userIds},
        );
        return const Right(unit);
      },
    );
  }

  /// Who currently sits on a property.
  static Future<Either<String, List<String>>> propertyTeam(String propertyId) {
    return logApi(
      'team.propertyTeam',
      params: {'propertyId': propertyId},
      () async {
        final rows = await _client
            .from('property_members')
            .select('user_id')
            .eq('property_id', propertyId);
        return Right(
          (rows as List).map((e) => '${(e as Map)['user_id']}').toList(),
        );
      },
    );
  }
}
