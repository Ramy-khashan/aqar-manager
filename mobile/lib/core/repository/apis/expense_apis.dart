import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../model/app_models.dart';
import '../../utils/functions/print_state.dart';
import '../../utils/functions/service_locator.dart';
import '../../utils/functions/session_service.dart';

class ExpenseApis {
  static SupabaseClient get _client => sl<SupabaseClient>();

  static Future<Either<String, List<ExpenseModel>>> list(String propertyId) {
    return logApi('expense.list', params: {'propertyId': propertyId}, () async {
      final rows = await _client
          .from('expenses')
          .select()
          .eq('property_id', propertyId)
          .order('date', ascending: false);
      return Right(
        (rows as List)
            .map((e) => ExpenseModel.fromMap(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
    });
  }

  static Future<Either<String, ExpenseModel>> create(
    Map<String, dynamic> payload,
  ) {
    return logApi('expense.create', params: payload, () async {
      String? receiptUrl = payload['receiptImageUrl'] as String?;
      final localPath = payload['receiptLocalPath'] as String?;
      if (localPath != null && localPath.isNotEmpty) {
        final uid = sl<SessionService>().user?.id ?? 'anon';
        final path = '$uid/${const Uuid().v4()}.jpg';
        await _client.storage.from('receipts').upload(path, File(localPath));
        receiptUrl = _client.storage.from('receipts').getPublicUrl(path);
      }
      final row = await _client.from('expenses').insert({
        'property_id': payload['propertyId'] ?? payload['property_id'],
        'stage_id': payload['stageId'] ?? payload['stage_id'],
        'title': payload['title'],
        'amount': payload['amount'],
        'currency': payload['currency'] ?? 'EGP',
        'date': payload['date'],
        'notes': payload['notes'],
        'client_id': payload['clientId'] ?? payload['client_id'],
        'receipt_image_url': receiptUrl,
        'added_by_user_id': sl<SessionService>().user?.id,
      }).select().single();
      return Right(ExpenseModel.fromMap(Map<String, dynamic>.from(row)));
    });
  }
}
