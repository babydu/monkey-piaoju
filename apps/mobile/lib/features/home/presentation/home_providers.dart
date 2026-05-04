import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/database/database_models.dart';
import '../../../core/database/database_provider.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/application/auth_state.dart';

final homePageDataProvider = FutureProvider<HomePageData>((ref) async {
  final database = ref.watch(appDatabaseProvider);
  final authState =
      ref.watch(authControllerProvider).valueOrNull ?? const AuthState.guest();
  if (AppConfig.enableDemoSeed) {
    await database.seedDemoDataIfEmpty();
  }
  final tags = await database.getAllTags(userId: authState.userId);
  final collections =
      await database.getAllCollections(userId: authState.userId);
  final tickets = await database.getHomeTickets(userId: authState.userId);

  return HomePageData(
    tags: tags,
    collections: collections,
    tickets: tickets,
  );
});

class HomePageData {
  const HomePageData({
    required this.tags,
    required this.collections,
    required this.tickets,
  });

  final List<AppTag> tags;
  final List<TicketCollection> collections;
  final List<TicketCardRecord> tickets;
}
