import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_database_state.dart';
import 'demo_data_seeder.dart';

class LocalDatabase {
  LocalDatabase(this._prefs);

  static const String _storageKey = 'gca_mvp_db_v1';

  final SharedPreferences _prefs;
  late AppDatabaseState _state;

  AppDatabaseState get state => _state;

  Future<void> init() async {
    final raw = _prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) {
      _state = DemoDataSeeder.createInitialState();
      await _persist();
    } else {
      try {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        _state = AppDatabaseState.fromJson(map);
      } catch (_) {
        _state = DemoDataSeeder.createInitialState();
        await _persist();
      }
    }
  }

  /// Runs a mutation on a deep copy so any exception leaves the database untouched.
  Future<T> runAtomic<T>(T Function(AppDatabaseState draft) action) async {
    final draft = _state.deepCopy();
    final result = action(draft);
    _state = draft;
    await _persist();
    return result;
  }

  Future<void> resetDemoData() async {
    _state = DemoDataSeeder.createInitialState();
    await _persist();
  }

  Future<void> _persist() async {
    await _prefs.setString(_storageKey, jsonEncode(_state.toJson()));
  }
}
