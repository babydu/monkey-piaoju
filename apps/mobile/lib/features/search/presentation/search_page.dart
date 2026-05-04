import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/database/database_models.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/widgets/app_shell_page.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/application/auth_state.dart';
import '../../tickets/presentation/ticket_detail_page.dart';

final ticketSearchProvider =
    FutureProvider.family<List<TicketCardRecord>, String>((ref, query) async {
  final database = ref.watch(appDatabaseProvider);
  final authState =
      ref.watch(authControllerProvider).valueOrNull ?? const AuthState.guest();
  return database.searchTickets(query: query, userId: authState.userId);
});

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  static const routePath = '/search';

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final _controller = TextEditingController();
  String _query = '';

  Future<void> _openTicketDetail(String ticketId) async {
    await context.push(TicketDetailPage.buildPath(ticketId));
    ref.invalidate(ticketSearchProvider(_query));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final resultsAsync = ref.watch(ticketSearchProvider(_query));

    return AppShellPage(
      title: '搜索与筛选',
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: _controller,
            onChanged: (value) {
              setState(() {
                _query = value;
              });
            },
            decoration: InputDecoration(
              hintText: '搜索票据标题、OCR、摘要和备注',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: const BorderSide(color: AppColors.border),
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text('搜索结果', style: TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          resultsAsync.when(
            data: (tickets) {
              if (tickets.isEmpty) {
                return const _SearchHintCard(
                  message: '当前没有匹配票据，请尝试搜索标题、OCR 文本、备注或标签名。',
                );
              }

              return Column(
                children: tickets
                    .map(
                      (ticket) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _SearchResultCard(
                          ticket: ticket,
                          onTap: () => _openTicketDetail(ticket.id),
                        ),
                      ),
                    )
                    .toList(growable: false),
              );
            },
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (error, stackTrace) => _SearchHintCard(
              message: error.toString(),
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchHintCard extends StatelessWidget {
  const _SearchHintCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        message,
        style: const TextStyle(color: AppColors.textSecondary, height: 1.5),
      ),
    );
  }
}

class _SearchResultCard extends StatelessWidget {
  const _SearchResultCard({required this.ticket, required this.onTap});

  final TicketCardRecord ticket;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Ink(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              ticket.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              '${ticket.type} · ${ticket.date}',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              ticket.summary,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
