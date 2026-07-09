import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../providers/attendance_provider.dart';
import '../../widgets/async_value_view.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/status_chip.dart';

class AttendanceScreen extends ConsumerStatefulWidget {
  const AttendanceScreen({super.key, required this.studentId, required this.studentName});

  final int studentId;
  final String studentName;

  @override
  ConsumerState<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends ConsumerState<AttendanceScreen> {
  final _scrollController = ScrollController();
  static final _date = DateFormat.yMMMd();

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
      ref.read(attendanceControllerProvider(widget.studentId).notifier).loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final attendanceAsync = ref.watch(attendanceControllerProvider(widget.studentId));

    return Scaffold(
      appBar: AppBar(title: Text('Attendance · ${widget.studentName}')),
      body: AsyncValueView(
        value: attendanceAsync,
        onRetry: () => ref.invalidate(attendanceControllerProvider(widget.studentId)),
        data: (context, state) {
          if (state.records.isEmpty) {
            return const EmptyState(
              message: 'No attendance records yet.',
              icon: Icons.event_available_outlined,
            );
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(attendanceControllerProvider(widget.studentId)),
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: state.records.length + (state.hasMore ? 1 : 0) + 1,
              itemBuilder: (context, i) {
                if (i == 0) {
                  return Card(
                    child: ListTile(
                      title: const Text('This term'),
                      trailing: Text(
                        state.percent != null ? '${state.percent!.toStringAsFixed(0)}%' : '—',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                  );
                }
                final recordIndex = i - 1;
                if (recordIndex >= state.records.length) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                final record = state.records[recordIndex];
                return ListTile(
                  title: Text(record.date != null ? _date.format(record.date!) : '—'),
                  subtitle: record.remarks != null ? Text(record.remarks!) : null,
                  trailing: StatusChip.attendance(record.status),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
