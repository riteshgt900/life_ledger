import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'ai_service.dart';

class OCRService {
  static final OCRService instance = OCRService._();
  OCRService._();

  final TextRecognizer _textRecognizer =
      TextRecognizer(script: TextRecognitionScript.latin);
  final ImagePicker _picker = ImagePicker();
  final AIService _ai = AIService();

  /// Scan a receipt from camera or gallery.
  /// Uses Gemini AI (if configured) for intelligent parsing, with OCR regex fallback.
  ///
  /// Returns:
  ///   'imagePath'    — String (persistent file path)
  ///   'amount'       — double?
  ///   'merchantName' — String?
  ///   'category'     — String? (fullPath like "Food > Restaurant")
  ///   'parsedDate'   — DateTime?
  ///   'note'         — String? (AI insight or description)
  Future<Map<String, dynamic>?> scanReceipt({
    bool useGallery = false,
    List<String> categories = const [],
  }) async {
    final XFile? image = await _picker.pickImage(
      source: useGallery ? ImageSource.gallery : ImageSource.camera,
      imageQuality: 85,
    );
    if (image == null) return null;

    // Copy to persistent storage
    final appDir = await getApplicationDocumentsDirectory();
    final fileName = 'receipt_${const Uuid().v4()}.jpg';
    final savedImage = await File(image.path).copy('${appDir.path}/$fileName');

    // ── Try AI-powered parsing first ──
    try {
      await _ai.initialize();
      if (_ai.isReady) {
        final result = await _parseWithAI(savedImage, categories);
        if (result != null) {
          result['imagePath'] = savedImage.path;
          return result;
        }
      }
    } catch (e) {
      // AI failed — fall through to OCR regex
      print('AI receipt parsing failed, falling back to OCR: $e');
    }

    // ── Fallback: OCR + regex ──
    return await _parseWithOCR(savedImage);
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // AI-POWERED PARSING (Gemini Vision)
  // ═══════════════════════════════════════════════════════════════════════════

  Future<Map<String, dynamic>?> _parseWithAI(
    File imageFile,
    List<String> categories,
  ) async {
    final imageBytes = await imageFile.readAsBytes();
    final dateContext = DateFormat('yyyy-MM-dd').format(DateTime.now());

    final rawJson = await _ai.parseReceipt(
      imageBytes,
      'image/jpeg',
      'Extract the total amount, store/merchant name, date, and best matching expense category from this receipt.',
      dateContext,
      categories,
      '', // no extra user context needed
    );

    final decoded = jsonDecode(rawJson) as Map<String, dynamic>;
    final events = decoded['events'] as List<dynamic>? ?? [];
    final insight = decoded['insight'] as String? ?? '';

    if (events.isEmpty) return null;

    // Use the first event (or aggregate — most receipts = 1 total)
    // Find the event with the highest amount (the total)
    Map<String, dynamic>? bestEvent;
    double maxAmount = 0;
    for (final e in events) {
      final amt = (e['amount'] as num?)?.toDouble() ?? 0;
      if (amt >= maxAmount) {
        maxAmount = amt;
        bestEvent = e as Map<String, dynamic>;
      }
    }

    if (bestEvent == null) return null;

    // Parse the date from the event
    DateTime? parsedDate;
    if (bestEvent['date'] != null) {
      try {
        parsedDate = DateTime.parse(bestEvent['date']);
      } catch (_) {}
    }

    return {
      'imagePath': '', // will be set by caller
      'amount': maxAmount > 0 ? maxAmount : null,
      'merchantName': bestEvent['description'] as String? ??
          bestEvent['title'] as String?,
      'category': bestEvent['category'] as String?,
      'parsedDate': parsedDate,
      'note': insight,
      'aiPowered': true,
    };
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // FALLBACK: OCR + REGEX PARSING
  // ═══════════════════════════════════════════════════════════════════════════

  Future<Map<String, dynamic>> _parseWithOCR(File imageFile) async {
    final inputImage = InputImage.fromFilePath(imageFile.path);
    final recognized = await _textRecognizer.processImage(inputImage);
    final fullText = recognized.text;
    final lowerText = fullText.toLowerCase();

    return {
      'imagePath': imageFile.path,
      'amount': _extractAmount(fullText),
      'merchantName': _extractMerchant(fullText),
      'category': _detectCategory(lowerText),
      'parsedDate': _extractDate(fullText),
      'note': null,
      'aiPowered': false,
    };
  }

  // ── Amount ──
  double? _extractAmount(String text) {
    double maxAmount = 0.0;
    final patterns = [
      RegExp(r'[₹$€£]\s*([\d,]+\.?\d*)', caseSensitive: false),
      RegExp(
          r'(?:grand\s*)?(?:total|amount|net|due|payable)\s*:?\s*[₹$€£]?\s*([\d,]+\.?\d*)',
          caseSensitive: false),
      RegExp(r'(\d+[.,]\d{2})\b'),
    ];
    for (final regex in patterns) {
      for (final match in regex.allMatches(text)) {
        if (match.groupCount >= 1) {
          String valStr = match.group(1)!.replaceAll(',', '');
          final val = double.tryParse(valStr);
          if (val != null && val > maxAmount && val < 10000000) {
            maxAmount = val;
          }
        }
      }
    }
    return maxAmount > 0 ? maxAmount : null;
  }

  // ── Date ──
  DateTime? _extractDate(String text) {
    final datePatterns = [
      RegExp(r'(\d{1,2})[/-](\d{1,2})[/-](\d{4})'),
      RegExp(r'(\d{1,2})[/-](\d{1,2})[/-](\d{2})\b'),
      RegExp(r'(\d{4})-(\d{2})-(\d{2})'),
    ];
    for (final regex in datePatterns) {
      final match = regex.firstMatch(text);
      if (match != null) {
        try {
          if (match.pattern == datePatterns[2].pattern) {
            return DateTime(int.parse(match.group(1)!),
                int.parse(match.group(2)!), int.parse(match.group(3)!));
          }
          int day = int.parse(match.group(1)!);
          int month = int.parse(match.group(2)!);
          int year = int.parse(match.group(3)!);
          if (year < 100) year += 2000;
          if (month > 12 && day <= 12) {
            final temp = day; day = month; month = temp;
          }
          if (month >= 1 && month <= 12 && day >= 1 && day <= 31) {
            final parsed = DateTime(year, month, day);
            final now = DateTime.now();
            if (parsed.isAfter(DateTime(now.year - 2)) &&
                parsed.isBefore(now.add(const Duration(days: 60)))) {
              return parsed;
            }
          }
        } catch (_) { continue; }
      }
    }
    return null;
  }

  // ── Merchant ──
  String? _extractMerchant(String text) {
    final lines = text.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();
    for (final line in lines) {
      if (line.length < 3) continue;
      if (RegExp(r'^\d[\d\s/\-:.,]+$').hasMatch(line)) continue;
      if (RegExp(
              r'^(total|subtotal|tax|gst|cgst|sgst|amount|qty|quantity|item|date|time|invoice|bill|receipt|cash|card|upi|change|balance)',
              caseSensitive: false)
          .hasMatch(line)) continue;
      return line.split(' ').map((w) {
        if (w.isEmpty) return w;
        return w[0].toUpperCase() + w.substring(1).toLowerCase();
      }).join(' ');
    }
    return null;
  }

  // ── Category ──
  String? _detectCategory(String lowerText) {
    const Map<String, List<String>> kw = {
      'Food > Restaurant': ['restaurant', 'dining', 'biryani', 'pizza', 'burger', 'thali', 'dhaba'],
      'Food > Delivery': ['swiggy', 'zomato', 'uber eats'],
      'Food > Beverages': ['cafe', 'coffee', 'tea', 'starbucks', 'chaayos'],
      'Food > Grocery': ['grocery', 'supermarket', 'dmart', 'bigbasket', 'blinkit', 'zepto'],
      'Food': ['food', 'meal', 'lunch', 'dinner', 'breakfast', 'canteen'],
      'Transport': ['uber', 'ola', 'rapido', 'metro', 'cab', 'taxi', 'auto', 'rickshaw'],
      'Vehicle > Fuel': ['petrol', 'diesel', 'fuel', 'gas station'],
      'Shopping > Electronics': ['amazon', 'flipkart', 'electronics', 'mobile', 'laptop'],
      'Shopping > Clothing': ['myntra', 'ajio', 'clothing', 'fashion'],
      'Shopping': ['shopping', 'mall', 'store', 'mart'],
      'Health': ['hospital', 'clinic', 'pharmacy', 'medicine', 'apollo'],
      'Bills & Recharge': ['recharge', 'jio', 'airtel', 'electricity', 'wifi', 'bill'],
      'Entertainment': ['movie', 'cinema', 'bookmyshow', 'pvr', 'netflix', 'spotify'],
      'Personal Care': ['salon', 'haircut', 'barber', 'spa', 'grooming'],
      'Travel': ['hotel', 'flight', 'makemytrip', 'oyo', 'airbnb'],
    };
    String? best;
    int bestScore = 0;
    for (final entry in kw.entries) {
      int score = 0;
      for (final k in entry.value) {
        if (lowerText.contains(k)) score++;
      }
      if (score > bestScore) { bestScore = score; best = entry.key; }
    }
    return best;
  }

  void dispose() {
    _textRecognizer.close();
  }
}
