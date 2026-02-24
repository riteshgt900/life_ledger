import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  static const _storage = FlutterSecureStorage();
  static const _apiKeyKey = 'gemini_api_key';
  static const _modelKey = 'gemini_model';
  static const _callsKey = 'gemini_api_calls';
  static const _callsDateKey = 'gemini_api_calls_date';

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
}
