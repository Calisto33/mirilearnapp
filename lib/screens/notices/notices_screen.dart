import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../models/notice.dart';
import '../../providers/notices_provider.dart';
import '../../widgets/async_value_view.dart';
import '../../widgets/empty_state.dart';

class NoticesScreen extends ConsumerStatefulWidget {
  const NoticesScreen({super.key});

  @override
  ConsumerState<NoticesScreen> createState() => _NoticesScreenState();
}

class _NoticesScreenState extends ConsumerState<NoticesScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      ref.read(noticesControllerProvider.notifier).loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final noticesAsync = ref.watch(noticesControllerProvider);

    return AsyncValueView(
      value: noticesAsync,
      onRetry: () => ref.invalidate(noticesControllerProvider),
      data: (context, state) {
        if (state.notices.isEmpty) {
          return const EmptyState(message: 'No notices yet.', icon: Icons.campaign_outlined);
        }
        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(noticesControllerProvider),
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.all(16),
            itemCount: state.notices.length + (state.hasMore ? 1 : 0),
            itemBuilder: (context, i) {
              if (i >= state.notices.length) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              return _NoticeTile(notice: state.notices[i]);
            },
          ),
        );
      },
    );
  }
}

class _NoticeTile extends StatelessWidget {
  const _NoticeTile({required this.notice});

  final Notice notice;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: notice.isUrgent
            ? Icon(Icons.priority_high, color: Theme.of(context).colorScheme.error)
            : (notice.isPinned ? const Icon(Icons.push_pin_outlined) : null),
        title: Text(notice.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          notice.plainTextPreview,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Text(
          notice.publishedAt != null ? DateFormat.MMMd().format(notice.publishedAt!) : '',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        onTap: () => context.push('/notices/${notice.id}', extra: notice),
      ),
    );
  }
}
