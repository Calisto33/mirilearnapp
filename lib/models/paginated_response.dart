import 'page_meta.dart';

/// Generic wrapper for the app's two paginated list endpoints (attendance
/// records, notices). The API nests the list under a different key per
/// endpoint ("records" vs "notices"), so callers extract that list
/// themselves and pass it in here rather than this class knowing the key.
class PaginatedResponse<T> {
  final List<T> items;
  final PageMeta meta;

  const PaginatedResponse({required this.items, required this.meta});
}
