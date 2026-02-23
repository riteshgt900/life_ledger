import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  static const _storage = FlutterSecureStorage();
  static const _apiKeyKey = 'gemini_api_key';
  static const _modelKey = 'gemini_model';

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
}
