import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/children_provider.dart';
import '../../widgets/async_value_view.dart';
import '../../widgets/child_card.dart';
import '../../widgets/empty_state.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final childrenAsync = ref.watch(childrenProvider);

    return RefreshIndicator(
      onRefresh: () => ref.refresh(childrenProvider.future),
      child: AsyncValueView(
        value: childrenAsync,
        onRetry: () => ref.invalidate(childrenProvider),
        data: (context, children) {
          if (children.isEmpty) {
            return const EmptyState(
              message: 'No children are linked to your account yet.',
              icon: Icons.family_restroom_outlined,
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 12),
            itemCount: children.length,
            itemBuilder: (context, i) => ChildCard(student: children[i]),
          );
        },
      ),
    );
  }
}
