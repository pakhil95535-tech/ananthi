import 'package:shared_preferences/shared_preferences.dart';

class SessionService {
  static const _keyToken = 'auth_token';
  static const _keyUser = 'auth_user';
  static const _keyEmail = 'auth_email';

  static final SessionService instance = SessionService._();
  SessionService._();

  String? _memoryToken;
  String? _userName;
  String? _email;

  Future<void> saveSession({required String token, String? userName, String? email}) async {
    _memoryToken = token;
    _userName = userName;
    _email = email;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyToken, token);
    if (userName != null) await prefs.setString(_keyUser, userName);
    if (email != null) await prefs.setString(_keyEmail, email);
  }

  Future<void> saveToken(String token) async {
    _memoryToken = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyToken, token);
  }

  Future<String?> getToken() async {
    if (_memoryToken != null && _memoryToken!.isNotEmpty) return _memoryToken;
    final prefs = await SharedPreferences.getInstance();
    _memoryToken = prefs.getString(_keyToken);
    return _memoryToken;
  }

  Future<Map<String, String?>> getUserInfo() async {
    if (_userName != null && _email != null) {
      return {'userName': _userName, 'email': _email};
    }
    final prefs = await SharedPreferences.getInstance();
    _userName = prefs.getString(_keyUser);
    _email = prefs.getString(_keyEmail);
    return {'userName': _userName, 'email': _email};
  }

  Future<void> clear() async {
    _memoryToken = null;
    _userName = null;
    _email = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
