import 'package:shared_preferences/shared_preferences.dart';

import '../models/school.dart';

/// The resolved school isn't sensitive — it's the same data the public,
/// rate-limited MCP lookup endpoint returns for any slug — so plain prefs
/// storage is fine. Persisting it means re-login doesn't re-ask for the
/// school code.
class SchoolStorage {
  static const _slugKey = 'school_slug';
  static const _nameKey = 'school_name';
  static const _domainKey = 'school_domain';
  static const _apiBaseKey = 'school_api_base';

  Future<void> write(School school) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_slugKey, school.slug);
    await prefs.setString(_nameKey, school.name);
    await prefs.setString(_domainKey, school.domain);
    await prefs.setString(_apiBaseKey, school.apiBase);
  }

  Future<School?> read() async {
    final prefs = await SharedPreferences.getInstance();
    final slug = prefs.getString(_slugKey);
    final name = prefs.getString(_nameKey);
    final domain = prefs.getString(_domainKey);
    final apiBase = prefs.getString(_apiBaseKey);
    if (slug == null || name == null || domain == null || apiBase == null) {
      return null;
    }
    return School(slug: slug, name: name, domain: domain, apiBase: apiBase);
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_slugKey);
    await prefs.remove(_nameKey);
    await prefs.remove(_domainKey);
    await prefs.remove(_apiBaseKey);
  }
}
