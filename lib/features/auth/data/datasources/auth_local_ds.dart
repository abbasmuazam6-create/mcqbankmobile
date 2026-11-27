import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class AuthLocalDataSource {
  AuthLocalDataSource(this._prefs);

  static const _cachedUserKey = 'cached_auth_user_v1';
  final SharedPreferences _prefs;

  UserModel? readCachedUser() {
    final raw = _prefs.getString(_cachedUserKey);
    if (raw == null || raw.isEmpty) return null;
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return UserModel(
      uid: (map['uid'] ?? '').toString(),
      email: (map['email'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      role: (map['role'] ?? 'student').toString(),
      active: map['active'] == true,
    );
  }

  Future<void> cacheUser(UserModel user) async {
    await _prefs.setString(
      _cachedUserKey,
      jsonEncode({
        'uid': user.uid,
        'email': user.email,
        'name': user.name,
        'role': user.role,
        'active': user.active,
      }),
    );
  }

  Future<void> clearCachedUser() => _prefs.remove(_cachedUserKey);
}