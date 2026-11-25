import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../game/model.dart';

abstract interface class SaveFile {
  Future<Json?> read();
  Future<void> write(Json data);
}

class LocalSave implements SaveFile {
  static const _key = 'unlock.numbers.flutter.v1';
  final SharedPreferencesAsync prefs = SharedPreferencesAsync();
  @override
  Future<Json?> read() async {
    final raw = await prefs.getString(_key);
    return raw == null ? null : jsonDecode(raw);
  }

  @override
  Future<void> write(Json data) => prefs.setString(_key, jsonEncode(data));
}
