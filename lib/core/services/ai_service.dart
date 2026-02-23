import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:life_ledger/core/services/secure_storage_service.dart';

class RateLimitException implements Exception {
  final String message;
  RateLimitException(this.message);
  @override
  String toString() => message;
}

class AIException implements Exception {
  final String message;
  AIException(this.message);
  @override
  String toString() => message;
}

class AIService {
  // Rate Limiting: 15 requests per minute
  static const int _maxRequestsPerMinute = 15;
  static final List<DateTime> _requestTimestamps = [];

  GenerativeModel? _model;
  bool _isInitialized = false;
  String _selectedModel = 'gemini-1.5-flash'; // Default to stable modern model

  Future<void> initialize() async {
    final apiKey = await SecureStorageService.instance.getApiKey();
    final savedModel = await SecureStorageService.instance.getModel();
    
    print('AI SERVICE: Initializing...');
    print('AI SERVICE: Stored model is: $savedModel');

    if (savedModel != null && savedModel.isNotEmpty) {
      _selectedModel = savedModel;
    } else {
      _selectedModel = 'gemini-1.5-flash'; // Fallback
    }

    // CRITICAL: Ensure we never use the legacy name
    if (_selectedModel == 'gemini-pro') {
       print('AI SERVICE: ALERT - Detected legacy model gemini-pro. Forcing gemini-1.5-flash');
       _selectedModel = 'gemini-1.5-flash';
    }

    print('AI SERVICE: Active model will be: $_selectedModel');

    if (apiKey != null && apiKey.isNotEmpty) {
      _model = GenerativeModel(model: _selectedModel, apiKey: apiKey);
      _isInitialized = true;
      print('AI SERVICE: Initialization complete for $_selectedModel');
    } else {
      print('AI SERVICE: Initialization skipped - No API Key');
    }
  }

  String get currentModel => _selectedModel;

  bool get isReady => _isInitialized && _model != null;

  void _checkRateLimit() {
    final now = DateTime.now();
    // Remove requests older than 1 minute
    _requestTimestamps.removeWhere((t) => now.difference(t).inMinutes >= 1);

    if (_requestTimestamps.length >= _maxRequestsPerMinute) {
      throw RateLimitException('Rate limit exceeded. Please try again in a minute.');
    }
    
    _requestTimestamps.add(now);
  }

  Future<String> sendMessage(String prompt) async {
    if (!isReady) {
      // Try to re-init in case key was just added
      await initialize();
      if (!isReady) {
        throw AIException('AI Service not initialized. Please add your API Key in Settings.');
      }
    }

    _checkRateLimit();

    try {
      final content = [Content.text(prompt)];
      final response = await _model!.generateContent(content);
      
      if (response.text == null) {
        throw AIException('Empty response from AI.');
      }
      
      return response.text!;
    } catch (e) {
      if (e is RateLimitException) rethrow;
      throw AIException('AI Error: ${e.toString()}');
    }
  }

  // ---------------------------------------------------------------------------
  // INTELLIGENCE ENGINES
  // ---------------------------------------------------------------------------

  /// Generates insights based on monthly summary
  Future<String> generateMonthlyAnalysis(
    double income, 
    double expense, 
    List<Map<String, dynamic>> categoryBreakdown,
    DateTime month
  ) async {
    final categoriesStr = categoryBreakdown
        .map((c) => "${c['category']}: ${c['total']}")
        .join(', ');
        
    final prompt = '''
    Analyze this financial month and provide 3 brief, actionable insights.
    
    Data for ${month.toIso8601String()}:
    - Total Income: $income
    - Total Expense: $expense
    - Savings Rate: ${income > 0 ? ((income - expense) / income * 100).toStringAsFixed(1) : 0}%
    - Top Categories: $categoriesStr
    
    Format:
    1. Overall Health: (Good/Caution/Critical)
    2. Key Observation: (e.g. "Dining out is 30% of expenses")
    3. Tip: (One sentence advice)
    
    Keep it friendly and encouraging. No markdown.
    ''';

    return await sendMessage(prompt);
  }

  /// Parses natural language into a JSON string representing events
  Future<String> parseEntry(String userInput, String dateContext, List<String> categories) async {
    final categoryList = categories.join(', ');
    
    final prompt = '''
    You are an intelligent financial assistant. Parse the following input into structured JSON.
    
    INPUT: "$userInput"
    CONTEXT DATE: $dateContext
    EXISTING CATEGORIES: [$categoryList]
    
    RULES:
    1. Output strictly valid JSON. No markdown formatting.
    2. Return an object with an "events" array.
    3. Each event must have:
       - type: "income" or "expense"
       - amount: number
       - title: string (short summary)
       - description: string (original text or detail)
       - category: string (match existing if possible, or suggest new)
       - subcategory: string (optional)
       - date: ISO 8601 string
       - confidence: number (0.0 to 1.0)
    4. If the user mentions a refund, handle logically.
    5. If multiple items are mentioned ("350 tyre, 130 petrol"), split them.

    Output JSON Only.
    ''';

    // Call API
    String rawResponse = await sendMessage(prompt);
    
    // Sanitize Response (remove potential Markdown code blocks)
    rawResponse = rawResponse.replaceAll('```json', '').replaceAll('```', '').trim();
    
    return rawResponse;
  }
}
