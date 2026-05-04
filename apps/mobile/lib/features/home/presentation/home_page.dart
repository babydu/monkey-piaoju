import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/database/database_provider.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/application/auth_state.dart';
import '../../imports/application/import_providers.dart';
import '../../imports/application/import_flow_state.dart';
import '../../../features/profile/presentation/profile_page.dart';
import '../../../features/search/presentation/recycle_bin_page.dart';
import '../../../features/search/presentation/search_page.dart';
import '../../../features/settings/presentation/settings_page.dart';
import '../../../features/tickets/presentation/ticket_detail_page.dart';
import 'home_providers.dart';
import 'widgets/home_filter_section.dart';
import 'widgets/home_search_bar.dart';
import 'widgets/home_ticket_card.dart';
import 'widgets/home_top_bar.dart';
import 'widgets/quick_menu_sheet.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  static const routePath = '/';

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final _scrollController = ScrollController();

  String _selectedTagId = 'all';
  String _selectedCollectionId = 'all';
  ImportFlowMachine _importFlow = const ImportFlowMachine.idle();

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.redAccent : null,
      ),
    );
  }

  String _selectedName({
    required String selectedId,
    required String fallback,
    required Iterable<(String, String)> items,
  }) {
    if (selectedId == 'all') {
      return fallback;
    }

    for (final item in items) {
      if (item.$1 == selectedId) {
        return item.$2;
      }
    }

    return fallback;
  }

  Future<void> _importFromGallery() async {
    Navigator.of(context).pop();
    if (kIsWeb) {
      _showMessage('Web 预览暂不支持相册导入，请在 Android 端体验真实导入');
      return;
    }

    await _importSingleImage(
      sourceType: ImportSourceType.gallery,
      sourceLabel: '相册',
      failureMessage: '相册导入失败，请检查权限或稍后重试',
      importAction: (ticketId) => ref
          .read(imageImportServiceProvider)
          .importFromGallery(ticketId: ticketId),
    );
  }

  Future<void> _importFromCamera() async {
    Navigator.of(context).pop();
    if (kIsWeb) {
      _showMessage('Web 预览暂不支持拍照导入，请在 Android 端体验真实导入');
      return;
    }

    await _importSingleImage(
      sourceType: ImportSourceType.camera,
      sourceLabel: '拍照',
      failureMessage: '拍照导入失败，请检查相机权限或稍后重试',
      importAction: (ticketId) => ref
          .read(imageImportServiceProvider)
          .importFromCamera(ticketId: ticketId),
    );
  }

  Future<void> _importSingleImage({
    required ImportSourceType sourceType,
    required String sourceLabel,
    required String failureMessage,
    required Future<String?> Function(String ticketId) importAction,
  }) async {
    setState(() {
      _importFlow = _importFlow.begin(sourceType);
    });

    final database = ref.read(appDatabaseProvider);
    final authState =
        ref.read(authControllerProvider).valueOrNull ?? const AuthState.guest();

    try {
      final draftTicketId = database.newTicketId();
      final savedPath = await importAction(draftTicketId);
      if (savedPath == null) {
        return;
      }

      setState(() {
        _importFlow = _importFlow.filesPersisted(itemCount: 1);
        _importFlow = _importFlow.creatingDrafts(fileCount: 1);
      });

      final ticketId = await database.createDraftTicketWithImage(
        ticketId: draftTicketId,
        sourceLabel: sourceLabel,
        imageOriginalPath: savedPath,
        userId: authState.userId,
      );
      setState(() {
        _importFlow = _importFlow.draftsCreated(draftCount: 1);
      });
      ref.invalidate(homePageDataProvider);

      if (!mounted) {
        return;
      }

      await context.push(TicketDetailPage.buildPath(ticketId));
    } catch (_) {
      setState(() {
        _importFlow = _importFlow.fail(failureMessage);
      });
      _showMessage(failureMessage, isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _importFlow = _importFlow.reset();
        });
      }
    }
  }

  Future<void> _importFromPdf() async {
    Navigator.of(context).pop();
    if (kIsWeb) {
      _showMessage('Web 预览暂不支持 PDF 导入，请在 Android 端体验真实导入');
      return;
    }

    setState(() {
      _importFlow = _importFlow.begin(ImportSourceType.pdf);
    });

    final database = ref.read(appDatabaseProvider);
    final authState =
        ref.read(authControllerProvider).valueOrNull ?? const AuthState.guest();

    try {
      final importedPages = await ref.read(pdfImportServiceProvider).importPdf(
            batchId: database.newTicketId(),
            nextTicketId: database.newTicketId,
          );
      if (importedPages.isEmpty) {
        return;
      }

      setState(() {
        _importFlow =
            _importFlow.filesPersisted(itemCount: importedPages.length);
        _importFlow = _importFlow.creatingDrafts(
          fileCount: importedPages.length,
        );
      });

      final createdTicketIds = <String>[];
      for (final page in importedPages) {
        final createdTicketId = await database.createDraftTicketWithImage(
          ticketId: page.ticketId,
          sourceLabel: 'PDF 第${page.pageNumber}页',
          imageOriginalPath: page.imagePath,
          userId: authState.userId,
        );
        createdTicketIds.add(createdTicketId);
      }

      setState(() {
        _importFlow = _importFlow.draftsCreated(
          draftCount: createdTicketIds.length,
        );
      });
      ref.invalidate(homePageDataProvider);

      if (!mounted || createdTicketIds.isEmpty) {
        return;
      }

      if (createdTicketIds.length > 1) {
        _showMessage('已从 PDF 导入 ${createdTicketIds.length} 页，并打开第一页草稿');
      }

      await context.push(TicketDetailPage.buildPath(createdTicketIds.first));
    } catch (_) {
      const failureMessage = 'PDF 导入失败，请检查文件内容或稍后重试';
      setState(() {
        _importFlow = _importFlow.fail(failureMessage);
      });
      _showMessage(failureMessage, isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _importFlow = _importFlow.reset();
        });
      }
    }
  }

  void _openImportSheet() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '导入票据',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 8),
              const Text(
                '当前已接入拍照、相册和 PDF 导入。图片会保存到本地沙箱，PDF 会按页拆分成独立草稿票据。',
                style: TextStyle(color: AppColors.textSecondary, height: 1.5),
              ),
              const SizedBox(height: 16),
              _ImportActionTile(
                icon: Icons.camera_alt_outlined,
                title: '拍照导入',
                subtitle: '调用相机拍摄并保存原图到本地沙箱',
                onTap: _importFromCamera,
              ),
              _ImportActionTile(
                icon: Icons.photo_library_outlined,
                title: '相册导入',
                subtitle: '选择图片并保存到本地沙箱',
                onTap: _importFromGallery,
              ),
              _ImportActionTile(
                icon: Icons.picture_as_pdf_outlined,
                title: 'PDF 导入',
                subtitle: '选择 PDF 后按页拆分并生成草稿票据',
                onTap: _importFromPdf,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final homeData = ref.watch(homePageDataProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          controller: _scrollController,
          slivers: [
            SliverPersistentHeader(
              pinned: true,
              delegate: _PinnedHeaderDelegate(
                minExtentValue: 70,
                maxExtentValue: 70,
                child: HomeTopBar(
                  onProfileTap: () => context.push(ProfilePage.routePath),
                  onLogoTap: () {
                    _scrollController.animateTo(
                      0,
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOut,
                    );
                    setState(() {
                      _selectedTagId = 'all';
                      _selectedCollectionId = 'all';
                    });
                  },
                  onMenuTap: () {
                    showModalBottomSheet<void>(
                      context: context,
                      showDragHandle: true,
                      backgroundColor: Colors.white,
                      builder: (context) => QuickMenuSheet(
                        onOpenRecycleBin: () {
                          Navigator.of(context).pop();
                          context.push(RecycleBinPage.routePath);
                        },
                        onOpenSettings: () {
                          Navigator.of(context).pop();
                          context.push(SettingsPage.routePath);
                        },
                      ),
                    );
                  },
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: homeData.when(
                data: (data) {
                  final tagItems = [
                    '全部',
                    ...data.tags.map((item) => item.name)
                  ];
                  final collectionItems = [
                    '全部合集',
                    ...data.collections.map((item) => item.name)
                  ];
                  final tagIdByName = {
                    for (final item in data.tags) item.name: item.id,
                  };
                  final collectionIdByName = {
                    for (final item in data.collections) item.name: item.id,
                  };

                  return Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        HomeSearchBar(
                          onTap: () => context.push(SearchPage.routePath),
                        ),
                        const SizedBox(height: 16),
                        HomeFilterSection(
                          title: '标签',
                          items: tagItems,
                          selectedItem: _selectedName(
                            selectedId: _selectedTagId,
                            fallback: '全部',
                            items:
                                data.tags.map((item) => (item.id, item.name)),
                          ),
                          onSelected: (value) => setState(
                            () => _selectedTagId = value == '全部'
                                ? 'all'
                                : (tagIdByName[value] ?? 'all'),
                          ),
                        ),
                        const SizedBox(height: 14),
                        HomeFilterSection(
                          title: '合集',
                          items: collectionItems,
                          selectedItem: _selectedName(
                            selectedId: _selectedCollectionId,
                            fallback: '全部合集',
                            items: data.collections
                                .map((item) => (item.id, item.name)),
                          ),
                          onSelected: (value) => setState(
                            () => _selectedCollectionId = value == '全部合集'
                                ? 'all'
                                : (collectionIdByName[value] ?? 'all'),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            Text(
                              '最近票据',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                            const Spacer(),
                            const _ListToolChip(label: '按更新时间'),
                            const SizedBox(width: 8),
                            const _ListToolChip(label: '列表视图'),
                          ],
                        ),
                      ],
                    ),
                  );
                },
                loading: () => const Padding(
                  padding: EdgeInsets.fromLTRB(20, 12, 20, 16),
                  child: _HomeSkeleton(),
                ),
                error: (error, stackTrace) => Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                  child: _HomeErrorState(
                    message: error.toString(),
                    onRetry: () => ref.invalidate(homePageDataProvider),
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              sliver: homeData.when(
                data: (data) {
                  final filtered = data.tickets.where((ticket) {
                    final matchesTag = _selectedTagId == 'all' ||
                        ticket.tagIds.contains(_selectedTagId);
                    final matchesCollection = _selectedCollectionId == 'all' ||
                        ticket.collectionId == _selectedCollectionId;
                    return matchesTag && matchesCollection;
                  }).toList(growable: false);

                  if (filtered.isEmpty) {
                    return SliverToBoxAdapter(
                      child: _EmptyState(
                        onReset: () {
                          setState(() {
                            _selectedTagId = 'all';
                            _selectedCollectionId = 'all';
                          });
                        },
                      ),
                    );
                  }

                  return SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final ticket = filtered[index];
                        return Padding(
                          padding: EdgeInsets.only(
                              bottom: index == filtered.length - 1 ? 0 : 12),
                          child: HomeTicketCard(
                            title: ticket.title,
                            type: ticket.type,
                            date: ticket.date,
                            tags: ticket.tagNames,
                            summary: ticket.summary,
                            isPrivate: ticket.isPrivate,
                            imagePath: ticket.imageOriginalPath,
                            onTap: () => context
                                .push(TicketDetailPage.buildPath(ticket.id)),
                          ),
                        );
                      },
                      childCount: filtered.length,
                    ),
                  );
                },
                loading: () => SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: _CardSkeleton(),
                    ),
                    childCount: 3,
                  ),
                ),
                error: (error, stackTrace) => SliverToBoxAdapter(
                  child: _HomeErrorState(
                    message: error.toString(),
                    onRetry: () => ref.invalidate(homePageDataProvider),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _importFlow.state.isBusy ? null : _openImportSheet,
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
        label: Text(_importFlow.state.isBusy ? '导入中' : '导入票据'),
        icon: _importFlow.state.isBusy
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Icon(Icons.add_a_photo_outlined),
      ),
    );
  }
}

class _ImportActionTile extends StatelessWidget {
  const _ImportActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: AppColors.chipBackground,
        foregroundColor: AppColors.primary,
        child: Icon(icon),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(
        subtitle,
        style: const TextStyle(color: AppColors.textSecondary),
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}

class _PinnedHeaderDelegate extends SliverPersistentHeaderDelegate {
  _PinnedHeaderDelegate({
    required this.minExtentValue,
    required this.maxExtentValue,
    required this.child,
  });

  final double minExtentValue;
  final double maxExtentValue;
  final Widget child;

  @override
  double get minExtent => minExtentValue;

  @override
  double get maxExtent => maxExtentValue;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return ColoredBox(color: AppColors.background, child: child);
  }

  @override
  bool shouldRebuild(covariant _PinnedHeaderDelegate oldDelegate) {
    return minExtentValue != oldDelegate.minExtentValue ||
        maxExtentValue != oldDelegate.maxExtentValue ||
        child != oldDelegate.child;
  }
}

class _ListToolChip extends StatelessWidget {
  const _ListToolChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          color: AppColors.textSecondary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onReset});

  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          const Icon(Icons.filter_alt_off_outlined,
              size: 32, color: AppColors.primary),
          const SizedBox(height: 12),
          Text(
            '当前筛选条件下没有票据',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          const Text(
            '您可以重置标签与合集筛选，或从右下角继续导入新票据。',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary, height: 1.5),
          ),
          const SizedBox(height: 16),
          FilledButton.tonal(
            onPressed: onReset,
            child: const Text('重置筛选'),
          ),
        ],
      ),
    );
  }
}

class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        _SkeletonBox(height: 56),
        SizedBox(height: 16),
        _SkeletonBox(height: 22, widthFactor: 0.2),
        SizedBox(height: 10),
        _SkeletonBox(height: 40),
        SizedBox(height: 14),
        _SkeletonBox(height: 22, widthFactor: 0.2),
        SizedBox(height: 10),
        _SkeletonBox(height: 40),
      ],
    );
  }
}

class _CardSkeleton extends StatelessWidget {
  const _CardSkeleton();

  @override
  Widget build(BuildContext context) {
    return const _SkeletonBox(height: 136);
  }
}

class _SkeletonBox extends StatelessWidget {
  const _SkeletonBox({required this.height, this.widthFactor});

  final double height;
  final double? widthFactor;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      widthFactor: widthFactor,
      alignment: Alignment.centerLeft,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
      ),
    );
  }
}

class _HomeErrorState extends StatelessWidget {
  const _HomeErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('首页数据加载失败', style: TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(message, style: const TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 16),
          FilledButton.tonal(onPressed: onRetry, child: const Text('重试')),
        ],
      ),
    );
  }
}
