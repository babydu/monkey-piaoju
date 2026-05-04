import 'app_database_service.dart';
import 'database_provider_factory_native.dart'
    if (dart.library.js_interop) 'database_provider_factory_web.dart';

AppDatabaseService createAppDatabaseService() => createDatabaseService();
