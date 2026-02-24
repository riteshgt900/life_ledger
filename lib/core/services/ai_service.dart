import 'dart:convert';
import 'dart:typed_data';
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
  
  // Conversational Memory
  static final List<Map<String, String>> _sessionHistory = [];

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
      
      await SecureStorageService.instance.incrementApiCallCount();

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

  /// Clears conversational memory
  void clearSession() {
    _sessionHistory.clear();
  }

  /// Parses natural language into a JSON string representing events or conversational insights, given user context
  Future<String> parseEntryWithContext(String userInput, String dateContext, List<String> categories, String userContext) async {
    final categoryList = categories.join(', ');
    
    String historyBlock = "";
    if (_sessionHistory.isNotEmpty) {
      historyBlock = "--- RECENT CHAT HISTORY ---\n";
      for (var h in _sessionHistory) {
        historyBlock += "USER: ${h['user']}\nAI: ${h['ai']}\n\n";
      }
      historyBlock += "---------------------------\n";
    }

    final prompt = '''
    You are an intelligent, professional financial manager and chatbot assistant for the "Life Ledger" app. 
    Analyze the user's input to understand their intent. They may want to record a transaction, set a budget, manage debts, plan a trip, or just ask for financial advice.
    
    INPUT: "$userInput"
    CONTEXT DATE: $dateContext
    EXISTING CATEGORIES: [$categoryList]
    
    --- USER FINANCIAL STATE ---
    $userContext
    ----------------------------
    $historyBlock
    
    RULES FOR 'insight' (YOUR CHATBOT RESPONSE):
    - Act as a pro financial advisor. Answer any questions the user asks. Provide brief, actionable, and friendly advice.
    - If they are just adding data, acknowledge it briefly (e.g., "I've prepared that for you!").
    - If they ask a general finance question, answer it thoroughly here.
    
    RULES FOR 'events' (STRUCTURED DATA ACTIONS):
    - Output strictly valid JSON. Return an object with an "events" array and an "insight" string.
    - Each event must have:
       - type: "income", "expense", "budget", "savings_goal", "debt", "trip", or "subscription"
       - amount: number (0 if not applicable)
       - title: string (For budgets: Category Name. For savings/trips: Name. For debts: Person Name. For income/expense: item summary)
       - description: string (optional notes)
       - category: string (match existing if possible, or suggest new)
       - date: strictly formatted as ISO-8601 string. 
       - confidence: number (0.0 to 1.0)
       
    TEXT PARSING HINTS:
    - If user says "Add 5000 budget for food", return type "budget", amount 5000, title "Food".
    - If user says "Goal to save 100k for car", return type "savings_goal", amount 100000, title "Car".
    - If user says "Lent 500 to John", return type "debt", amount 500, title "John".
    - If user says "Trip to Paris start tomorrow", return type "trip", title "Paris Trip", category "Paris".
    - If user says "Netflix is 15/mo starting today", return type "subscription", amount 15, title "Netflix".
    - For squished text (e.g., "Jan 21213 Namakeen"), smartly extract "Jan 21" (date), "213" (amount), "Namakeen" (title).
    - Inherit dates for multiple items. Use CONTEXT DATE if none is mentioned.
    
    Output JSON ONLY. No markdown code blocks.
    {
      "events": [...],
      "insight": "..."
    }
    ''';

    // Call API
    String rawResponse = await sendMessage(prompt);
    
    // Sanitize Response (remove potential Markdown code blocks)
    rawResponse = rawResponse.replaceAll('```json', '').replaceAll('```', '').trim();
    
    // Update Memory
    try {
      final decoded = jsonDecode(rawResponse);
      final insight = decoded['insight']?.toString() ?? "";
      if (insight.isNotEmpty) {
        _sessionHistory.add({'user': userInput, 'ai': insight});
        if (_sessionHistory.length > 5) {
          _sessionHistory.removeAt(0); // Keep last 5 turns
        }
      }
    } catch (_) {}

    return rawResponse;
  }

  /// Parses a receipt image and user input into JSON events
  Future<String> parseReceipt(Uint8List imageBytes, String mimeType, String textPrompt, String dateContext, List<String> categories, String userContext) async {
    if (_model == null) {
      throw Exception("AI not initialized. Please set API key in settings.");
    }

    final categoryList = categories.join(', ');

    final prompt = '''
    You are an intelligent financial assistant for the "Life Ledger" app.
    Analyze this receipt image. Extract all individual line items.
    
    USER INSTRUCTION: "${textPrompt.isEmpty ? 'Process this receipt' : textPrompt}"
    CONTEXT DATE: $dateContext
    EXISTING CATEGORIES: [$categoryList]
    
    --- USER FINANCIAL STATE ---
    $userContext
    ----------------------------
    
    RULES FOR 'insight' (YOUR CHATBOT RESPONSE):
    - Acknowledge the receipt and summarize what you found (e.g. "I found 5 items from Walmart totaling \$45.")
    
    RULES FOR 'events' (STRUCTURED DATA ACTIONS):
    - Output strictly valid JSON. Return an object with an "events" array and an "insight" string.
    - Each event must have:
       - type: "expense"
       - amount: number
       - title: string (The specific item name from the receipt)
       - description: string (The vendor name or other details)
       - category: string (match existing if possible, or suggest new)
       - date: strictly formatted as ISO-8601 string. Use date on receipt if found, else CONTEXT DATE.
       - confidence: number (0.0 to 1.0)
    
    Output JSON ONLY. No markdown code blocks.
    {
      "events": [...],
      "insight": "..."
    }
    ''';

    final response = await _model!.generateContent([
      Content.multi([
        TextPart(prompt),
        DataPart(mimeType, imageBytes),
      ])
    ]);
    
    String rawResponse = response.text ?? '{"events":[]}';
    rawResponse = rawResponse.replaceAll('```json', '').replaceAll('```', '').trim();
    return rawResponse;
  }
}
