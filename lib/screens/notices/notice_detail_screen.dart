import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/notice.dart';
import '../../providers/notices_provider.dart';
import '../../widgets/empty_state.dart';

class NoticeDetailScreen extends ConsumerWidget {
  const NoticeDetailScreen({super.key, required this.noticeId, this.notice});

  final int noticeId;
  final Notice? notice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Passed directly from the list (the common path) — no dedicated
    // single-notice endpoint exists, so a cold deep-link falls back to
    // whatever's already loaded in the notices list provider.
    final cachedList = ref.watch(noticesControllerProvider).value?.notices;
    Notice? cached;
    if (cachedList != null) {
      for (final n in cachedList) {
        if (n.id == noticeId) {
          cached = n;
          break;
        }
      }
    }
    final resolved = notice ?? cached;

    if (resolved == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(message: 'This notice is no longer available.'),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(resolved.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 8,
            children: [
              if (resolved.isUrgent)
                Chip(
                  label: const Text('Urgent'),
                  backgroundColor: Theme.of(context).colorScheme.errorContainer,
                ),
              if (resolved.isPinned) const Chip(label: Text('Pinned')),
              if (resolved.audienceLabel != null) Chip(label: Text(resolved.audienceLabel!)),
            ],
          ),
          const SizedBox(height: 8),
          if (resolved.publishedAt != null)
            Text(
              DateFormat.yMMMd().add_jm().format(resolved.publishedAt!),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          const SizedBox(height: 16),
          Html(
            data: resolved.body,
            onLinkTap: (url, attributes, element) {
              if (url != null) launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
            },
          ),
        ],
      ),
    );
  }
}
