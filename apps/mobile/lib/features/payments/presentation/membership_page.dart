import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/widgets/app_shell_page.dart';
import '../../auth/application/auth_api_client.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/application/auth_state.dart';
import '../application/payment_api_client.dart';

class MembershipPage extends ConsumerStatefulWidget {
  const MembershipPage({
    super.key,
    this.paymentApiClient,
    this.authStateOverride,
  });

  static const routePath = '/membership';

  final PaymentApiClient? paymentApiClient;
  final AuthState? authStateOverride;

  @override
  ConsumerState<MembershipPage> createState() => _MembershipPageState();
}

class _MembershipPageState extends ConsumerState<MembershipPage> {
  @override
  Widget build(BuildContext context) {
    final authState = widget.authStateOverride ??
        (ref.watch(authControllerProvider).valueOrNull ??
            const AuthState.guest());

    return MembershipPageContent(
      authState: authState,
      paymentApiClient: widget.paymentApiClient,
      onRenewTrialMembership: _renewTrialMembership,
      onRefreshMembership: _refreshMembershipState,
    );
  }

  Future<void> _renewTrialMembership() async {
    await ref.read(authControllerProvider.notifier).renewTrialMembership();
    final latest =
        ref.read(authControllerProvider).valueOrNull ?? const AuthState.guest();
    if (!latest.hasMemberAccess) {
      throw const AuthException('试用会员尚未生效，请稍后刷新会员状态后重试');
    }
  }

  Future<void> _refreshMembershipState() async {
    await ref.read(authControllerProvider.notifier).refreshMembership();
  }
}

class MembershipPageContent extends StatefulWidget {
  const MembershipPageContent({
    super.key,
    required this.authState,
    this.paymentApiClient,
    this.onRenewTrialMembership,
    this.onRefreshMembership,
  });

  final AuthState authState;
  final PaymentApiClient? paymentApiClient;
  final Future<void> Function()? onRenewTrialMembership;
  final Future<void> Function()? onRefreshMembership;

  @override
  State<MembershipPageContent> createState() => _MembershipPageContentState();
}

class _MembershipPageContentState extends State<MembershipPageContent> {
  final _orderIdController = TextEditingController();
  final _externalOrderIdController = TextEditingController();
  bool _isRenewingTrial = false;
  bool _isRestoring = false;
  bool _isCheckingOrder = false;
  PaymentOrderStatusResult? _lastOrderStatus;
  String? _orderStatusMessage;

  PaymentApiClient get _paymentApiClient =>
      widget.paymentApiClient ?? PaymentApiClient();

  @override
  void dispose() {
    _orderIdController.dispose();
    _externalOrderIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = widget.authState;
    final canQueryOrder =
        !authState.isGuest && !_isCheckingOrder && _hasOrderIdentifier;

    return AppShellPage(
      title: '会员中心',
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '当前会员状态',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                _InfoRow(label: '账号', value: authState.displayName),
                _InfoRow(label: '会员', value: authState.memberLabel),
                _InfoRow(label: '云空间', value: authState.cloudSpaceLabel),
                _InfoRow(label: '云端状态', value: authState.syncStatus),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '试用会员',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                const Text(
                    '首个上线版本先提供 3 天试用会员。试用已到期，或距离到期不超过 12 小时时可以续期；每次续期后剩余试用时长仍不会超过 3 天。'),
                const SizedBox(height: 12),
                _InfoRow(label: '试用状态', value: authState.trialStatusLabel),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: authState.isGuest ||
                          _isRenewingTrial ||
                          !authState.canRenewTrial
                      ? null
                      : _renewTrialMembership,
                  child: Text(_isRenewingTrial
                      ? '处理中...'
                      : authState.trialEndsAt == null
                          ? '开启 3 天试用'
                          : '续期 3 天试用'),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: authState.isGuest || _isRestoring
                      ? null
                      : () => _refreshMembershipState(),
                  child: Text(_isRestoring ? '刷新中...' : '刷新云端会员状态'),
                ),
                if (authState.isGuest) ...[
                  const SizedBox(height: 12),
                  const Text('请先完成短信登录，再开启试用或刷新会员状态。'),
                ] else if (authState.isSuperAdmin) ...[
                  const SizedBox(height: 12),
                  const Text('开发者账号始终拥有全部会员能力，无需开启试用或恢复购买。'),
                ] else if (authState.isMember) ...[
                  const SizedBox(height: 12),
                  const Text('当前账号已开通付费会员，可直接使用会员能力；如有变更可手动刷新云端状态。'),
                ] else if (!authState.canRenewTrial) ...[
                  const SizedBox(height: 12),
                  const Text('当前试用仍在有效期且距离到期超过 12 小时，暂不开放续期。'),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          _SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '订单状态查询',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                const Text(
                  '当前版本先提供本地订单快照查询，方便后续接入真实支付后的“恢复购买”和查单兜底流程。请输入 orderId 或 externalOrderId 任一项。',
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _orderIdController,
                  enabled: !authState.isGuest && !_isCheckingOrder,
                  decoration: const InputDecoration(
                    labelText: '订单 ID（可选）',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _externalOrderIdController,
                  enabled: !authState.isGuest && !_isCheckingOrder,
                  decoration: const InputDecoration(
                    labelText: '外部订单号（可选）',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed:
                      canQueryOrder ? () => _queryOrderStatus(authState) : null,
                  child: Text(_isCheckingOrder ? '查询中...' : '查询订单状态'),
                ),
                if (authState.isGuest) ...[
                  const SizedBox(height: 12),
                  const Text('请先登录，再使用订单状态查询。'),
                ] else if (!_hasOrderIdentifier) ...[
                  const SizedBox(height: 12),
                  const Text('请输入 orderId 或 externalOrderId 后再查询。'),
                ],
                if (_orderStatusMessage != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _orderStatusMessage!,
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ],
                if (_lastOrderStatus != null) ...[
                  const SizedBox(height: 12),
                  _InfoRow(label: '订单状态', value: _lastOrderStatus!.status),
                  _InfoRow(
                    label: '外部订单号',
                    value: _lastOrderStatus!.externalOrderId.isEmpty
                        ? '未返回'
                        : _lastOrderStatus!.externalOrderId,
                  ),
                  _InfoRow(
                    label: '商品',
                    value: _lastOrderStatus!.productId.isEmpty
                        ? '未返回'
                        : _lastOrderStatus!.productId,
                  ),
                  _InfoRow(
                    label: '支付时间',
                    value: _lastOrderStatus!.paidAt == null ||
                            _lastOrderStatus!.paidAt!.isEmpty
                        ? '未支付'
                        : _lastOrderStatus!.paidAt!,
                  ),
                  if (_lastOrderStatus!.canRefreshMembership) ...[
                    const SizedBox(height: 8),
                    OutlinedButton(
                      onPressed: _isRestoring ? null : _refreshMembershipState,
                      child: Text(_isRestoring ? '刷新中...' : '订单已支付，刷新会员状态'),
                    ),
                  ],
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          const _SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '真实支付升级说明',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 8),
                Text(
                    '当前版本暂不接入真实支付渠道。服务端已预留订单创建、支付回调和后续订单查询的接口边界，后续升级时会在不改变会员中心主流程的前提下接入真实支付。'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _renewTrialMembership() async {
    setState(() => _isRenewingTrial = true);
    try {
      final handler = widget.onRenewTrialMembership;
      if (handler == null) {
        throw const AuthException('当前环境未配置试用会员续期操作');
      }
      await handler();
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('试用会员状态已更新')),
      );
    } on AuthException catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    } finally {
      if (mounted) {
        setState(() => _isRenewingTrial = false);
      }
    }
  }

  Future<void> _refreshMembershipState() async {
    setState(() => _isRestoring = true);
    try {
      final handler = widget.onRefreshMembership;
      if (handler == null) {
        throw const AuthException('当前环境未配置会员状态刷新操作');
      }
      await handler();
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('已刷新会员状态与试用信息')),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    } finally {
      if (mounted) {
        setState(() => _isRestoring = false);
      }
    }
  }

  bool get _hasOrderIdentifier {
    return _orderIdController.text.trim().isNotEmpty ||
        _externalOrderIdController.text.trim().isNotEmpty;
  }

  Future<void> _queryOrderStatus(AuthState authState) async {
    setState(() {
      _isCheckingOrder = true;
      _orderStatusMessage = null;
    });
    try {
      final result = await _paymentApiClient.getOrderStatus(
        current: authState,
        orderId: _orderIdController.text.trim(),
        externalOrderId: _externalOrderIdController.text.trim(),
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _lastOrderStatus = result;
        _orderStatusMessage = result.canRefreshMembership
            ? '订单已进入 paid 状态，可继续刷新会员状态。'
            : '当前仅返回本地订单状态快照，真实支付查单将在后续阶段接入。';
      });
    } on AuthException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _lastOrderStatus = null;
        _orderStatusMessage = error.message;
      });
    } finally {
      if (mounted) {
        setState(() => _isCheckingOrder = false);
      }
    }
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          SelectableText(
            value,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
