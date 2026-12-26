import 'package:shared_preferences/shared_preferences.dart';

abstract class WellnessStorage {
  Future<String?> read();
  Future<void> write(String value);
  Future<void> clear();
}

class MemoryWellnessStorage implements WellnessStorage {
  MemoryWellnessStorage([this._data]);

  String? _data;

  @override
  Future<String?> read() async => _data;

  @override
  Future<void> write(String value) async {
    _data = value;
  }

  @override
  Future<void> clear() async {
    _data = null;
  }
}

class SharedPrefsWellnessStorage implements WellnessStorage {
  const SharedPrefsWellnessStorage({
    this.storageKey = 'mindbloom_wellness_store_v1',
  });

  final String storageKey;

  @override
  Future<String?> read() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(storageKey);
  }

  @override
  Future<void> write(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(storageKey, value);
  }

  @override
  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(storageKey);
  }
}
