import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../model/app_models.dart';
import '../../utils/constants/app_config.dart';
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
          final profile = await loadProfile();
          if (!profile.isActive) {
            await signOut();
            return const Left('error_account_deleted');
          }
          return Right(profile);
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
            emailRedirectTo: AppConfig.authRedirect,
            data: {'full_name': fullName, 'phone': phone},
          );
          printState(
            'auth.signUp raw user=${res.user?.id} session=${res.session != null}',
          );

          // Confirm email is on: Auth creates the user and sends the link,
          // but there is no session until they click it.
          if (res.session == null) {
            printState('auth.signUp waiting for email confirmation');
            return const Left('signup_confirm_email');
          }

          final user = res.user ?? _client.auth.currentUser;
          if (user == null) return const Left('error_generic');

          await _ensureProfile(
            user: user,
            fullName: fullName,
            email: email,
            phone: phone,
          );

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

  static Future<Either<String, Unit>> resendConfirmation(String email) {
    return logApi(
      'auth.resendConfirmation',
      params: {'email': email},
      () async {
        try {
          await _client.auth.resend(
            type: OtpType.signup,
            email: email,
            emailRedirectTo: AppConfig.authRedirect,
          );
          return const Right(unit);
        } on AuthException catch (e) {
          printState('auth.resendConfirmation AuthException ${e.message}');
          return Left(_mapAuthError(e.message));
        }
      },
    );
  }

  static Future<Either<String, Unit>> resetPassword(String email) {
    return logApi(
      'auth.resetPassword',
      params: {'email': email},
      () async {
        try {
          await _client.auth.resetPasswordForEmail(
            email,
            redirectTo: AppConfig.authRedirect,
          );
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
    if (lower.contains('email not confirmed') || lower.contains('email_not_confirmed')) {
      return 'error_confirm_email';
    }
    if (lower.contains('rate limit') || lower.contains('over_email_send_rate_limit')) {
      return 'error_email_rate_limit';
    }
    return message;
  }

  static Future<UserModel> loadProfile() async {
    printState('API ▶ auth.loadProfile');
    final authUser = _client.auth.currentUser;
    if (authUser == null) {
      throw StateError('loadProfile called with no session');
    }

    Future<UserModel?> read() async {
      final row = await _client.from('profiles').select().eq('id', authUser.id).maybeSingle();
      if (row == null) return null;
      return UserModel.fromMap(Map<String, dynamic>.from(row));
    }

    try {
      var user = await read();
      if (user == null) {
        printState('auth.loadProfile missing row, creating');
        await _ensureProfile(
          user: authUser,
          fullName: '${authUser.userMetadata?['full_name'] ?? ''}',
          email: authUser.email ?? '',
          phone: authUser.userMetadata?['phone']?.toString(),
        );
        user = await read();
      }
      if (user != null && !user.isActive) {
        sl<SessionService>().user = user;
        printState('API ◀ auth.loadProfile inactive ${user.id}');
        return user;
      }
      user ??= UserModel(
        id: authUser.id,
        fullName: '${authUser.userMetadata?['full_name'] ?? ''}',
        email: authUser.email ?? '',
        phone: authUser.userMetadata?['phone']?.toString(),
      );
      sl<SessionService>().user = user;
      printState('API ◀ auth.loadProfile OK ${user.id}');
      return user;
    } catch (e, st) {
      printState('API ✖ auth.loadProfile $e');
      printState(st);
      final fallback = UserModel(
        id: authUser.id,
        fullName: '${authUser.userMetadata?['full_name'] ?? ''}',
        email: authUser.email ?? '',
      );
      sl<SessionService>().user = fallback;
      return fallback;
    }
  }

  /// Loads every org the user belongs to and selects one.
  ///
  /// [preferredId] keeps the previously chosen org across restarts; otherwise
  /// the oldest one wins.
  static Future<OrganizationModel?> loadOrganization({
    String? preferredId,
  }) async {
    printState('API ▶ auth.loadOrganization');
    final session = sl<SessionService>();
    try {
      final data = await _client.rpc('my_orgs');
      final orgs = (data as List? ?? const [])
          .map((e) => OrganizationModel.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList();
      session.orgs = orgs;

      if (orgs.isEmpty) {
        session.organization = null;
        session.assignedPropertyIds = const {};
        printState('API ◀ auth.loadOrganization none');
        return null;
      }

      final wanted = orgs.where((o) => o.id == preferredId);
      final org = wanted.isNotEmpty ? wanted.first : orgs.first;
      session.organization = org;
      await _loadAssignedProperties();
      printState(
        'API ◀ auth.loadOrganization OK ${org.id} '
        'level=${org.level?.wire} of ${orgs.length}',
      );
      return org;
    } catch (e, st) {
      printState('API ✖ auth.loadOrganization $e');
      printState(st);
      session.organization = null;
      return null;
    }
  }

  /// Which properties this user sits on. Owners and managers see the whole org
  /// and have no rows here.
  static Future<void> _loadAssignedProperties() async {
    final session = sl<SessionService>();
    try {
      final uid = session.user?.id ?? _client.auth.currentUser?.id;
      if (uid == null) return;
      final rows = await _client
          .from('property_members')
          .select('property_id')
          .eq('user_id', uid);
      session.assignedPropertyIds = (rows as List)
          .map((e) => '${(e as Map)['property_id']}')
          .toSet();
      printState('API ◀ auth.assigned ${session.assignedPropertyIds.length}');
    } catch (e) {
      printState('API ✖ auth.assigned $e');
      session.assignedPropertyIds = const {};
    }
  }

  static Future<Either<String, OrganizationModel>> createOrganization(
    String name,
  ) {
    return logApi(
      'auth.createOrganization',
      params: {'name': name},
      () async {
        final id = await _client.rpc('create_org', params: {'p_name': name});
        final org = await loadOrganization(preferredId: '$id');
        if (org == null) return const Left('error_generic');
        return Right(org);
      },
    );
  }

  /// Switches the active org without a full reload.
  static Future<void> switchOrg(String orgId) async {
    final session = sl<SessionService>();
    session.selectOrg(orgId);
    await _loadAssignedProperties();
    printState('API ◀ auth.switchOrg $orgId');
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

  static Future<Either<String, Unit>> deleteAccount() {
    return logApi('auth.deleteAccount', () async {
      await _client.rpc('delete_my_account');
      return const Right(unit);
    });
  }

  static Future<void> signOut() async {
    printState('API ▶ auth.signOut');
    await _client.auth.signOut();
    sl<SessionService>().clear();
    printState('API ◀ auth.signOut OK');
  }
}
