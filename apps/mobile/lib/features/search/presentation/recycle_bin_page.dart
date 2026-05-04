import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/database/database_models.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/widgets/app_shell_page.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/application/auth_state.dart';
import '../../home/presentation/home_providers.dart';

final recycleBinProvider = FutureProvider<List<TrashTicketRecord>>((ref) async {
  final database = ref.watch(appDatabaseProvider);
  final authState =
      ref.watch(authControllerProvider).valueOrNull ?? const AuthState.guest();
  return database.getDeletedTickets(userId: authState.userId);
});

class RecycleBinPage extends ConsumerWidget {
  const RecycleBinPage({super.key});

  static const routePath = '/recycle-bin';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recycleBinAsync = ref.watch(recycleBinProvider);

    return AppShellPage(
      title: '回收站',
      child: recycleBinAsync.when(
        data: (tickets) {
          if (tickets.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  '当前没有已删除票据',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: tickets.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final ticket = tickets[index];
              return _RecycleTicketCard(ticket: ticket);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(error.toString()),
          ),
        ),
      ),
    );
  }
}

class _RecycleTicketCard extends ConsumerWidget {
  const _RecycleTicketCard({required this.ticket});

  final TrashTicketRecord ticket;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider).valueOrNull ??
        const AuthState.guest();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  ticket.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
              ),
              if (ticket.isPrivate)
                const Padding(
                  padding: EdgeInsets.only(left: 8),
                  child: Icon(
                    Icons.lock_outline,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${ticket.type} · 删除于 ${ticket.deletedAt.substring(0, 10)}',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            ticket.summary,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              onPressed: () async {
                final didRestore =
                    await ref.read(appDatabaseProvider).restoreTicket(
                          ticketId: ticket.id,
                          userId: authState.userId,
                        );
                if (!context.mounted) {
                  return;
                }
                if (!didRestore) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('恢复失败，请稍后重试'),
                      backgroundColor: Colors.redAccent,
                    ),
                  );
                  return;
                }
                ref.invalidate(recycleBinProvider);
                ref.invalidate(homePageDataProvider);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('票据已恢复到首页列表')),
                );
              },
              icon: const Icon(Icons.restore_outlined),
              label: const Text('恢复'),
            ),
          ),
        ],
      ),
    );
  }
}
