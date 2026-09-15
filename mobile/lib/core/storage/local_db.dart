import 'package:hive/hive.dart';

class LocalDb {
  static const expensesBox = 'expenses';
  static const syncQueueBox = 'sync_queue';

  Box get expenses => Hive.box(expensesBox);
  Box get syncQueue => Hive.box(syncQueueBox);

  static Future<void> init() async {
    await Hive.openBox(expensesBox);
    await Hive.openBox(syncQueueBox);
  }
}
