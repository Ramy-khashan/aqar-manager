import 'package:dio/dio.dart';
import 'package:aqar_manager/core/constants/app_config.dart';
import 'package:aqar_manager/core/storage/token_storage.dart';

class ApiClient {
  ApiClient(this._tokens) {
    dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.apiBaseUrl,
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 20),
        headers: {'Content-Type': 'application/json'},
      ),
    );
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _tokens.getAccess();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          if (error.response?.statusCode == 401) {
            final refreshed = await _refresh();
            if (refreshed) {
              final retry = await dio.fetch(error.requestOptions);
              return handler.resolve(retry);
            }
          }
          handler.next(error);
        },
      ),
    );
  }

  final TokenStorage _tokens;
  late final Dio dio;
  bool _refreshing = false;

  Future<bool> _refresh() async {
    if (_refreshing) return false;
    _refreshing = true;
    try {
      final refresh = await _tokens.getRefresh();
      if (refresh == null) return false;
      final response = await Dio(
        BaseOptions(baseUrl: AppConfig.apiBaseUrl),
      ).post('/auth/refresh', data: {'refreshToken': refresh});
      final access = response.data['data']?['accessToken'] as String?;
      if (access == null) return false;
      await _tokens.saveAccess(access);
      return true;
    } catch (_) {
      await _tokens.clear();
      return false;
    } finally {
      _refreshing = false;
    }
  }

  dynamic unwrap(Response response) {
    final data = response.data;
    if (data is Map && data['success'] == true) return data['data'];
    return data;
  }
}
