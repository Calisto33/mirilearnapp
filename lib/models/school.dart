/// A resolved school, as returned by the MCP's public lookup endpoint
/// (`GET /api/schools/{slug}`). `apiBase` is the school's own live API
/// origin (e.g. `https://greengables.mirilax.org`) — every subsequent
/// API call in the app targets this, not the MCP.
class School {
  final String slug;
  final String name;
  final String domain;
  final String apiBase;

  const School({
    required this.slug,
    required this.name,
    required this.domain,
    required this.apiBase,
  });

  factory School.fromJson(Map<String, dynamic> json) {
    return School(
      slug: json['slug'] as String,
      name: json['name'] as String,
      domain: json['domain'] as String,
      apiBase: json['url'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'slug': slug,
        'name': name,
        'domain': domain,
        'url': apiBase,
      };
}
