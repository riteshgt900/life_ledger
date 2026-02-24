import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

class OCRService {
  static final OCRService instance = OCRService._();
  OCRService._();

  final TextRecognizer textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
  final ImagePicker _picker = ImagePicker();

  Future<Map<String, dynamic>?> scanReceipt({bool useGallery = false}) async {
    final XFile? image = await _picker.pickImage(
      source: useGallery ? ImageSource.gallery : ImageSource.camera,
      imageQuality: 80,
    );
    
    if (image == null) return null;

    final inputImage = InputImage.fromFilePath(image.path);
    final RecognizedText recognizedText = await textRecognizer.processImage(inputImage);

    double maxAmount = 0.0;
    String fullText = recognizedText.text;

    // Pattern to look for numbers formatting like $12.99 or 45,00
    final amountRegex = RegExp(r'[$€£₹]?\s*(\d+[.,]\d{2})');
    final matches = amountRegex.allMatches(fullText);
    
    for (var match in matches) {
      if (match.groupCount >= 1) {
        String valStr = match.group(1)!.replaceAll(',', '.');
        double? val = double.tryParse(valStr);
        if (val != null && val > maxAmount) {
          // Assume the largest matching number on the receipt is the Total
          maxAmount = val;
        }
      }
    }

    // Attempt to extract a date
    final dateRegex = RegExp(r'(\d{1,2}[/-]\d{1,2}[/-]\d{2,4})');
    final dateMatch = dateRegex.firstMatch(fullText);
    String? dateStr = dateMatch?.group(1);

    return {
      'text': fullText,
      'amount': maxAmount > 0 ? maxAmount : null,
      'dateStr': dateStr,
      'imagePath': image.path,
    };
  }

  void dispose() {
    textRecognizer.close();
  }
}
