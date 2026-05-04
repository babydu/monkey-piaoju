class LocalOcrResult {
  const LocalOcrResult({required this.text, required this.engine});

  final String text;
  final String engine;
}

class LocalOcrException implements Exception {
  const LocalOcrException(this.message);

  final String message;

  @override
  String toString() => message;
}

abstract class LocalOcrService {
  Future<LocalOcrResult> recognizeText({required String imagePath});
}
