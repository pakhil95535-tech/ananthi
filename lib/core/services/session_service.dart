import 'package:shared_preferences/shared_preferences.dart';

class SessionService {
  static const _key = 'auth_token';
  static final SessionService instance = SessionService._();
  SessionService._();

  String? _memoryToken;

  Future<void> saveToken(String token) async {
    _memoryToken = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, token);
  }

  Future<String?> getToken() async {
    if (_memoryToken != null && _memoryToken!.isNotEmpty) return _memoryToken;
    final prefs = await SharedPreferences.getInstance();
    _memoryToken = prefs.getString(_key);
    return _memoryToken;
  }

  Future<void> clear() async {
    _memoryToken = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
