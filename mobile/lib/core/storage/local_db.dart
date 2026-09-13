import 'package:hive_flutter/hive_flutter.dart';

class LocalDb {
  static const propertiesBox = 'properties';
  static const stagesBox = 'stages';
  static const tasksBox = 'tasks';
  static const expensesBox = 'expenses';
  static const syncQueueBox = 'sync_queue';
  static const cacheMetaBox = 'cache_meta';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Future.wait([
      Hive.openBox(propertiesBox),
      Hive.openBox(stagesBox),
      Hive.openBox(tasksBox),
      Hive.openBox(expensesBox),
      Hive.openBox(syncQueueBox),
      Hive.openBox(cacheMetaBox),
    ]);
  }

  Box get properties => Hive.box(propertiesBox);
  Box get stages => Hive.box(stagesBox);
  Box get tasks => Hive.box(tasksBox);
  Box get expenses => Hive.box(expensesBox);
  Box get syncQueue => Hive.box(syncQueueBox);
  Box get cacheMeta => Hive.box(cacheMetaBox);
}
