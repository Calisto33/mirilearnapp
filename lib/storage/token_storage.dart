import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Sanctum bearer token — full account access, so this never touches plain
/// SharedPreferences (Keystore on Android, Keychain on iOS instead).
class TokenStorage {
  TokenStorage({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const _key = 'auth_token';

  final FlutterSecureStorage _storage;

  Future<void> write(String token) => _storage.write(key: _key, value: token);

  Future<String?> read() => _storage.read(key: _key);

  Future<void> clear() => _storage.delete(key: _key);
}
