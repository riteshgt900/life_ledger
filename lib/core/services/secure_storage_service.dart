import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  static const _storage = FlutterSecureStorage();
  static const _apiKeyKey = 'gemini_api_key';
  static const _modelKey = 'gemini_model';
  static const _callsKey = 'gemini_api_calls';
  static const _callsDateKey = 'gemini_api_calls_date';
  static const _limitKey = 'gemini_api_limit';
  static const _themePresetKey = 'theme_preset';
  static const _customThemeKey = 'custom_theme_colors';

  // Private constructor
  SecureStorageService._();
  static final SecureStorageService instance = SecureStorageService._();

  Future<void> saveApiKey(String apiKey) async {
    await _storage.write(key: _apiKeyKey, value: apiKey);
  }

  Future<String?> getApiKey() async {
    return await _storage.read(key: _apiKeyKey);
  }

  Future<void> saveModel(String model) async {
    await _storage.write(key: _modelKey, value: model);
  }

  Future<String?> getModel() async {
    return await _storage.read(key: _modelKey);
  }

  Future<void> deleteApiKey() async {
    await _storage.delete(key: _apiKeyKey);
    await _storage.delete(key: _modelKey);
  }

  Future<void> incrementApiCallCount() async {
    final now = DateTime.now();
    final dateStr = '\${now.year}-\${now.month}-\${now.day}';
    final savedDate = await _storage.read(key: _callsDateKey);

    int count = 0;
    if (savedDate == dateStr) {
      final savedCount = await _storage.read(key: _callsKey);
      count = int.tryParse(savedCount ?? '0') ?? 0;
    } else {
      await _storage.write(key: _callsDateKey, value: dateStr);
    }
    
    count++;
    await _storage.write(key: _callsKey, value: count.toString());
  }

  Future<int> getApiCallCount() async {
    final now = DateTime.now();
    final dateStr = '\${now.year}-\${now.month}-\${now.day}';
    final savedDate = await _storage.read(key: _callsDateKey);

    if (savedDate == dateStr) {
      final savedCount = await _storage.read(key: _callsKey);
      return int.tryParse(savedCount ?? '0') ?? 0;
    }
    return 0;
  }

  Future<void> saveApiLimit(int limit) async {
    await _storage.write(key: _limitKey, value: limit.toString());
  }

  Future<int> getApiLimit() async {
    final limitStr = await _storage.read(key: _limitKey);
    return int.tryParse(limitStr ?? '1500') ?? 1500;
  }

  Future<void> saveThemePreset(String preset) async {
    await _storage.write(key: _themePresetKey, value: preset);
  }

  Future<String> getThemePreset() async {
    final preset = await _storage.read(key: _themePresetKey);
    return preset ?? 'midnight';
  }

  Future<void> saveCustomThemeColors(Map<String, int> colors) async {
    final jsonStr = jsonEncode(colors);
    await _storage.write(key: _customThemeKey, value: jsonStr);
  }

  Future<Map<String, int>?> getCustomThemeColors() async {
    final jsonStr = await _storage.read(key: _customThemeKey);
    if (jsonStr == null) return null;
    try {
      final decoded = jsonDecode(jsonStr) as Map<String, dynamic>;
      return decoded.map((key, value) => MapEntry(key, value as int));
    } catch (e) {
      return null;
    }
  }
}
