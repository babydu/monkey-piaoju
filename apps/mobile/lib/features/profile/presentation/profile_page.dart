import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/widgets/app_shell_page.dart';
import '../../auth/application/auth_api_client.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/application/auth_state.dart';
import '../../payments/presentation/membership_page.dart';
import '../../sync/application/sync_providers.dart';
import '../../sync/presentation/cloud_restore_page.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  static const routePath = '/profile';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const AppShellPage(
      title: '个人中心',
      child: _ProfileContent(),
    );
  }
}

class _ProfileContent extends ConsumerWidget {
  const _ProfileContent();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authAsync = ref.watch(authControllerProvider);
    final syncAsync = ref.watch(syncControllerProvider);
    final authState = authAsync.valueOrNull ?? const AuthState.guest();
    final isBusy = authAsync.isLoading;
    final isSyncing = syncAsync.isLoading;
    final latestCloudSaveAtAsync = ref.watch(latestCloudSaveAtProvider);
    final latestCloudSaveSummaryAsync =
        ref.watch(latestCloudSaveSummaryProvider);
    final cloudSaveProgressHintAsync = ref.watch(cloudSaveProgressHintProvider);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CircleAvatar(
                radius: 26,
                backgroundColor: AppColors.chipBackground,
              ),
              const SizedBox(height: 12),
              Text(
                authState.displayName,
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(authState.description),
              if (isBusy) ...[
                const SizedBox(height: 12),
                const LinearProgressIndicator(minHeight: 3),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        _InfoTile(title: '会员状态', value: authState.memberLabel),
        _InfoTile(title: '试用状态', value: authState.trialStatusLabel),
        _InfoTile(title: '云空间', value: authState.cloudSpaceLabel),
        _InfoTile(title: '云端状态', value: authState.syncStatus),
        _InfoTile(
          title: '保存进度',
          value: cloudSaveProgressHintAsync.when(
            data: (value) => value,
            loading: () => '检查中...',
            error: (error, stackTrace) => '暂时无法判断',
          ),
        ),
        _InfoTile(
          title: '最近成功保存时间',
          value: latestCloudSaveAtAsync.when(
            data: (value) => _formatCloudSaveTime(value),
            loading: () => '读取中...',
            error: (error, stackTrace) => '暂时无法读取',
          ),
        ),
        _InfoTile(
          title: '最近保存',
          value: latestCloudSaveSummaryAsync.when(
            data: (summary) {
              if (summary == null) {
                return '暂无云端保存记录';
              }
              final imageSummary = summary.uploadedImages > 0 ||
                      summary.failedImages > 0
                  ? '，图片 ${summary.uploadedImages} 成功/${summary.failedImages} 失败'
                  : '';
              return '票据 ${summary.acceptedTickets}/${summary.totalTickets}，标签 ${summary.acceptedTags}/${summary.totalTags}，合集 ${summary.acceptedCollections}/${summary.totalCollections}$imageSummary';
            },
            loading: () => '读取中...',
            error: (error, stackTrace) => '暂时无法读取',
          ),
        ),
        const SizedBox(height: 8),
        if (authState.isGuest) ...[
          ElevatedButton(
            onPressed: isBusy
                ? null
                : () => _showPhoneLoginDialog(context: context, ref: ref),
            child: const Text('短信验证码登录'),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: isBusy
                ? null
                : () =>
                    ref.read(authControllerProvider.notifier).continueAsGuest(),
            child: const Text('继续以游客使用'),
          ),
        ] else ...[
          ElevatedButton(
            onPressed: () => context.push(MembershipPage.routePath),
            child: const Text('进入会员中心'),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: isBusy || isSyncing
                ? null
                : () async {
                    try {
                      final result = await ref
                          .read(syncControllerProvider.notifier)
                          .pushMetadataSnapshot(current: authState);
                      if (!context.mounted) {
                        return;
                      }
                      final totalWarnings = result.metadata.warnings.length +
                          result.ticketImages.warnings.length;
                      final warningSuffix =
                          totalWarnings == 0 ? '' : '，附带 $totalWarnings 条提醒';
                      final imageSuffix = result.ticketImages.failedCount > 0
                          ? '；图片成功 ${result.ticketImages.uploadedCount} 张，失败 ${result.ticketImages.failedCount} 张，系统会继续重试'
                          : result.ticketImages.uploadedCount > 0
                              ? '；图片已处理 ${result.ticketImages.uploadedCount} 张'
                              : '';
                      await ref
                          .read(authControllerProvider.notifier)
                          .refreshMembership();
                      ref.invalidate(cloudSavePendingProvider);
                      ref.invalidate(latestCloudSaveAtProvider);
                      ref.invalidate(latestCloudSaveSummaryProvider);
                      ref.invalidate(cloudRestorePreparationProvider);
                      ref.invalidate(cloudSaveRetryHintProvider);
                      ref.invalidate(cloudSaveProgressHintProvider);
                      if (!context.mounted) {
                        return;
                      }
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '已更新云端内容：票据 ${result.metadata.acceptedTickets}/${result.metadata.totalTickets}、标签 ${result.metadata.acceptedTags}/${result.metadata.totalTags}、合集 ${result.metadata.acceptedCollections}/${result.metadata.totalCollections}$warningSuffix$imageSuffix',
                          ),
                        ),
                      );
                    } catch (error) {
                      if (!context.mounted) {
                        return;
                      }
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(error.toString())),
                      );
                    }
                  },
            child: Text(isSyncing ? '保存中...' : '保存到云端'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: isBusy || isSyncing
                ? null
                : () => context.push(CloudRestorePage.routePath),
            icon: const Icon(Icons.cloud_download_outlined),
            label: const Text('从云端恢复'),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: isBusy
                ? null
                : () async {
                    try {
                      await ref
                          .read(authControllerProvider.notifier)
                          .refreshMembership();
                      if (!context.mounted) {
                        return;
                      }
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('会员状态已刷新')),
                      );
                    } catch (error) {
                      if (!context.mounted) {
                        return;
                      }
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(error.toString())),
                      );
                    }
                  },
            child: const Text('刷新会员状态'),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: isBusy
                ? null
                : () => ref.read(authControllerProvider.notifier).signOut(),
            child: const Text('退出登录'),
          ),
        ],
      ],
    );
  }

  Future<void> _showPhoneLoginDialog({
    required BuildContext context,
    required WidgetRef ref,
  }) {
    return showDialog<void>(
      context: context,
      builder: (context) => _PhoneLoginDialog(ref: ref),
    );
  }
}

String _formatCloudSaveTime(String? value) {
  final text = value?.trim();
  if (text == null || text.isEmpty) {
    return '尚未保存到云端';
  }

  final parsed = DateTime.tryParse(text);
  if (parsed == null) {
    return text;
  }

  final local = parsed.toLocal();
  String twoDigits(int value) => value.toString().padLeft(2, '0');
  return '${local.year}-${twoDigits(local.month)}-${twoDigits(local.day)} ${twoDigits(local.hour)}:${twoDigits(local.minute)}';
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({required this.title, required this.value});

  final String title;
  final String value;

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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

class _PhoneLoginDialog extends StatefulWidget {
  const _PhoneLoginDialog({required this.ref});

  final WidgetRef ref;

  @override
  State<_PhoneLoginDialog> createState() => _PhoneLoginDialogState();
}

class _PhoneLoginDialogState extends State<_PhoneLoginDialog> {
  final _phoneController = TextEditingController();
  final _codeController = TextEditingController();
  bool _isSubmitting = false;
  bool _hasSentCodeSuccessfully = false;
  String? _lastSentPhone;
  String? _lastBizId;
  int? _lastExpireSeconds;

  @override
  void dispose() {
    _phoneController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('短信验证码登录'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            onChanged: (_) => _clearSentCodeState(),
            decoration: const InputDecoration(labelText: '手机号'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _codeController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: '验证码'),
          ),
          if (_lastExpireSeconds != null) ...[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '验证码有效期约 ${_lastExpireSeconds!} 秒',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        TextButton(
          onPressed: _isSubmitting ? null : _sendCode,
          child: const Text('发送验证码'),
        ),
        FilledButton(
          onPressed: _isSubmitting ? null : _verifyCode,
          child: const Text('登录'),
        ),
      ],
    );
  }

  Future<void> _sendCode() async {
    final phone = _phoneController.text.trim();
    final phoneError = _validatePhone(phone);
    if (phoneError != null) {
      _showMessage(phoneError);
      return;
    }

    setState(() {
      _isSubmitting = true;
    });
    try {
      final result =
          await widget.ref.read(authControllerProvider.notifier).sendSmsCode(
                phone: phone,
              );
      if (!mounted) {
        return;
      }
      setState(() {
        _hasSentCodeSuccessfully = true;
        _lastSentPhone = _normalizePhone(phone);
        _lastBizId = result.bizId;
        _lastExpireSeconds = result.expireSeconds;
      });
      _showMessage('验证码已发送');
    } on AuthException catch (error) {
      _clearSentCodeState();
      _showMessage(error.message);
    } catch (_) {
      _clearSentCodeState();
      _showMessage('验证码发送失败，请稍后重试');
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  Future<void> _verifyCode() async {
    final phone = _phoneController.text.trim();
    final code = _codeController.text.trim();
    final phoneError = _validatePhone(phone);
    if (phoneError != null) {
      _showMessage(phoneError);
      return;
    }
    if (code.isEmpty) {
      _showMessage('请输入验证码');
      return;
    }
    if (!_hasSentCodeSuccessfully ||
        _lastBizId == null ||
        _lastSentPhone != _normalizePhone(phone)) {
      _clearSentCodeState();
      _showMessage('请先成功发送验证码');
      return;
    }

    setState(() {
      _isSubmitting = true;
    });
    try {
      await widget.ref.read(authControllerProvider.notifier).verifySmsCode(
            phone: phone,
            code: code,
            bizId: _lastBizId,
          );
      if (!mounted) {
        return;
      }
      final authState = widget.ref.read(authControllerProvider).valueOrNull ??
          const AuthState.guest();
      if (!authState.isAuthenticated) {
        _showMessage('登录结果无效，请重新获取验证码后再试');
        return;
      }
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('登录成功，已切换为云端账号')),
      );
    } on AuthException catch (error) {
      _showMessage(error.message);
    } catch (_) {
      _showMessage('登录失败，请稍后重试');
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _clearSentCodeState() {
    if (!mounted) {
      _hasSentCodeSuccessfully = false;
      _lastSentPhone = null;
      _lastBizId = null;
      _lastExpireSeconds = null;
      return;
    }
    setState(() {
      _hasSentCodeSuccessfully = false;
      _lastSentPhone = null;
      _lastBizId = null;
      _lastExpireSeconds = null;
    });
  }

  String _normalizePhone(String phone) {
    return phone.replaceAll(RegExp(r'\s+'), '');
  }

  String? _validatePhone(String phone) {
    if (phone.isEmpty) {
      return '请先输入手机号';
    }
    final normalized = _normalizePhone(phone);
    if (!RegExp(r'^\+?[0-9]{11,20}$').hasMatch(normalized)) {
      return '请输入有效的手机号';
    }
    return null;
  }
}
