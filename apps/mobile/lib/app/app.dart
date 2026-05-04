import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/sync/application/sync_providers.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

class TicketManagerApp extends ConsumerStatefulWidget {
  const TicketManagerApp({super.key});

  @override
  ConsumerState<TicketManagerApp> createState() => _TicketManagerAppState();
}

class _TicketManagerAppState extends ConsumerState<TicketManagerApp>
    with WidgetsBindingObserver {
  static const _autoSyncCooldown = Duration(seconds: 30);

  DateTime? _lastLifecycleSyncAt;
  Timer? _periodicSyncTimer;
  bool _isForeground = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startPeriodicSyncTimer();
  }

  @override
  void dispose() {
    _periodicSyncTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _isForeground = true;
      return;
    }

    if (state != AppLifecycleState.paused &&
        state != AppLifecycleState.detached) {
      return;
    }

    _isForeground = false;

    _triggerSyncIfAllowed(
      useCooldown: true,
      requireForeground: false,
    );
  }

  void _startPeriodicSyncTimer() {
    final interval = ref.read(syncPeriodicIntervalProvider);
    if (interval <= Duration.zero) {
      return;
    }

    _periodicSyncTimer = Timer.periodic(interval, (_) {
      _triggerSyncIfAllowed(
        useCooldown: false,
        requireForeground: true,
      );
    });
  }

  void _triggerSyncIfAllowed({
    required bool useCooldown,
    required bool requireForeground,
  }) {
    if (requireForeground && !_isForeground) {
      return;
    }

    final authState = ref.read(syncLifecycleAuthStateProvider);
    if (authState.isGuest || ref.read(syncLifecycleIsSyncingProvider)) {
      return;
    }

    if (useCooldown) {
      final now = DateTime.now();
      final lastSyncAt = _lastLifecycleSyncAt;
      if (lastSyncAt != null &&
          now.difference(lastSyncAt) < _autoSyncCooldown) {
        return;
      }
      _lastLifecycleSyncAt = now;
    }

    final trigger = ref.read(syncLifecycleTriggerProvider);
    Future<void>(() async {
      try {
        await trigger(current: authState);
      } catch (_) {
        // Ignore lifecycle sync failures and keep foreground flow responsive.
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: '票据管理',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      routerConfig: router,
    );
  }
}
