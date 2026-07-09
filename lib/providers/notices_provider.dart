import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/notice.dart';
import 'api_providers.dart';

class NoticeListState {
  final List<Notice> notices;
  final int currentPage;
  final int lastPage;
  final bool isLoadingMore;

  const NoticeListState({
    required this.notices,
    required this.currentPage,
    required this.lastPage,
    required this.isLoadingMore,
  });

  bool get hasMore => currentPage < lastPage;

  NoticeListState copyWith({
    List<Notice>? notices,
    int? currentPage,
    int? lastPage,
    bool? isLoadingMore,
  }) {
    return NoticeListState(
      notices: notices ?? this.notices,
      currentPage: currentPage ?? this.currentPage,
      lastPage: lastPage ?? this.lastPage,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

class NoticesController extends AsyncNotifier<NoticeListState> {
  @override
  FutureOr<NoticeListState> build() async {
    final api = ref.watch(parentApiProvider);
    final page = await api.notices(page: 1);
    return NoticeListState(
      notices: page.items,
      currentPage: page.meta.currentPage,
      lastPage: page.meta.lastPage,
      isLoadingMore: false,
    );
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || current.isLoadingMore || !current.hasMore) return;

    state = AsyncData(current.copyWith(isLoadingMore: true));

    final api = ref.read(parentApiProvider);
    final page = await api.notices(page: current.currentPage + 1);

    state = AsyncData(current.copyWith(
      notices: [...current.notices, ...page.items],
      currentPage: page.meta.currentPage,
      lastPage: page.meta.lastPage,
      isLoadingMore: false,
    ));
  }
}

final noticesControllerProvider = AsyncNotifierProvider<NoticesController, NoticeListState>(
  NoticesController.new,
);
