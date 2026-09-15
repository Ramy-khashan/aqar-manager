import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../model/app_models.dart';
import '../../utils/functions/service_locator.dart';

class PropertyApis {
  static SupabaseClient get _client => sl<SupabaseClient>();

  static Future<Either<String, List<PropertyModel>>> list() async {
    try {
      final rows = await _client
          .from('properties')
          .select('*, stages(*)')
          .eq('is_archived', false)
          .order('created_at', ascending: false);
      final items = (rows as List)
          .map((e) => PropertyModel.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList();
      return Right(items);
    } catch (_) {
      return const Left('error_generic');
    }
  }

  static Future<Either<String, PropertyModel>> getById(String id) async {
    try {
      final row = await _client
          .from('properties')
          .select('*, stages(*)')
          .eq('id', id)
          .single();
      return Right(PropertyModel.fromMap(Map<String, dynamic>.from(row)));
    } catch (_) {
      return const Left('error_generic');
    }
  }

  static Future<Either<String, String>> create({
    required String name,
    required String type,
    String? address,
    num? areaSqm,
    String? templateKey,
  }) async {
    try {
      final id = await _client.rpc(
        'create_property',
        params: {
          'p_name': name,
          'p_type': type,
          'p_address': address,
          'p_area_sqm': areaSqm,
          'p_template_key': templateKey,
        },
      );
      return Right('$id');
    } catch (_) {
      return const Left('error_generic');
    }
  }

  static Future<Either<String, Unit>> updateImages({
    required String id,
    required List<String> images,
    String? cover,
  }) async {
    try {
      await _client.from('properties').update({
        'images': images,
        'cover_image_url': cover,
      }).eq('id', id);
      return const Right(unit);
    } catch (_) {
      return const Left('error_generic');
    }
  }
}
