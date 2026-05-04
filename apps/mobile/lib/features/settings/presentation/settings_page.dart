import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/widgets/app_shell_page.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/application/auth_state.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  static const routePath = '/settings';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authAsync = ref.watch(authControllerProvider);
    final authState = authAsync.valueOrNull ?? const AuthState.guest();

    return AppShellPage(
      title: '设置',
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const _GroupTitle('账户'),
          _SettingTile(
            title: '当前账号',
            subtitle: authState.isGuest ? '游客模式' : authState.displayName,
          ),
          _SettingTile(title: '会员状态', subtitle: authState.memberLabel),
          _SettingTile(title: '试用状态', subtitle: authState.trialStatusLabel),
          _SettingTile(title: '云空间', subtitle: authState.cloudSpaceLabel),
          _SettingTile(title: '云端状态', subtitle: authState.syncStatus),
          const _SettingTile(title: '绑定邮箱', subtitle: '用于接收票据到期提醒'),
          const SizedBox(height: 20),
          const _GroupTitle('OCR 与 AI'),
          const _SettingTile(
            title: 'OCR 引擎',
            subtitle: '默认优先使用本地 OCR；会员云端 OCR 的实际提供商由服务端环境变量决定。',
          ),
          const _SettingTile(
            title: 'AI 整理',
            subtitle: '会员 AI 整理默认通过服务端代理调用，实际模型与提供商由后端环境变量切换。',
          ),
        ],
      ),
    );
  }
}

class _GroupTitle extends StatelessWidget {
  const _GroupTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  const _SettingTile({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(subtitle,
              style: const TextStyle(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
