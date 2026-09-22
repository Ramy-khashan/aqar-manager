import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../utils/functions/print_state.dart';
import '../../utils/functions/service_locator.dart';

class StatisticsApis {
  static Future<Either<String, Map<String, dynamic>>> overview() {
    return logApi('statistics.overview', () async {
      try {
        final data = await sl<SupabaseClient>().rpc('statistics_overview');
        return Right(Map<String, dynamic>.from(data as Map? ?? const {}));
      } catch (e, st) {
        printState('API ✖ statistics.overview $e');
        printState(st);
        return const Left('error_permission');
      }
    });
  }
}
