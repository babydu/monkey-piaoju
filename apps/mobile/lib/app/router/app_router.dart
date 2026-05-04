import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/home/presentation/home_page.dart';
import '../../features/payments/presentation/membership_page.dart';
import '../../features/profile/presentation/profile_page.dart';
import '../../features/search/presentation/recycle_bin_page.dart';
import '../../features/search/presentation/search_page.dart';
import '../../features/settings/presentation/settings_page.dart';
import '../../features/sync/presentation/cloud_restore_page.dart';
import '../../features/tickets/presentation/ticket_detail_page.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: HomePage.routePath,
    routes: [
      GoRoute(
        path: HomePage.routePath,
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        path: ProfilePage.routePath,
        builder: (context, state) => const ProfilePage(),
      ),
      GoRoute(
        path: MembershipPage.routePath,
        builder: (context, state) => const MembershipPage(),
      ),
      GoRoute(
        path: SearchPage.routePath,
        builder: (context, state) => const SearchPage(),
      ),
      GoRoute(
        path: RecycleBinPage.routePath,
        builder: (context, state) => const RecycleBinPage(),
      ),
      GoRoute(
        path: SettingsPage.routePath,
        builder: (context, state) => const SettingsPage(),
      ),
      GoRoute(
        path: CloudRestorePage.routePath,
        builder: (context, state) => const CloudRestorePage(),
      ),
      GoRoute(
        path: '${TicketDetailPage.routePath}/:ticketId',
        builder: (context, state) => TicketDetailPage(
          ticketId: state.pathParameters['ticketId'] ?? '',
        ),
      ),
    ],
  );
});
