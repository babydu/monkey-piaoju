import 'package:flutter_test/flutter_test.dart';
import 'package:ticket_manager_app/features/auth/application/auth_api_client.dart';
import 'package:ticket_manager_app/features/auth/application/auth_state.dart';

void main() {
  test('fromPocketBasePayload parses authenticated member session', () {
    final state = AuthState.fromPocketBasePayload(
      <String, dynamic>{
        'token': 'session-token',
        'record': <String, dynamic>{
          'id': 'user-001',
          'phone': '13800000000',
          'memberStatus': 'active',
          'memberPlan': '年度会员',
        },
      },
    );

    expect(state.isGuest, isFalse);
    expect(state.userId, 'user-001');
    expect(state.phone, '13800000000');
    expect(state.token, 'session-token');
    expect(state.isMember, isTrue);
    expect(state.memberLabel, '年度会员');
  });

  test('fromPocketBasePayload parses real sms verify payload', () {
    final state = AuthState.fromPocketBasePayload(
      <String, dynamic>{
        'token': 'real-token',
        'record': <String, dynamic>{
          'id': 'jdj9euvz2oavu19',
          'phone': 17709507662,
          'cloudSpaceQuota': 0,
          'cloudSpaceUsed': 0,
          'memberExpireAt': '',
          'memberPlan': 'free',
          'memberStatus': 'inactive',
          'verified': true,
        },
      },
    );

    expect(state.isGuest, isFalse);
    expect(state.userId, 'jdj9euvz2oavu19');
    expect(state.phone, '17709507662');
    expect(state.memberPlan, 'free');
    expect(state.memberStatus, 'inactive');
    expect(state.isMember, isFalse);
    expect(state.memberLabel, '免费版');
    expect(state.cloudSpaceLabel, '0 MB / 0 MB');
    expect(state.syncStatus, '已登录，可继续升级会员并启用云端保存');
  });

  test('fromPocketBasePayload parses trial membership payload', () {
    final future = DateTime.now().toUtc().add(const Duration(hours: 24));
    final state = AuthState.fromPocketBasePayload(
      <String, dynamic>{
        'token': 'trial-token',
        'record': <String, dynamic>{
          'id': 'user-trial',
          'phone': '13800000000',
          'memberStatus': 'trial',
          'memberPlan': 'free',
          'trialEndsAt': future.toIso8601String(),
          'cloudSpaceUsed': 32,
          'cloudSpaceQuota': 256,
        },
      },
    );

    expect(state.isGuest, isFalse);
    expect(state.isMember, isFalse);
    expect(state.hasActiveTrial, isTrue);
    expect(state.hasMemberAccess, isTrue);
    expect(state.memberLabel, '试用会员');
    expect(state.syncStatus, '试用中，可体验会员云能力');
    expect(state.cloudSpaceLabel, '32 MB / 256 MB');
  });

  test('fromPocketBasePayload keeps cloud space values in MB units', () {
    final state = AuthState.fromPocketBasePayload(
      <String, dynamic>{
        'token': 'space-token',
        'record': <String, dynamic>{
          'id': 'user-space',
          'phone': '13800000000',
          'memberStatus': 'trial',
          'memberPlan': 'free',
          'cloudSpaceUsed': 3.5,
          'cloudSpaceQuota': 256,
        },
      },
    );

    expect(state.cloudSpaceUsed, 3.5);
    expect(state.cloudSpaceQuota, 256);
    expect(state.cloudSpaceLabel, '3.5 MB / 256 MB');
  });

  test('fromPocketBasePayload parses super admin payload', () {
    final state = AuthState.fromPocketBasePayload(
      <String, dynamic>{
        'token': 'admin-token',
        'record': <String, dynamic>{
          'id': 'user-admin',
          'phone': '13800000000',
          'role': 'super_admin',
        },
      },
    );

    expect(state.isSuperAdmin, isTrue);
    expect(state.hasMemberAccess, isTrue);
    expect(state.memberLabel, '超级管理员');
    expect(state.syncStatus, '开发者权限，已解锁全部能力');
  });

  test('json roundtrip preserves guest session', () {
    const state = AuthState.guest();

    final restored = AuthState.fromJson(state.toJson());

    expect(restored.isGuest, isTrue);
    expect(restored.memberLabel, '未开通');
    expect(restored.syncStatus, '未登录，不启用云端保存');
  });

  test('sms send result parses biz id and expiry', () {
    final result = SmsSendResult.fromJson(<String, dynamic>{
      'success': true,
      'requestId': 'request-1',
      'bizId': 'biz-1',
      'expireSeconds': 300,
      'intervalSeconds': 60,
    });

    expect(result.success, isTrue);
    expect(result.requestId, 'request-1');
    expect(result.bizId, 'biz-1');
    expect(result.expireSeconds, 300);
    expect(result.intervalSeconds, 60);
  });

  test('json roundtrip preserves authenticated session fields', () {
    const state = AuthState(
      mode: AuthMode.authenticated,
      userId: 'user-001',
      phone: '17709507662',
      token: 'token-001',
      memberStatus: 'inactive',
      memberPlan: 'free',
      isSuperAdmin: false,
      cloudSpaceUsed: 0,
      cloudSpaceQuota: 256,
      isMember: false,
      memberLabel: '免费版',
      syncStatus: '已登录，可继续升级会员并启用云端保存',
      cloudSpaceLabel: '0 MB / 256 MB',
    );

    final restored = AuthState.fromJson(state.toJson());

    expect(restored.userId, 'user-001');
    expect(restored.phone, '17709507662');
    expect(restored.memberStatus, 'inactive');
    expect(restored.memberPlan, 'free');
    expect(restored.isSuperAdmin, isFalse);
    expect(restored.cloudSpaceQuota, 256);
    expect(restored.memberLabel, '免费版');
    expect(restored.cloudSpaceLabel, '0 MB / 256 MB');
  });

  test('fromJson recomputes expired trial derived labels', () {
    final expiredTrial =
        DateTime.now().toUtc().subtract(const Duration(hours: 2));

    final restored = AuthState.fromJson(<String, dynamic>{
      'mode': AuthMode.authenticated.name,
      'userId': 'user-restore-1',
      'phone': '17709507662',
      'token': 'token-restore-1',
      'memberStatus': 'trial',
      'memberPlan': 'free',
      'trialEndsAt': expiredTrial.toIso8601String(),
      'isMember': false,
      'isSuperAdmin': false,
      'memberLabel': '试用会员',
      'syncStatus': '试用中，可体验会员云能力',
      'cloudSpaceLabel': '0 MB / 0 MB',
    });

    expect(restored.hasActiveTrial, isFalse);
    expect(restored.trialExpired, isTrue);
    expect(restored.memberLabel, '试用已到期');
    expect(restored.syncStatus, '已登录，可继续升级会员并启用云端保存');
  });

  test('canRenewTrial handles empty and boundary windows', () {
    const withoutTrial = AuthState(
      mode: AuthMode.authenticated,
      userId: 'user-window-0',
      phone: '17709507662',
      token: 'token-window-0',
      memberStatus: 'inactive',
      memberPlan: 'free',
      isSuperAdmin: false,
      isMember: false,
      memberLabel: '免费版',
      syncStatus: '已登录，可继续升级会员并启用云端保存',
      cloudSpaceLabel: '0 MB / 0 MB',
    );
    final expiredTrial = AuthState(
      mode: AuthMode.authenticated,
      userId: 'user-window-1',
      phone: '17709507662',
      token: 'token-window-1',
      memberStatus: 'trial_expired',
      memberPlan: 'free',
      trialEndsAt: DateTime.now().toUtc().subtract(const Duration(minutes: 1)),
      isSuperAdmin: false,
      isMember: false,
      memberLabel: '试用已到期',
      syncStatus: '已登录，可继续升级会员并启用云端保存',
      cloudSpaceLabel: '0 MB / 0 MB',
    );
    final insideWindow = AuthState(
      mode: AuthMode.authenticated,
      userId: 'user-window-2',
      phone: '17709507662',
      token: 'token-window-2',
      memberStatus: 'trial',
      memberPlan: 'free',
      trialEndsAt:
          DateTime.now().toUtc().add(const Duration(hours: 11, minutes: 59)),
      isSuperAdmin: false,
      isMember: false,
      memberLabel: '试用会员',
      syncStatus: '试用中，可体验会员云能力',
      cloudSpaceLabel: '0 MB / 0 MB',
    );
    final outsideWindow = AuthState(
      mode: AuthMode.authenticated,
      userId: 'user-window-3',
      phone: '17709507662',
      token: 'token-window-3',
      memberStatus: 'trial',
      memberPlan: 'free',
      trialEndsAt:
          DateTime.now().toUtc().add(const Duration(hours: 12, minutes: 1)),
      isSuperAdmin: false,
      isMember: false,
      memberLabel: '试用会员',
      syncStatus: '试用中，可体验会员云能力',
      cloudSpaceLabel: '0 MB / 0 MB',
    );

    expect(withoutTrial.canRenewTrial, isTrue);
    expect(expiredTrial.canRenewTrial, isTrue);
    expect(insideWindow.canRenewTrial, isTrue);
    expect(outsideWindow.canRenewTrial, isFalse);
  });
}
