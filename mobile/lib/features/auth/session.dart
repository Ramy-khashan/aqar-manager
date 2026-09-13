import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:aqar_manager/core/network/api_client.dart';
import 'package:aqar_manager/core/storage/local_db.dart';
import 'package:aqar_manager/core/storage/token_storage.dart';
import 'package:aqar_manager/core/sync/sync_service.dart';

final tokenStorageProvider = Provider((ref) => TokenStorage());
final localDbProvider = Provider((ref) => LocalDb());
final apiClientProvider = Provider((ref) => ApiClient(ref.watch(tokenStorageProvider)));
final syncServiceProvider = Provider((ref) {
  return SyncService(ref.watch(apiClientProvider), ref.watch(localDbProvider));
});

class SessionState {
  const SessionState({
    this.user,
    this.organization,
    this.loading = true,
  });

  final Map<String, dynamic>? user;
  final Map<String, dynamic>? organization;
  final bool loading;

  bool get isLoggedIn => user != null;
  bool get isOwner =>
      organization?['myRole'] == 'OWNER' ||
      organization?['ownerId'] == user?['id'];

  SessionState copyWith({
    Map<String, dynamic>? user,
    Map<String, dynamic>? organization,
    bool? loading,
  }) {
    return SessionState(
      user: user ?? this.user,
      organization: organization ?? this.organization,
      loading: loading ?? this.loading,
    );
  }
}

class SessionNotifier extends Notifier<SessionState> {
  @override
  SessionState build() {
    Future.microtask(restore);
    return const SessionState();
  }

  ApiClient get _api => ref.read(apiClientProvider);
  TokenStorage get _tokens => ref.read(tokenStorageProvider);

  Future<void> restore() async {
    final token = await _tokens.getAccess();
    if (token == null) {
      state = const SessionState(loading: false);
      return;
    }
    try {
      final user = await _api.unwrap(await _api.dio.get('/users/me')) as Map;
      Map<String, dynamic>? org;
      try {
        org = Map<String, dynamic>.from(
          await _api.unwrap(await _api.dio.get('/organizations/me')) as Map,
        );
      } catch (_) {}
      state = SessionState(
        user: Map<String, dynamic>.from(user),
        organization: org,
        loading: false,
      );
      await ref.read(syncServiceProvider).start();
    } catch (_) {
      await _tokens.clear();
      state = const SessionState(loading: false);
    }
  }

  Future<void> login(String emailOrPhone, String password) async {
    final data = await _api.unwrap(
      await _api.dio.post('/auth/login', data: {
        'emailOrPhone': emailOrPhone,
        'password': password,
      }),
    ) as Map;
    await _applyAuth(data);
  }

  Future<void> register({
    required String fullName,
    required String email,
    String? phone,
    required String password,
  }) async {
    final data = await _api.unwrap(
      await _api.dio.post('/auth/register', data: {
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'password': password,
      }),
    ) as Map;
    await _applyAuth(data);
  }

  Future<void> createOrg(String name) async {
    final org = await _api.unwrap(
      await _api.dio.post('/organizations', data: {'name': name}),
    ) as Map;
    state = state.copyWith(organization: Map<String, dynamic>.from(org));
  }

  Future<void> logout() async {
    try {
      await _api.dio.post('/auth/logout', data: {
        'refreshToken': await _tokens.getRefresh(),
      });
    } catch (_) {}
    await _tokens.clear();
    state = const SessionState(loading: false);
  }

  Future<void> _applyAuth(Map data) async {
    await _tokens.save(
      access: data['accessToken'] as String,
      refresh: data['refreshToken'] as String,
    );
    Map<String, dynamic>? org;
    try {
      org = Map<String, dynamic>.from(
        await _api.unwrap(await _api.dio.get('/organizations/me')) as Map,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode != 404) rethrow;
    }
    state = SessionState(
      user: Map<String, dynamic>.from(data['user'] as Map),
      organization: org,
      loading: false,
    );
    await ref.read(syncServiceProvider).start();
  }
}

final sessionProvider = NotifierProvider<SessionNotifier, SessionState>(
  SessionNotifier.new,
);
