import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_database_service.dart';
import 'database_provider_factory.dart';

final appDatabaseProvider = Provider<AppDatabaseService>((ref) {
  final database = createAppDatabaseService();
  ref.onDispose(() {
    database.close();
  });
  return database;
});
