import 'package:flutter_test/flutter_test.dart';
import 'package:ticket_manager_app/features/auth/application/auth_state.dart';
import 'package:ticket_manager_app/features/auth/application/member_access.dart';

void main() {
  test('guest user cannot access member capabilities', () {
    const state = AuthState.guest();
    const access = MemberAccess(state);

    expect(access.canAccess(MemberCapability.aiSummary), isFalse);
    expect(
        access.lockMessage(MemberCapability.aiSummary), contains('请先登录并升级会员'));
  });

  test('free authenticated user cannot access member capabilities', () {
    const state = AuthState(
      mode: AuthMode.authenticated,
      userId: 'user-001',
      phone: '17709507662',
      token: 'token-001',
      memberStatus: 'inactive',
      memberPlan: 'free',
      isSuperAdmin: false,
      cloudSpaceUsed: 0,
      cloudSpaceQuota: 0,
      isMember: false,
      memberLabel: '免费版',
      syncStatus: '已登录，可继续升级会员并启用云端保存',
      cloudSpaceLabel: '0 MB / 0 MB',
    );
    const access = MemberAccess(state);

    expect(access.canAccess(MemberCapability.privacyVault), isFalse);
    expect(access.lockMessage(MemberCapability.privacyVault),
        contains('开启或续期 3 天试用会员'));
  });

  test('member user can access member capabilities', () {
    const state = AuthState(
      mode: AuthMode.authenticated,
      userId: 'user-002',
      phone: '17709507662',
      token: 'token-002',
      memberStatus: 'active',
      memberPlan: 'lifetime',
      isSuperAdmin: false,
      cloudSpaceUsed: 64,
      cloudSpaceQuota: 1024,
      isMember: true,
      memberLabel: 'lifetime',
      syncStatus: '已登录，可使用会员云能力',
      cloudSpaceLabel: '64 MB / 1 GB',
    );
    const access = MemberAccess(state);

    expect(access.canAccess(MemberCapability.cloudSync), isTrue);
    expect(access.unavailableMessage(MemberCapability.cloudSync),
        contains('后续阶段接入'));
  });

  test('trial user can access member capabilities', () {
    final state = AuthState(
      mode: AuthMode.authenticated,
      userId: 'user-003',
      phone: '17709507662',
      token: 'token-003',
      memberStatus: 'trial',
      memberPlan: 'free',
      trialEndsAt: DateTime.now().toUtc().add(const Duration(hours: 6)),
      isSuperAdmin: false,
      cloudSpaceUsed: 0,
      cloudSpaceQuota: 0,
      isMember: false,
      memberLabel: '试用会员',
      syncStatus: '试用中，可体验会员云能力',
      cloudSpaceLabel: '0 MB / 0 MB',
    );
    final access = MemberAccess(state);

    expect(access.canAccess(MemberCapability.aiSummary), isTrue);
  });

  test('super admin can access member capabilities', () {
    const state = AuthState(
      mode: AuthMode.authenticated,
      userId: 'user-admin',
      phone: '17709507662',
      token: 'token-admin',
      memberStatus: 'inactive',
      memberPlan: 'free',
      isSuperAdmin: true,
      isMember: false,
      memberLabel: '超级管理员',
      syncStatus: '开发者权限，已解锁全部能力',
      cloudSpaceLabel: '0 MB / 0 MB',
    );
    const access = MemberAccess(state);

    expect(access.canAccess(MemberCapability.cloudOcr), isTrue);
  });

  test('expired trial user gets trial renewal hint', () {
    final state = AuthState(
      mode: AuthMode.authenticated,
      userId: 'user-004',
      phone: '17709507662',
      token: 'token-004',
      memberStatus: 'inactive',
      memberPlan: 'free',
      trialEndsAt: DateTime.now().toUtc().subtract(const Duration(hours: 1)),
      isSuperAdmin: false,
      cloudSpaceUsed: 0,
      cloudSpaceQuota: 0,
      isMember: false,
      memberLabel: '免费版',
      syncStatus: '已登录，可继续升级会员并启用云端保存',
      cloudSpaceLabel: '0 MB / 0 MB',
    );
    final access = MemberAccess(state);

    expect(access.canAccess(MemberCapability.aiSummary), isFalse);
    expect(
        access.lockMessage(MemberCapability.aiSummary), contains('续期 3 天试用会员'));
  });
}
