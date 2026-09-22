import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../model/app_models.dart';
import '../../utils/functions/print_state.dart';
import '../../utils/functions/service_locator.dart';
import '../../utils/functions/session_service.dart';

class AuthApis {
  static SupabaseClient get _client => sl<SupabaseClient>();

  static Future<Either<String, UserModel>> signIn({
    required String email,
    required String password,
  }) {
    return logApi(
      'auth.signIn',
      params: {'email': email},
      () async {
        try {
          final res = await _client.auth.signInWithPassword(
            email: email,
            password: password,
          );
          if (res.user == null) return const Left('error_generic');
          return Right(await loadProfile());
        } on AuthException catch (e) {
          printState('auth.signIn AuthException ${e.message}');
          return Left(_mapAuthError(e.message));
        }
      },
    );
  }

  static Future<Either<String, UserModel>> signUp({
    required String fullName,
    required String email,
    required String password,
    String? phone,
  }) {
    return logApi(
      'auth.signUp',
      params: {'email': email, 'fullName': fullName, 'phone': phone},
      () async {
        try {
          final res = await _client.auth.signUp(
            email: email,
            password: password,
            data: {'full_name': fullName, 'phone': phone},
          );
          printState(
            'auth.signUp raw user=${res.user?.id} session=${res.session != null}',
          );
          var user = res.user;
          if (res.session == null && user != null) {
            try {
              final login = await _client.auth.signInWithPassword(
                email: email,
                password: password,
              );
              user = login.user ?? user;
              printState('auth.signUp auto-login session=${login.session != null}');
            } on AuthException catch (e) {
              printState('auth.signUp auto-login failed ${e.message}');
            }
          }

          user ??= _client.auth.currentUser;
          if (user == null) return const Left('error_generic');

          await _ensureProfile(
            user: user,
            fullName: fullName,
            email: email,
            phone: phone,
          );

          if (_client.auth.currentSession == null) {
            printState('auth.signUp account created, no session yet');
            return const Left('signup_created_login');
          }

          try {
            return Right(await loadProfile());
          } catch (e, st) {
            printState('auth.signUp loadProfile fallback $e');
            printState(st);
            final fallback = UserModel(
              id: user.id,
              fullName: fullName,
              email: email,
              phone: phone,
            );
            sl<SessionService>().user = fallback;
            return Right(fallback);
          }
        } on AuthException catch (e) {
          printState('auth.signUp AuthException ${e.message}');
          return Left(_mapAuthError(e.message));
        }
      },
    );
  }

  static Future<void> _ensureProfile({
    required User user,
    required String fullName,
    required String email,
    String? phone,
  }) async {
    final payload = {
      'id': user.id,
      'full_name': fullName,
      'email': email,
      if (phone != null && phone.isNotEmpty) 'phone': phone,
    };
    try {
      await _client.from('profiles').upsert(payload, onConflict: 'id');
      printState('auth.ensureProfile upsert ok');
    } catch (e) {
      printState('auth.ensureProfile upsert failed $e');
      try {
        await _client.from('profiles').upsert({
          'id': user.id,
          'full_name': fullName,
          'email': email,
        }, onConflict: 'id');
        printState('auth.ensureProfile upsert without phone ok');
      } catch (e2) {
        printState('auth.ensureProfile upsert without phone failed $e2');
        try {
          await _client.from('profiles').update({
            'full_name': fullName,
            'email': email,
            if (phone != null && phone.isNotEmpty) 'phone': phone,
          }).eq('id', user.id);
          printState('auth.ensureProfile update ok');
        } catch (e3) {
          printState('auth.ensureProfile update failed $e3');
        }
      }
    }
  }

  static Future<Either<String, Unit>> resetPassword(String email) {
    return logApi(
      'auth.resetPassword',
      params: {'email': email},
      () async {
        try {
          await _client.auth.resetPasswordForEmail(email);
          return const Right(unit);
        } on AuthException catch (e) {
          printState('auth.resetPassword AuthException ${e.message}');
          return Left(_mapAuthError(e.message));
        }
      },
    );
  }

  static String _mapAuthError(String message) {
    final lower = message.toLowerCase();
    if (lower.contains('database error saving new user')) {
      return 'error_signup_db';
    }
    if (lower.contains('already registered') || lower.contains('already exists')) {
      return 'error_email_exists';
    }
    if (lower.contains('invalid login') || lower.contains('invalid credentials')) {
      return 'error_invalid_credentials';
    }
    if (lower.contains('email not confirmed')) return 'error_confirm_email';
    return message;
  }

  static Future<UserModel> loadProfile() async {
    printState('API ▶ auth.loadProfile');
    final uid = _client.auth.currentUser!.id;
    try {
      final row = await _client.from('profiles').select().eq('id', uid).single();
      final user = UserModel.fromMap(Map<String, dynamic>.from(row));
      sl<SessionService>().user = user;
      printState('API ◀ auth.loadProfile OK ${user.id}');
      return user;
    } catch (e, st) {
      printState('API ✖ auth.loadProfile $e');
      printState(st);
      rethrow;
    }
  }

  static Future<OrganizationModel?> loadOrganization() async {
    printState('API ▶ auth.loadOrganization');
    try {
      final data = await _client.rpc('my_organization');
      if (data == null) {
        sl<SessionService>().organization = null;
        printState('API ◀ auth.loadOrganization none');
        return null;
      }
      final org = OrganizationModel.fromMap(Map<String, dynamic>.from(data as Map));
      sl<SessionService>().organization = org;
      await _loadPermissions();
      printState('API ◀ auth.loadOrganization OK ${org.id} role=${org.myRole}');
      return org;
    } catch (e, st) {
      printState('API ✖ auth.loadOrganization $e');
      printState(st);
      sl<SessionService>().organization = null;
      return null;
    }
  }

  static Future<void> _loadPermissions() async {
    try {
      final uid = sl<SessionService>().user?.id ?? _client.auth.currentUser?.id;
      if (uid == null) return;
      final rows = await _client.from('permissions').select().eq('user_id', uid);
      sl<SessionService>().permissions = (rows as List)
          .map((e) => PropertyPermission.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList();
      printState('API ◀ auth.permissions ${sl<SessionService>().permissions.length}');
    } catch (e) {
      printState('API ✖ auth.permissions $e');
      sl<SessionService>().permissions = const [];
    }
  }

  static Future<Either<String, OrganizationModel>> createOrganization(
    String name,
  ) {
    return logApi(
      'auth.createOrganization',
      params: {'name': name},
      () async {
        await _client.rpc('create_organization', params: {'p_name': name});
        final org = await loadOrganization();
        if (org == null) return const Left('error_generic');
        return Right(org);
      },
    );
  }

  static Future<void> updateProfile(Map<String, dynamic> patch) async {
    printState('API ▶ auth.updateProfile $patch');
    try {
      final uid = _client.auth.currentUser!.id;
      await _client.from('profiles').update(patch).eq('id', uid);
      await loadProfile();
      printState('API ◀ auth.updateProfile OK');
    } catch (e, st) {
      printState('API ✖ auth.updateProfile $e');
      printState(st);
    }
  }

  static Future<void> signOut() async {
    printState('API ▶ auth.signOut');
    await _client.auth.signOut();
    sl<SessionService>().clear();
    printState('API ◀ auth.signOut OK');
  }
}
