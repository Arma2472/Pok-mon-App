import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class CardOcrService {
  final TextRecognizer _recognizer =
      TextRecognizer(script: TextRecognitionScript.latin);

  /// Extrait le texte brut d'une photo de carte puis tente d'isoler le nom.
  Future<String?> extractPokemonNameCandidate(String imagePath) async {
    final inputImage = InputImage.fromFilePath(imagePath);
    final recognized = await _recognizer.processImage(inputImage);

    final ignoredWords = {
      'stage',
      'basic',
      'base',
      'niveau',
      'pv',
      'hp',
      'ex',
      'gx',
      'vmax',
      'vstar',
      'trainer',
      'dresseur',
      'energy',
      'energie',
    };

    for (final block in recognized.blocks) {
      for (final line in block.lines) {
        final raw = line.text.trim();
        if (raw.isEmpty) continue;

        final cleaned = raw
            .replaceAll(RegExp(r'\b(PV|HP)\s*\d+', caseSensitive: false), '')
            .replaceAll(RegExp(r'[^a-zA-ZÀ-ÿ\- ]'), ' ')
            .trim();

        if (cleaned.length < 3) continue;

        final firstWord = cleaned.split(RegExp(r'\s+')).first.toLowerCase();
        if (ignoredWords.contains(firstWord)) continue;

        return firstWord;
      }
    }

    return null;
  }

  Future<void> dispose() async {
    await _recognizer.close();
  }
}
