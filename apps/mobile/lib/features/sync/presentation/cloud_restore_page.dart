import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/app_shell_page.dart';
import '../../auth/application/auth_state.dart';
import '../application/sync_providers.dart';
import '../application/sync_service.dart';

class CloudRestorePage extends ConsumerWidget {
  const CloudRestorePage({super.key});

  static const routePath = '/cloud-restore';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(syncLifecycleAuthStateProvider);
    final restorePreparationAsync = ref.watch(cloudRestorePreparationProvider);
    final restoreController = ref.watch(cloudRestoreControllerProvider);
    final isRestoring = restoreController.isLoading;
    final restorePreparationMessage = restorePreparationAsync.when(
      data: _buildLocalPreparationMessage,
      loading: () => '正在检查本地是否还有未保存内容...',
      error: (error, stackTrace) => '暂时无法判断本地是否还有未保存内容，建议恢复前先主动执行一次云端保存。',
    );
    final restoreRiskMessage = restorePreparationAsync.when(
      data: _buildRestoreRiskMessage,
      loading: () => '正在分析最近一次云端保存摘要的恢复风险...',
      error: (error, stackTrace) => '最近一次云端保存摘要暂时无法读取。为避免恢复歧义，建议先重新执行一次云端保存。',
    );
    final imageUploadPreparationMessage = restorePreparationAsync.when(
      data: _buildImagePreparationMessage,
      loading: () => '正在检查是否还有图片待补传...',
      error: (error, stackTrace) =>
          '暂时无法读取图片补传进度。建议恢复前再次执行一次云端保存，确保图片状态与元数据保持一致。',
    );
    final restoreReadyMessage = restorePreparationAsync.when(
      data: (report) =>
          _buildRestoreReadyMessage(authState: authState, report: report),
      loading: () => '正在汇总本地变更、云端摘要和图片补传状态，请稍候。',
      error: (error, stackTrace) => '当前恢复前检查还不完整。建议先重新执行一次云端保存，再等待完整恢复能力开放。',
    );
    final restoreReadyTone = restorePreparationAsync.when(
      data: (report) =>
          _buildRestoreReadyTone(authState: authState, report: report),
      loading: () => _AdviceTone.info,
      error: (error, stackTrace) => _AdviceTone.warning,
    );
    final canRestore = !authState.isGuest &&
        !isRestoring &&
        restorePreparationAsync.valueOrNull?.latestSummary != null;

    return AppShellPage(
      title: '从云端恢复',
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '恢复准备状态',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                _AdviceBanner(
                  title: '当前检查结论',
                  message: restoreReadyMessage,
                  tone: restoreReadyTone,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '恢复前基础提醒',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                _AdviceBanner(
                  title: '本地内容检查',
                  message: restorePreparationMessage,
                  tone: restorePreparationAsync.when(
                    data: (report) => (report?.hasPendingLocalChanges ?? false)
                        ? _AdviceTone.warning
                        : _AdviceTone.info,
                    loading: () => _AdviceTone.info,
                    error: (error, stackTrace) => _AdviceTone.warning,
                  ),
                ),
                const SizedBox(height: 12),
                _AdviceBanner(
                  title: '云端摘要风险',
                  message: restoreRiskMessage,
                  tone: restorePreparationAsync.when(
                    data: (report) {
                      final summary = report?.latestSummary;
                      return summary == null || !summary.hasUploadedImages
                          ? _AdviceTone.warning
                          : _AdviceTone.info;
                    },
                    loading: () => _AdviceTone.info,
                    error: (error, stackTrace) => _AdviceTone.warning,
                  ),
                ),
                const SizedBox(height: 12),
                _AdviceBanner(
                  title: '图片补传进度',
                  message: imageUploadPreparationMessage,
                  tone: restorePreparationAsync.when(
                    data: (report) => (report?.pendingImageUploads ?? 0) > 0
                        ? _AdviceTone.warning
                        : _AdviceTone.info,
                    loading: () => _AdviceTone.info,
                    error: (error, stackTrace) => _AdviceTone.warning,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '最近一次云端保存',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                _StatusRow(title: '当前账号', value: authState.displayName),
                restorePreparationAsync.when(
                  data: (report) {
                    final summary = report?.latestSummary;
                    final latestSyncedAt = report?.latestSyncedAt;
                    final latestSaveTime =
                        latestSyncedAt == null || latestSyncedAt.trim().isEmpty
                            ? '尚未保存到云端'
                            : _formatCloudSaveTime(latestSyncedAt);
                    if (summary == null) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _StatusRow(title: '最近成功保存时间', value: latestSaveTime),
                          const Padding(
                            padding: EdgeInsets.only(top: 4),
                            child: Text('当前还没有可用于恢复的云端保存摘要。'),
                          ),
                        ],
                      );
                    }

                    final saveMode =
                        summary.syncMode == 'incremental' ? '增量保存' : '全量保存';
                    final imageState = summary.failedImages > 0
                        ? '图片成功 ${summary.uploadedImages}，失败 ${summary.failedImages}'
                        : summary.uploadedImages > 0
                            ? '图片已随本次云端保存处理'
                            : '本次未包含新的图片上传';
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _StatusRow(title: '最近成功保存时间', value: latestSaveTime),
                        _StatusRow(title: '保存方式', value: saveMode),
                        _StatusRow(
                          title: '票据同步',
                          value:
                              '${summary.acceptedTickets}/${summary.totalTickets}',
                        ),
                        _StatusRow(
                          title: '标签同步',
                          value: '${summary.acceptedTags}/${summary.totalTags}',
                        ),
                        _StatusRow(
                          title: '合集同步',
                          value:
                              '${summary.acceptedCollections}/${summary.totalCollections}',
                        ),
                        _StatusRow(title: '图片状态', value: imageState),
                        _StatusRow(
                          title: '提醒数量',
                          value: '${summary.warningCount} 条',
                        ),
                        _StatusRow(title: '状态说明', value: summary.message),
                      ],
                    );
                  },
                  loading: () => const Padding(
                    padding: EdgeInsets.only(top: 4),
                    child: Text('正在读取最近一次云端保存摘要...'),
                  ),
                  error: (error, stackTrace) => const Padding(
                    padding: EdgeInsets.only(top: 4),
                    child: Text('最近一次云端保存摘要暂时无法读取。'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const _SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '恢复模式',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 12),
                Text('后续恢复会提供“覆盖恢复”和“合并恢复”两种方式。当前阶段先保留基础提醒，不展开复杂影响说明。'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: canRestore
                ? () async {
                    try {
                      final result = await ref
                          .read(cloudRestoreControllerProvider.notifier)
                          .restoreMissingTicketsFromSnapshot(
                            current: authState,
                          );
                      if (!context.mounted) {
                        return;
                      }
                      final message = result.restoredCount > 0
                          ? '已从云端恢复 ${result.restoredCount} 张缺失票据；已存在 ${result.skippedExistingCount} 张未重复导入。'
                          : '没有恢复新的票据；已存在 ${result.skippedExistingCount} 张同 ID 票据。';
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(message)),
                      );
                    } on Object catch (error) {
                      if (!context.mounted) {
                        return;
                      }
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('云端恢复失败：$error')),
                      );
                    }
                  }
                : null,
            icon: isRestoring
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.cloud_download_outlined),
            label: Text(isRestoring ? '正在恢复缺失票据...' : '恢复缺失票据'),
          ),
          const SizedBox(height: 8),
          Text(
            authState.isGuest
                ? '当前仍是游客模式。后续恢复能力会面向已登录云端账号开放。'
                : canRestore
                    ? '当前恢复只会补回本地缺失的云端票据，不会覆盖本地已存在内容。'
                    : '请先确保当前账号至少已有一次成功的云端保存。',
            style: const TextStyle(color: Colors.black54),
          ),
        ],
      ),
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

String _buildRestoreReadyMessage({
  required AuthState authState,
  required CloudRestorePreparation? report,
}) {
  if (authState.isGuest) {
    return '当前仍是游客模式。后续恢复能力会面向已登录云端账号开放。';
  }

  final summary = report?.latestSummary;

  if (summary == null) {
    return '当前还没有可用于恢复的云端保存摘要。请先完成至少一次云端保存。';
  }
  if (report?.hasPendingLocalChanges ?? false) {
    return '当前设备还有未保存到云端的本地变更。建议先保存到云端，再基于同一批摘要执行恢复。';
  }
  if ((report?.pendingImageUploads ?? 0) > 0) {
    return '最近一次云端保存摘要已可读取，但仍有图片补传任务未完成。建议等待图片补传稳定后再恢复。';
  }
  if (summary.failedImages > 0) {
    return '最近一次云端保存中存在图片上传失败记录。后续恢复前需要优先校验该批图片是否已补齐。';
  }

  return '当前恢复前检查已通过：本地没有待保存变更，最近一次云端保存摘要可用，也没有待补传图片。';
}

_AdviceTone _buildRestoreReadyTone({
  required AuthState authState,
  required CloudRestorePreparation? report,
}) {
  final message = _buildRestoreReadyMessage(
    authState: authState,
    report: report,
  );
  return message.contains('已通过') ? _AdviceTone.info : _AdviceTone.warning;
}

String _buildLocalPreparationMessage(CloudRestorePreparation? report) {
  if (report == null) {
    return '当前仍是游客模式。后续恢复能力会面向已登录云端账号开放。';
  }
  return report.hasPendingLocalChanges
      ? '当前设备还有未保存到云端的本地变更。建议先回到个人中心执行“保存到云端”，再等待恢复功能开放。'
      : '当前本地内容已是最新状态。后续恢复功能开放后，可以基于最近一次云端保存摘要继续操作。';
}

String _buildRestoreRiskMessage(CloudRestorePreparation? report) {
  final summary = report?.latestSummary;
  if (summary == null) {
    return '当前还没有可用于恢复的云端保存摘要。后续请先完成至少一次云端保存，再进行恢复。';
  }
  if (summary.hasUploadedImages) {
    return '最近一次云端保存已包含票据图片结果。后续恢复时会尽量按同一批次恢复票据内容和图片引用，减少额外的用户理解成本。';
  }
  return '最近一次云端保存摘要里还没有图片上传结果。后续恢复时需要优先校验该批票据是否只有元数据而缺少图片文件。';
}

String _buildImagePreparationMessage(CloudRestorePreparation? report) {
  if (report == null) {
    return '当前仍是游客模式。后续恢复能力会面向已登录云端账号开放。';
  }
  if (report.pendingImageUploads > 0) {
    return '还有 ${report.pendingImageUploads} 张票据图片待补传，系统会在后续自动重试，也可以手动再次保存到云端。';
  }
  return '当前没有检测到待补传图片。后续恢复时可以优先复用最近一次已确认上传完成的图片结果。';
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
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: child,
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(color: Colors.black54),
            ),
          ),
        ],
      ),
    );
  }
}

enum _AdviceTone { info, warning }

class _AdviceBanner extends StatelessWidget {
  const _AdviceBanner({
    required this.title,
    required this.message,
    required this.tone,
  });

  final String title;
  final String message;
  final _AdviceTone tone;

  @override
  Widget build(BuildContext context) {
    final backgroundColor = tone == _AdviceTone.warning
        ? const Color(0xFFFFF7ED)
        : const Color(0xFFF8FAFC);
    final borderColor = tone == _AdviceTone.warning
        ? const Color(0xFFF59E0B)
        : const Color(0xFFE5E7EB);
    final icon = tone == _AdviceTone.warning
        ? Icons.warning_amber_rounded
        : Icons.info_outline;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: borderColor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(message),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
