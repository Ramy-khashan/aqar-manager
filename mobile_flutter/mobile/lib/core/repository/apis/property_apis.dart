import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../model/app_models.dart';
import '../../utils/functions/print_state.dart';
import '../../utils/functions/service_locator.dart';

class PropertyApis {
  static SupabaseClient get _client => sl<SupabaseClient>();

  /// Active properties. Closed ones live in the archive.
  static Future<Either<String, List<PropertyModel>>> list({
    bool closed = false,
  }) {
    return logApi('property.list', params: {'closed': closed}, () async {
      final query = _client.from('properties').select('*, stages(*)');
      final rows = await (closed
              ? query.not('closed_at', 'is', null)
              : query.isFilter('closed_at', null))
          .order('created_at', ascending: false);
      final items = (rows as List)
          .map((e) => PropertyModel.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList();
      return Right(items);
    });
  }

  static Future<Either<String, PropertyModel>> getById(String id) {
    return logApi('property.getById', params: {'id': id}, () async {
      final row = await _client
          .from('properties')
          .select('*, stages(*)')
          .eq('id', id)
          .single();
      return Right(PropertyModel.fromMap(Map<String, dynamic>.from(row)));
    });
  }

  /// [stages] is the list the app built from a template, e.g.
  /// `[{'name': 'plastering', 'order': 1, 'budgetMin': 0, 'budgetMax': 0}]`.
  /// There is no template table on the server.
  static Future<Either<String, String>> create({
    required String orgId,
    required String name,
    required String type,
    String? address,
    num? areaSqm,
    List<Map<String, dynamic>> stages = const [],
  }) {
    return logApi(
      'property.create',
      params: {
        'orgId': orgId,
        'name': name,
        'type': type,
        'address': address,
        'areaSqm': areaSqm,
        'stages': stages.length,
      },
      () async {
        final id = await _client.rpc(
          'create_property',
          params: {
            'p_org': orgId,
            'p_name': name,
            'p_type': type,
            'p_address': address,
            'p_area': areaSqm,
            'p_stages': stages,
          },
        );
        return Right('$id');
      },
    );
  }

  static Future<Either<String, Unit>> updateImages({
    required String id,
    required List<String> images,
    String? cover,
  }) {
    return logApi('property.updateImages', params: {'id': id}, () async {
      await _client.from('properties').update({
        'images': images,
        'cover_image_url': cover,
      }).eq('id', id);
      return const Right(unit);
    });
  }
}
