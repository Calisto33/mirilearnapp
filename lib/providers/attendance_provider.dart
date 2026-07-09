import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/attendance_record.dart';
import 'api_providers.dart';

class AttendanceListState {
  final List<AttendanceRecord> records;
  final double? percent;
  final int currentPage;
  final int lastPage;
  final bool isLoadingMore;

  const AttendanceListState({
    required this.records,
    required this.percent,
    required this.currentPage,
    required this.lastPage,
    required this.isLoadingMore,
  });

  bool get hasMore => currentPage < lastPage;

  AttendanceListState copyWith({
    List<AttendanceRecord>? records,
    double? percent,
    int? currentPage,
    int? lastPage,
    bool? isLoadingMore,
  }) {
    return AttendanceListState(
      records: records ?? this.records,
      percent: percent ?? this.percent,
      currentPage: currentPage ?? this.currentPage,
      lastPage: lastPage ?? this.lastPage,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

/// One notifier instance per student (the family arg is passed to the
/// constructor in Riverpod 3.x, not to `build()`). Handles the first page
/// load plus infinite-scroll `loadMore()` — scrolling a term's attendance
/// is a much better mobile fit than page-number buttons.
class AttendanceController extends AsyncNotifier<AttendanceListState> {
  AttendanceController(this.studentId);

  final int studentId;

  @override
  FutureOr<AttendanceListState> build() async {
    final api = ref.watch(parentApiProvider);
    final page = await api.attendance(studentId, page: 1);
    return AttendanceListState(
      records: page.page.items,
      percent: page.percent,
      currentPage: page.page.meta.currentPage,
      lastPage: page.page.meta.lastPage,
      isLoadingMore: false,
    );
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || current.isLoadingMore || !current.hasMore) return;

    state = AsyncData(current.copyWith(isLoadingMore: true));

    final api = ref.read(parentApiProvider);
    final result = await api.attendance(studentId, page: current.currentPage + 1);

    state = AsyncData(current.copyWith(
      records: [...current.records, ...result.page.items],
      currentPage: result.page.meta.currentPage,
      lastPage: result.page.meta.lastPage,
      isLoadingMore: false,
    ));
  }
}

final attendanceControllerProvider =
    AsyncNotifierProvider.family<AttendanceController, AttendanceListState, int>(
  (studentId) => AttendanceController(studentId),
);
