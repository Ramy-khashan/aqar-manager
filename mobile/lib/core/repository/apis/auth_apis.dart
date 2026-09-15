import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../model/app_models.dart';
import '../../utils/functions/service_locator.dart';
import '../../utils/functions/session_service.dart';

class AuthApis {
  static SupabaseClient get _client => sl<SupabaseClient>();

  static Future<Either<String, UserModel>> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final res = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      if (res.user == null) return const Left('error_generic');
      return Right(await loadProfile());
    } on AuthException catch (e) {
      return Left(e.message);
    } catch (_) {
      return const Left('error_generic');
    }
  }

  static Future<Either<String, UserModel>> signUp({
    required String fullName,
    required String email,
    required String password,
    String? phone,
  }) async {
    try {
      final res = await _client.auth.signUp(
        email: email,
        password: password,
        data: {'full_name': fullName, 'phone': phone},
      );
      if (res.user == null) return const Left('error_generic');
      await _client.from('profiles').upsert({
        'id': res.user!.id,
        'full_name': fullName,
        'email': email,
        'phone': phone,
      });
      return Right(await loadProfile());
    } on AuthException catch (e) {
      return Left(e.message);
    } catch (_) {
      return const Left('error_generic');
    }
  }

  static Future<Either<String, Unit>> resetPassword(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(email);
      return const Right(unit);
    } on AuthException catch (e) {
      return Left(e.message);
    } catch (_) {
      return const Left('error_generic');
    }
  }

  static Future<UserModel> loadProfile() async {
    final uid = _client.auth.currentUser!.id;
    final row = await _client.from('profiles').select().eq('id', uid).single();
    final user = UserModel.fromMap(Map<String, dynamic>.from(row));
    sl<SessionService>().user = user;
    return user;
  }

  static Future<OrganizationModel?> loadOrganization() async {
    final data = await _client.rpc('my_organization');
    if (data == null) {
      sl<SessionService>().organization = null;
      return null;
    }
    final org = OrganizationModel.fromMap(Map<String, dynamic>.from(data as Map));
    sl<SessionService>().organization = org;
    return org;
  }

  static Future<Either<String, OrganizationModel>> createOrganization(
    String name,
  ) async {
    try {
      await _client.rpc('create_organization', params: {'p_name': name});
      final org = await loadOrganization();
      if (org == null) return const Left('error_generic');
      return Right(org);
    } catch (_) {
      return const Left('error_generic');
    }
  }

  static Future<void> updateProfile(Map<String, dynamic> patch) async {
    final uid = _client.auth.currentUser!.id;
    await _client.from('profiles').update(patch).eq('id', uid);
    await loadProfile();
  }

  static Future<void> signOut() async {
    await _client.auth.signOut();
    sl<SessionService>().clear();
  }
}
