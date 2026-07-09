class Notice {
  final int id;
  final String title;
  final String body;
  final String? audience;
  final String? audienceLabel;
  final bool isUrgent;
  final bool isPinned;
  final DateTime? publishedAt;

  const Notice({
    required this.id,
    required this.title,
    required this.body,
    this.audience,
    this.audienceLabel,
    required this.isUrgent,
    required this.isPinned,
    this.publishedAt,
  });

  factory Notice.fromJson(Map<String, dynamic> json) {
    final publishedRaw = json['published_at'] as String?;
    return Notice(
      id: json['id'] as int,
      title: json['title'] as String,
      body: json['body'] as String? ?? '',
      audience: json['audience'] as String?,
      audienceLabel: json['audience_label'] as String?,
      isUrgent: json['is_urgent'] as bool? ?? false,
      isPinned: json['is_pinned'] as bool? ?? false,
      publishedAt: publishedRaw != null ? DateTime.tryParse(publishedRaw) : null,
    );
  }

  /// Plain-text preview for list tiles — strip tags rather than rendering
  /// HTML inline; full rendering only happens on the detail screen.
  String get plainTextPreview {
    return body.replaceAll(RegExp(r'<[^>]*>'), ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
  }
}
