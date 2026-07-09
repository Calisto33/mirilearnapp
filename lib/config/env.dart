/// The MCP doesn't have a real public domain yet (dev-only at
/// 127.0.0.1:8898) — build with
/// `flutter run --dart-define=MCP_BASE_URL=https://mcp.mirilax.org`
/// once it does, so swapping the real domain in never needs a code change.
class Env {
  static const mcpBaseUrl = String.fromEnvironment(
    'MCP_BASE_URL',
    defaultValue: 'http://10.0.2.2:8898',
  );
}
