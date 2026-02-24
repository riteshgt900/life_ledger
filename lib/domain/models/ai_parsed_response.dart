import 'dart:convert';

class AIParsedResponse {
  final List<AIParsedEvent> events;
  final String? insight;

  AIParsedResponse({required this.events, this.insight});

  factory AIParsedResponse.fromJson(String jsonStr) {
    try {
      final Map<String, dynamic> data = jsonDecode(jsonStr);
      final List<dynamic> eventsList = data['events'] ?? [];
      
      return AIParsedResponse(
        events: eventsList.map((e) => AIParsedEvent.fromMap(e)).toList(),
        insight: data['insight'],
      );
    } catch (e) {
      // Fallback or rethrow
      return AIParsedResponse(events: []);
    }
  }
}

class AIParsedEvent {
  final String type; // 'income' or 'expense'
  final double amount;
  final String title;
  final String? description;
  final String category;
  final String? subcategory;
  final DateTime? date;
  final double confidence;

  AIParsedEvent({
    required this.type,
    required this.amount,
    required this.title,
    this.description,
    required this.category,
    this.subcategory,
    this.date,
    this.confidence = 0.0,
  });

  factory AIParsedEvent.fromMap(Map<String, dynamic> map) {
    return AIParsedEvent(
      type: map['type']?.toString().toLowerCase() ?? 'expense',
      amount: (map['amount'] is num) 
          ? (map['amount'] as num).toDouble() 
          : double.tryParse(map['amount']?.toString().replaceAll(',', '') ?? '0') ?? 0.0,
      title: map['title']?.toString() ?? 'Untitled',
      description: map['description']?.toString(),
      category: map['category']?.toString() ?? 'Uncategorized',
      subcategory: map['subcategory']?.toString(),
      date: map['date'] != null ? DateTime.tryParse(map['date'].toString().trim()) : null,
      confidence: (map['confidence'] is num) 
          ? (map['confidence'] as num).toDouble() 
          : double.tryParse(map['confidence']?.toString() ?? '0') ?? 0.0,
    );
  }
}
