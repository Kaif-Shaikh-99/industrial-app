import 'package:hive_flutter/hive_flutter.dart';

class StorageService {
  static Future<void> init() async {
    await Hive.initFlutter();

    await Hive.openBox('settings');
    await Hive.openBox('cache');
  }

  static Box get settings => Hive.box('settings');

  static Box get cache => Hive.box('cache');
}

// - Initializes Hive in the application's local directory.
// - Creates a settings box for application settings.
// - Creates a cache box for temporary cached data.
// - Provides convenient access to both boxes.