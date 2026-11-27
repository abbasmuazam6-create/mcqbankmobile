import 'package:drift/drift.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../database/app_database.dart' as db;

class AccountDataResetService {
  AccountDataResetService({
    required db.AppDatabase database,
    required SharedPreferences prefs,
  })  : _db = database,
        _prefs = prefs;

  final db.AppDatabase _db;
  final SharedPreferences _prefs;

  static const _lastActiveUidKey = 'last_active_uid_v1';

  String? get lastActiveUid => _prefs.getString(_lastActiveUidKey);

  Future<void> setLastActiveUid(String? uid) async {
    if (uid == null || uid.isEmpty) {
      await _prefs.remove(_lastActiveUidKey);
    } else {
      await _prefs.setString(_lastActiveUidKey, uid);
    }
  }

  /// Clears user-scoped local tables so switching accounts never exposes
  /// another user's attempts, mistakes, study blocks, or queued sync items.
  Future<void> clearUserScopedData({bool clearQuestionCache = false}) async {
    await _db.transaction(() async {
      await _db.delete(_db.attempts).go();
      await _db.delete(_db.mistakeEntries).go();
      await _db.delete(_db.studyBlocks).go();
      await _db.delete(_db.syncQueueItems).go();

      if (clearQuestionCache) {
        await _db.delete(_db.questions).go();
      }
    });
  }

  /// Runs when auth state changes. If the signed-in uid differs from the
  /// previous uid (or becomes null on sign-out), wipes stale user data first.
  Future<bool> handleAuthUserChanged(String? newUid) async {
    final previousUid = lastActiveUid;
    final switchedOrSignedOut =
        previousUid != null && previousUid != newUid;

    if (switchedOrSignedOut || newUid == null) {
      await clearUserScopedData(clearQuestionCache: switchedOrSignedOut);
    }

    await setLastActiveUid(newUid);
    return switchedOrSignedOut;
  }
}