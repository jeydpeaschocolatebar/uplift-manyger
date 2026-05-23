import 'package:web/web.dart' as web;

class AuthStorage {
  static const _key = 'uplift_token';

  static void saveToken(String token) =>
      web.window.localStorage.setItem(_key, token);

  static String? getToken() => web.window.localStorage.getItem(_key);

  static void clearToken() => web.window.localStorage.removeItem(_key);
}
