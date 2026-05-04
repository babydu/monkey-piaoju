import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/config/app_config.dart';
import '../../../core/database/database_models.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/platform/local_image.dart';
import '../../auth/application/auth_api_client.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/application/auth_state.dart';
import '../../auth/application/member_access.dart';
import '../../home/presentation/home_providers.dart';
import '../../ocr/application/local_ocr_service.dart';
import '../../ocr/application/ocr_providers.dart';

final ticketDetailProvider =
    FutureProvider.family<TicketDetailRecord?, String>((ref, ticketId) async {
  final database = ref.watch(appDatabaseProvider);
  final authState =
      ref.watch(authControllerProvider).valueOrNull ?? const AuthState.guest();
  return database.getTicketDetail(ticketId, userId: authState.userId);
});

class TicketDetailPage extends ConsumerStatefulWidget {
  const TicketDetailPage({super.key, required this.ticketId});

  static const routePath = '/tickets';

  final String ticketId;

  static String buildPath(String ticketId) => '$routePath/$ticketId';

  @override
  ConsumerState<TicketDetailPage> createState() => _TicketDetailPageState();
}

class _TicketDetailPageState extends ConsumerState<TicketDetailPage> {
  final _titleController = TextEditingController();
  final _ocrEditedController = TextEditingController();
  final _remarkController = TextEditingController();
  bool _isSaving = false;
  bool _isRunningOcr = false;
  bool _isRunningCloudOcr = false;
  bool _isRunningAiSummary = false;
  String? _ocrStatusMessage;
  String? _aiStatusMessage;
  String? _lastSyncedVersion;

  @override
  void dispose() {
    _titleController.dispose();
    _ocrEditedController.dispose();
    _remarkController.dispose();
    super.dispose();
  }

  Future<void> _saveDraft() async {
    final authState =
        ref.read(authControllerProvider).valueOrNull ?? const AuthState.guest();
    setState(() {
      _isSaving = true;
    });

    try {
      final didSave = await ref.read(appDatabaseProvider).updateTicketDraft(
            ticketId: widget.ticketId,
            userId: authState.userId,
            title: _titleController.text.trim(),
            ocrEditedText: _ocrEditedController.text.trim(),
            remark: _remarkController.text.trim(),
          );
      if (!didSave) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('票据不存在或已被移除，未能保存变更'),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
        return;
      }

      ref.invalidate(ticketDetailProvider(widget.ticketId));
      ref.invalidate(homePageDataProvider);

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('票据草稿已保存')),
      );
      Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('保存票据草稿失败，请稍后重试'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  void _syncControllers(TicketDetailRecord ticket) {
    final currentVersion = '${ticket.id}:${ticket.updatedAt}';
    if (_lastSyncedVersion == currentVersion) {
      return;
    }

    _titleController.text = ticket.title;
    _ocrEditedController.text =
        ticket.ocrEditedText.isEmpty ? ticket.ocrRawText : ticket.ocrEditedText;
    _remarkController.text = ticket.remark;
    _lastSyncedVersion = currentVersion;
  }

  void _showFeatureMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  bool _hasRecognizedOcr(TicketDetailRecord ticket) {
    final text = ticket.ocrRawText.trim();
    if (text.isEmpty) {
      return false;
    }

    return !text.contains('等待本地 OCR 识别');
  }

  Future<void> _showOcrRetryOptions(TicketDetailRecord ticket) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('选择识别方式'),
          content: const Text('继续使用本地 OCR，或切换到云端 OCR。'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _runLocalOcr(ticket);
              },
              child: const Text('继续本地 OCR'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                if (ref.read(memberAccessProvider).canAccess(
                      MemberCapability.cloudOcr,
                    )) {
                  _runCloudOcr(ticket);
                  return;
                }
                _handleMemberFeatureTap(MemberCapability.cloudOcr);
              },
              child: const Text('云端 OCR'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _runCloudOcr(TicketDetailRecord ticket) async {
    final authState =
        ref.read(authControllerProvider).valueOrNull ?? const AuthState.guest();

    setState(() {
      _isRunningCloudOcr = true;
      _ocrStatusMessage = null;
    });

    try {
      final result = await ref.read(cloudVisionServiceProvider).runCloudOcr(
            current: authState,
            ticket: ticket,
          );
      final didSave =
          await ref.read(appDatabaseProvider).updateTicketOcrRawText(
                ticketId: ticket.id,
                userId: authState.userId,
                ocrRawText: result.text,
              );
      if (!didSave) {
        throw const AuthException('票据不存在或已被移除，无法写入云端 OCR 结果');
      }

      ref.invalidate(ticketDetailProvider(ticket.id));
      ref.invalidate(homePageDataProvider);
      if (!mounted) {
        return;
      }

      final message = '${result.message}，来源：${result.provider}';
      setState(() {
        _ocrStatusMessage = message;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } on AuthException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _ocrStatusMessage = error.message;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.message),
          backgroundColor: Colors.redAccent,
        ),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      const fallbackMessage = '云端 OCR 执行失败，请稍后重试';
      setState(() {
        _ocrStatusMessage = fallbackMessage;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(fallbackMessage),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isRunningCloudOcr = false;
        });
      }
    }
  }

  Future<void> _runAiSummary(TicketDetailRecord ticket) async {
    final authState =
        ref.read(authControllerProvider).valueOrNull ?? const AuthState.guest();

    setState(() {
      _isRunningAiSummary = true;
      _aiStatusMessage = null;
    });

    try {
      final result =
          await ref.read(cloudVisionServiceProvider).generateAiSummary(
                current: authState,
                ticket: ticket,
                draftOcrEditedText: _ocrEditedController.text,
              );
      final didSave = await ref.read(appDatabaseProvider).updateTicketAiSummary(
            ticketId: ticket.id,
            userId: authState.userId,
            aiSummary: result.summary,
          );
      if (!didSave) {
        throw const AuthException('票据不存在或已被移除，无法写入 AI 整理结果');
      }

      ref.invalidate(ticketDetailProvider(ticket.id));
      ref.invalidate(homePageDataProvider);
      if (!mounted) {
        return;
      }

      final message = '${result.message}，来源：${result.provider}';
      setState(() {
        _aiStatusMessage = message;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } on AuthException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _aiStatusMessage = error.message;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.message),
          backgroundColor: Colors.redAccent,
        ),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      const fallbackMessage = 'AI 整理执行失败，请稍后重试';
      setState(() {
        _aiStatusMessage = fallbackMessage;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(fallbackMessage),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isRunningAiSummary = false;
        });
      }
    }
  }

  Future<void> _runLocalOcr(TicketDetailRecord ticket) async {
    final authState =
        ref.read(authControllerProvider).valueOrNull ?? const AuthState.guest();
    final imagePath = ticket.imageOriginalPath;
    if (imagePath == null || imagePath.isEmpty) {
      _showFeatureMessage('当前票据还没有原图，无法执行本地 OCR');
      return;
    }

    setState(() {
      _isRunningOcr = true;
      _ocrStatusMessage = null;
    });

    try {
      final result = await ref
          .read(localOcrServiceProvider)
          .recognizeText(imagePath: imagePath);
      final didSave =
          await ref.read(appDatabaseProvider).updateTicketOcrRawText(
                ticketId: ticket.id,
                userId: authState.userId,
                ocrRawText: result.text,
              );
      if (!didSave) {
        throw const LocalOcrException('票据不存在或已被移除，无法写入 OCR 结果');
      }

      ref.invalidate(ticketDetailProvider(ticket.id));
      ref.invalidate(homePageDataProvider);
      if (!mounted) {
        return;
      }

      setState(() {
        _ocrStatusMessage = '已通过 ${result.engine} 更新 OCR 原始文本';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_ocrStatusMessage!)),
      );
    } on LocalOcrException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _ocrStatusMessage = error.message;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(error.message), backgroundColor: Colors.redAccent),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      const fallbackMessage = '本地 OCR 执行失败，请稍后重试';
      setState(() {
        _ocrStatusMessage = fallbackMessage;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(fallbackMessage),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isRunningOcr = false;
        });
      }
    }
  }

  Future<void> _moveToRecycleBin() async {
    final authState =
        ref.read(authControllerProvider).valueOrNull ?? const AuthState.guest();
    final didDelete = await ref.read(appDatabaseProvider).softDeleteTicket(
          ticketId: widget.ticketId,
          userId: authState.userId,
        );
    if (!mounted) {
      return;
    }
    if (!didDelete) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('删除失败，请稍后重试'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    ref.invalidate(ticketDetailProvider(widget.ticketId));
    ref.invalidate(homePageDataProvider);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('票据已移入回收站，可在 30 天内恢复')),
    );
    Navigator.of(context).pop();
  }

  void _handleMemberFeatureTap(MemberCapability capability) {
    final memberAccess = ref.read(memberAccessProvider);
    if (!memberAccess.canAccess(capability)) {
      _showFeatureMessage(memberAccess.lockMessage(capability));
      return;
    }
    _showFeatureMessage(memberAccess.unavailableMessage(capability));
  }

  @override
  Widget build(BuildContext context) {
    final ticketAsync = ref.watch(ticketDetailProvider(widget.ticketId));
    final memberAccess = ref.watch(memberAccessProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ticketAsync.when(
          data: (ticket) {
            if (ticket == null) {
              return _TicketMissingState(ticketId: widget.ticketId);
            }

            _syncControllers(ticket);
            final hasRecognizedOcr = _hasRecognizedOcr(ticket);

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 20, 12),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.arrow_back_ios_new_rounded),
                      ),
                      Expanded(
                        child: Text(
                          ticket.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: _moveToRecycleBin,
                        icon: const Icon(Icons.delete_outline),
                        tooltip: '移入回收站',
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    children: [
                      _TicketPreviewCard(ticket: ticket),
                      const SizedBox(height: 16),
                      _EditableSection(
                        title: 'OCR 识别',
                        description: '优先在图片预览下方执行识别，便于快速完成查看、识别与校对。',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FilledButton.icon(
                              onPressed: _isRunningOcr || _isRunningCloudOcr
                                  ? null
                                  : hasRecognizedOcr
                                      ? () => _showOcrRetryOptions(ticket)
                                      : () => _runLocalOcr(ticket),
                              icon: _isRunningOcr
                                  ? const SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                          Colors.white,
                                        ),
                                      ),
                                    )
                                  : _isRunningCloudOcr
                                      ? const SizedBox(
                                          width: 14,
                                          height: 14,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                              Colors.white,
                                            ),
                                          ),
                                        )
                                      : Icon(
                                          hasRecognizedOcr
                                              ? Icons.refresh_rounded
                                              : Icons.document_scanner_outlined,
                                        ),
                              label: Text(
                                _isRunningOcr
                                    ? '识别中'
                                    : _isRunningCloudOcr
                                        ? '云端识别中'
                                        : hasRecognizedOcr
                                            ? '重试'
                                            : '开始识别',
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              hasRecognizedOcr
                                  ? '如需重试，可在弹窗中选择继续本地 OCR 或切换到云端 OCR。'
                                  : '首次识别默认使用本地 PaddleOCR。完成后可通过“重试”切换到云端 OCR。',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w600,
                                height: 1.5,
                              ),
                            ),
                            if (hasRecognizedOcr &&
                                !memberAccess.canAccess(
                                  MemberCapability.cloudOcr,
                                )) ...[
                              const SizedBox(height: 8),
                              const Text(
                                '云端 OCR 为会员能力，可在“重试”弹窗中查看入口。',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      _EditableSection(
                        title: '图像预处理',
                        description:
                            '当前已预留边缘检测、透视校正、旋转、增强和重新导入入口。后续接入图像处理实现时，将复用这组操作位。',
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _PreprocessActionChip(
                              label: '边缘检测',
                              onTap: () => _showFeatureMessage(
                                '边缘检测适配层已预留，后续接入实际图像处理能力',
                              ),
                            ),
                            _PreprocessActionChip(
                              label: '透视校正',
                              onTap: () => _showFeatureMessage(
                                '透视校正适配层已预留，后续接入实际图像处理能力',
                              ),
                            ),
                            _PreprocessActionChip(
                              label: '旋转',
                              onTap: () => _showFeatureMessage(
                                '旋转适配层已预留，后续接入实际图像处理能力',
                              ),
                            ),
                            _PreprocessActionChip(
                              label: '增强',
                              onTap: () => _showFeatureMessage(
                                '增强适配层已预留，后续接入实际图像处理能力',
                              ),
                            ),
                            _PreprocessActionChip(
                              label: '重新导入',
                              onTap: () => _showFeatureMessage(
                                '如需取消当前结果，可返回首页重新拍照、相册导入或重新选择 PDF',
                              ),
                            ),
                          ],
                        ),
                      ),
                      _OverviewCard(ticket: ticket),
                      const SizedBox(height: 16),
                      _EditableSection(
                        title: '基础信息',
                        description: '这里先支持标题和备注编辑，后续补充标签、合集和日期选择。',
                        child: Column(
                          children: [
                            TextField(
                              controller: _titleController,
                              decoration: const InputDecoration(
                                labelText: '标题',
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _remarkController,
                              minLines: 3,
                              maxLines: 5,
                              decoration: const InputDecoration(
                                labelText: '备注',
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ],
                        ),
                      ),
                      _EditableSection(
                        title: 'OCR 原始文本',
                        description: '原始识别结果只读展示，用于后续人工校对。',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (_ocrStatusMessage != null) ...[
                              Text(
                                _ocrStatusMessage!,
                                style: TextStyle(
                                  color: _ocrStatusMessage!.contains('失败') ||
                                          _ocrStatusMessage!.contains('无法') ||
                                          _ocrStatusMessage!.contains('尚未')
                                      ? Colors.redAccent
                                      : AppColors.primary,
                                  height: 1.5,
                                ),
                              ),
                            ],
                            if (_ocrStatusMessage != null)
                              const SizedBox(height: 12),
                            SelectableText(
                              ticket.ocrRawText.isEmpty
                                  ? '暂无 OCR 原始文本'
                                  : ticket.ocrRawText,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                height: 1.6,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _EditableSection(
                        title: 'OCR 编辑文本',
                        description: '可先手动修正文本内容，后续接入本地 OCR 后复用此字段保存。',
                        child: TextField(
                          controller: _ocrEditedController,
                          minLines: 6,
                          maxLines: 10,
                          decoration: const InputDecoration(
                            hintText: '补充或修正 OCR 文本',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      _EditableSection(
                        title: 'AI 整理',
                        description:
                            memberAccess.canAccess(MemberCapability.aiSummary)
                                ? '当前账号已具备会员资格，可直接调用云端 AI 整理。'
                                : 'AI 整理为会员专属能力，当前阶段保留结果展示与升级提示。',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (_aiStatusMessage != null) ...[
                              Text(
                                _aiStatusMessage!,
                                style: TextStyle(
                                  color: _aiStatusMessage!.contains('失败') ||
                                          _aiStatusMessage!.contains('无法') ||
                                          _aiStatusMessage!.contains('请先')
                                      ? Colors.redAccent
                                      : AppColors.primary,
                                  height: 1.5,
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],
                            Text(
                              ticket.summary.isEmpty
                                  ? '暂无 AI 整理结果'
                                  : ticket.summary,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                height: 1.6,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: OutlinedButton.icon(
                                onPressed: _isRunningAiSummary
                                    ? null
                                    : memberAccess.canAccess(
                                        MemberCapability.aiSummary,
                                      )
                                        ? () => _runAiSummary(ticket)
                                        : () => _handleMemberFeatureTap(
                                              MemberCapability.aiSummary,
                                            ),
                                icon: Icon(
                                  _isRunningAiSummary
                                      ? Icons.hourglass_top_rounded
                                      : memberAccess.canAccess(
                                          MemberCapability.aiSummary,
                                        )
                                          ? Icons.auto_awesome_outlined
                                          : Icons.workspace_premium_outlined,
                                ),
                                label: Text(
                                  _isRunningAiSummary
                                      ? '整理中'
                                      : memberAccess.canAccess(
                                          MemberCapability.aiSummary,
                                        )
                                          ? (ticket.summary.isEmpty
                                              ? '开始 AI 整理'
                                              : '重新 AI 整理')
                                          : '会员专属能力',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (!memberAccess.canAccess(MemberCapability.cloudSync))
                        const _FeatureHintCard(
                          icon: Icons.cloud_off_outlined,
                          title: '云端保存待升级',
                          message: '当前账号仍可继续本地管理票据；升级会员后即可在后续阶段启用云端保存。',
                        ),
                      if (!memberAccess
                          .canAccess(MemberCapability.privacyVault))
                        const _FeatureHintCard(
                          icon: Icons.lock_outline,
                          title: '隐私箱为会员专属能力',
                          message: '当前阶段先保留入口，后续完成会员与隐私箱闭环后即可启用。',
                        ),
                    ],
                  ),
                ),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => _TicketErrorState(
            message: error.toString(),
            onRetry: () =>
                ref.invalidate(ticketDetailProvider(widget.ticketId)),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isSaving
                      ? null
                      : () => _handleMemberFeatureTap(
                            MemberCapability.privacyVault,
                          ),
                  icon: const Icon(Icons.lock_outline),
                  label: const Text('移入隐私箱'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _isSaving ? null : _saveDraft,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(_isSaving ? '保存中' : '保存草稿'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({required this.ticket});

  final TicketDetailRecord ticket;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 72,
                height: 92,
                decoration: BoxDecoration(
                  color: ticket.isPrivate
                      ? const Color(0xFFC7DBD8)
                      : const Color(0xFFDFF7F4),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(
                  ticket.isPrivate ? Icons.lock_outline : Icons.receipt_long,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ticket.type,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 8),
                    _MetaLine(label: '票据日期', value: ticket.ticketDate ?? '待补充'),
                    _MetaLine(label: '失效日期', value: ticket.expireDate ?? '待补充'),
                    _MetaLine(
                      label: '合集',
                      value: ticket.collectionName ?? '未加入合集',
                    ),
                    _MetaLine(
                        label: '更新时间',
                        value: ticket.updatedAt.replaceFirst('T', ' ')),
                  ],
                ),
              ),
            ],
          ),
          if (ticket.tagNames.isNotEmpty) ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ticket.tagNames
                  .map(
                    (tag) => Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.chipBackground,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        tag,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  )
                  .toList(growable: false),
            ),
          ],
        ],
      ),
    );
  }
}

class _TicketPreviewCard extends StatelessWidget {
  const _TicketPreviewCard({required this.ticket});

  final TicketDetailRecord ticket;

  @override
  Widget build(BuildContext context) {
    final hasImagePath = ticket.imageOriginalPath != null;
    final hasValidImage =
        hasImagePath && localImageExists(ticket.imageOriginalPath!);
    final remoteDownloadUrl =
        _resolveRemotePreviewUrl(ticket.imageOriginalRemoteDownloadUrl);
    final hasRemotePreview =
        remoteDownloadUrl != null && remoteDownloadUrl.isNotEmpty;
    final preview = hasValidImage
        ? Stack(
            fit: StackFit.expand,
            children: [
              buildLocalImage(
                ticket.imageOriginalPath!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return const Center(
                    child: Icon(
                      Icons.broken_image_outlined,
                      size: 48,
                      color: AppColors.primary,
                    ),
                  );
                },
              ),
              if (ticket.isPrivate)
                const ColoredBox(
                  color: Color(0x55FFFFFF),
                  child: Center(
                    child: Icon(
                      Icons.lock_outline,
                      size: 40,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
            ],
          )
        : hasRemotePreview
            ? Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    remoteDownloadUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const Center(
                        child: Icon(
                          Icons.cloud_off_outlined,
                          size: 48,
                          color: AppColors.primary,
                        ),
                      );
                    },
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) {
                        return child;
                      }
                      return const Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      );
                    },
                  ),
                  const Positioned(
                    top: 12,
                    right: 12,
                    child: _PreviewBadge(
                      icon: Icons.cloud_done_outlined,
                      label: '云端预览',
                    ),
                  ),
                  if (ticket.isPrivate)
                    const ColoredBox(
                      color: Color(0x55FFFFFF),
                      child: Center(
                        child: Icon(
                          Icons.lock_outline,
                          size: 40,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                ],
              )
            : null;

    return Container(
      height: 240,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: (!hasImagePath && !hasRemotePreview)
          ? const Center(
              child: Icon(
                Icons.receipt_long_outlined,
                size: 48,
                color: AppColors.primary,
              ),
            )
          : preview ??
              const Center(
                child: Icon(
                  Icons.broken_image_outlined,
                  size: 48,
                  color: AppColors.primary,
                ),
              ),
    );
  }
}

String? _resolveRemotePreviewUrl(String? rawUrl) {
  final text = rawUrl?.trim();
  if (text == null || text.isEmpty) {
    return null;
  }

  final uri = Uri.tryParse(text);
  if (uri == null) {
    return null;
  }
  if (uri.hasScheme) {
    return uri.toString();
  }
  if (!AppConfig.hasPocketBaseConfigured) {
    return null;
  }

  return Uri.parse(AppConfig.pocketBaseUrl).resolveUri(uri).toString();
}

class _PreviewBadge extends StatelessWidget {
  const _PreviewBadge({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xCC111827),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: Colors.white),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaLine extends StatelessWidget {
  const _MetaLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        '$label: $value',
        style: const TextStyle(color: AppColors.textSecondary, height: 1.4),
      ),
    );
  }
}

class _FeatureHintCard extends StatelessWidget {
  const _FeatureHintCard({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F7FB),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Text(
                  message,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EditableSection extends StatelessWidget {
  const _EditableSection({
    required this.title,
    required this.description,
    required this.child,
  });

  final String title;
  final String description;
  final Widget child;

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
          Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(
            description,
            style: const TextStyle(color: AppColors.textSecondary, height: 1.5),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _PreprocessActionChip extends StatelessWidget {
  const _PreprocessActionChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        side: const BorderSide(color: AppColors.border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
        ),
      ),
      child: Text(label),
    );
  }
}

class _TicketMissingState extends StatelessWidget {
  const _TicketMissingState({required this.ticketId});

  final String ticketId;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.find_in_page_outlined,
                size: 36, color: AppColors.primary),
            const SizedBox(height: 12),
            Text(
              '未找到票据',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              '票据 ID: $ticketId',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _TicketErrorState extends StatelessWidget {
  const _TicketErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 36, color: Colors.redAccent),
            const SizedBox(height: 12),
            Text(
              '票据详情加载失败',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            FilledButton.tonal(onPressed: onRetry, child: const Text('重试')),
          ],
        ),
      ),
    );
  }
}
