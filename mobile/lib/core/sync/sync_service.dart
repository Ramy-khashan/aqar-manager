import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import 'package:aqar_manager/core/network/api_client.dart';
import 'package:aqar_manager/core/storage/local_db.dart';

class SyncService {
  SyncService(this._api, this._db);

  final ApiClient _api;
  final LocalDb _db;
  final _uuid = const Uuid();
  StreamSubscription? _sub;
  bool _running = false;

  Box get queue => _db.syncQueue;

  Future<void> start() async {
    _sub ??= Connectivity().onConnectivityChanged.listen((_) => flush());
    await flush();
  }

  Future<void> dispose() async {
    await _sub?.cancel();
  }

  Future<void> enqueue({
    required String entityType,
    required String operation,
    required Map<String, dynamic> payload,
    required String clientId,
  }) async {
    await queue.put(clientId, {
      'id': _uuid.v4(),
      'entityType': entityType,
      'operation': operation,
      'payload': payload,
      'clientId': clientId,
      'status': 'pending',
      'retryCount': 0,
      'createdAt': DateTime.now().toIso8601String(),
    });
    unawaited(flush());
  }

  Future<void> flush() async {
    if (_running) return;
    final connectivity = await Connectivity().checkConnectivity();
    if (connectivity.contains(ConnectivityResult.none) &&
        connectivity.length == 1) {
      return;
    }
    _running = true;
    try {
      final pending = queue.values
          .cast<Map>()
          .where((e) => e['status'] == 'pending' || e['status'] == 'failed')
          .toList()
        ..sort(
          (a, b) => '${a['createdAt']}'.compareTo('${b['createdAt']}'),
        );
      for (final item in pending) {
        await _syncItem(Map<String, dynamic>.from(item));
      }
    } finally {
      _running = false;
    }
  }

  Future<void> _syncItem(Map<String, dynamic> item) async {
    final clientId = item['clientId'] as String;
    item['status'] = 'syncing';
    await queue.put(clientId, item);
    try {
      final type = item['entityType'] as String;
      final op = item['operation'] as String;
      final payload = Map<String, dynamic>.from(item['payload'] as Map);
      if (type == 'expense' && op == 'create') {
        await _api.dio.post(
          '/stages/${payload['stageId']}/expenses',
          data: payload,
        );
      } else if (type == 'task' && op == 'create') {
        await _api.dio.post(
          '/stages/${payload['stageId']}/tasks',
          data: payload,
        );
      } else if (type == 'task' && op == 'update') {
        await _api.dio.patch(
          '/tasks/${payload['id']}/status',
          data: {'status': payload['status']},
        );
      }
      await queue.delete(clientId);
    } on DioException catch (e) {
      final status = e.response?.statusCode ?? 0;
      item['retryCount'] = (item['retryCount'] as int? ?? 0) + 1;
      item['lastAttemptAt'] = DateTime.now().toIso8601String();
      item['errorMessage'] = e.message;
      item['status'] = (status >= 400 && status < 500 && status != 408)
          ? 'failed'
          : 'pending';
      await queue.put(clientId, item);
    }
  }
}
