import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../repository/apis/expense_apis.dart';
import '../repository/apis/task_apis.dart';
import '../storage/local_db.dart';
import '../utils/functions/service_locator.dart';

class SyncService {
  final _uuid = const Uuid();
  StreamSubscription? _sub;
  bool _running = false;

  Box get queue => sl<LocalDb>().syncQueue;

  Future<void> start() async {
    _sub ??= Connectivity().onConnectivityChanged.listen((_) => flush());
    await flush();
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
        ..sort((a, b) => '${a['createdAt']}'.compareTo('${b['createdAt']}'));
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
        await ExpenseApis.create(payload);
      } else if (type == 'task' && op == 'create') {
        await TaskApis.create(payload);
      } else if (type == 'task' && op == 'update') {
        await TaskApis.updateStatus('${payload['id']}', '${payload['status']}');
      }
      await queue.delete(clientId);
    } catch (e) {
      item['retryCount'] = (item['retryCount'] as int? ?? 0) + 1;
      item['lastAttemptAt'] = DateTime.now().toIso8601String();
      item['errorMessage'] = e.toString();
      item['status'] = 'failed';
      await queue.put(clientId, item);
    }
  }
}
