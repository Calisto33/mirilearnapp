import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/student.dart';

class ChildCard extends StatelessWidget {
  const ChildCard({super.key, required this.student});

  final Student student;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(student.fullName, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 2),
            Text(
              [student.schoolClass?.name, student.studentId]
                  .where((e) => e != null && e.isNotEmpty)
                  .join(' · '),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                  ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.payments_outlined, size: 18),
                    label: const Text('Fees'),
                    onPressed: () => context.push(
                      '/children/${student.id}/fees',
                      extra: student.fullName,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.event_available_outlined, size: 18),
                    label: const Text('Attendance'),
                    onPressed: () => context.push(
                      '/children/${student.id}/attendance',
                      extra: student.fullName,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
