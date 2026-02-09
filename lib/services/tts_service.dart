import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  final FlutterTts _flutterTts = FlutterTts();
  bool _isInitialized = false;

  // Initialize TTS
  Future<void> init() async {
    if (_isInitialized) return;

    // Set default settings
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setSpeechRate(0.5); // Normal speed
    await _flutterTts.setPitch(1.0);

    _isInitialized = true;
  }

  // Speak text with specified language
  Future<void> speak(String text, {required String language}) async {
    if (!_isInitialized) await init();

    try {
      // Set language code
      final langCode = language == 'ar' ? 'ar-SA' : 'en-US';
      await _flutterTts.setLanguage(langCode);
      
      // Speak the text
      await _flutterTts.speak(text);
    } catch (e) {
      print('Error speaking: $e');
    }
  }

  // Speak English text
  Future<void> speakEnglish(String text) async {
    await speak(text, language: 'en');
  }

  // Speak Arabic text
  Future<void> speakArabic(String text) async {
    await speak(text, language: 'ar');
  }

  // Stop speaking
  Future<void> stop() async {
    await _flutterTts.stop();
  }

  // Pause speaking
  Future<void> pause() async {
    await _flutterTts.pause();
  }

  // Set speech rate (0.0 to 1.0)
  Future<void> setSpeechRate(double rate) async {
    await _flutterTts.setSpeechRate(rate);
  }

  // Set pitch (0.5 to 2.0)
  Future<void> setPitch(double pitch) async {
    await _flutterTts.setPitch(pitch);
  }

  // Get available languages
  Future<List<dynamic>> getAvailableLanguages() async {
    return await _flutterTts.getLanguages;
  }
}
