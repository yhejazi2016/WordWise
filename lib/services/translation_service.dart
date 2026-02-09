import 'dart:convert';
import 'package:http/http.dart' as http;

class TranslationService {
  // Free Dictionary API for English definitions
  static const String _dictionaryApiBase = 'https://api.dictionaryapi.dev/api/v2/entries/en';
  
  // MyMemory Translation API (free tier: 500 requests/day)
  static const String _translationApiBase = 'https://api.mymemory.translated.net/get';

  // Fetch English word definition
  Future<Map<String, dynamic>?> fetchDefinition(String word) async {
    try {
      final url = Uri.parse('$_dictionaryApiBase/$word');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        if (data.isNotEmpty) {
          final wordData = data[0];
          
          // Extract first meaning
          String definition = '';
          String? example;
          
          if (wordData['meanings'] != null && wordData['meanings'].isNotEmpty) {
            final meaning = wordData['meanings'][0];
            if (meaning['definitions'] != null && meaning['definitions'].isNotEmpty) {
              definition = meaning['definitions'][0]['definition'] ?? '';
              example = meaning['definitions'][0]['example'];
            }
          }

          return {
            'definition': definition,
            'example': example,
            'phonetic': wordData['phonetic'] ?? '',
          };
        }
      }
      return null;
    } catch (e) {
      print('Error fetching definition: $e');
      return null;
    }
  }

  // Translate text between English and Arabic
  Future<String?> translate(String text, {required String fromLang, required String toLang}) async {
    try {
      final url = Uri.parse(
        '$_translationApiBase?q=$text&langpair=$fromLang|$toLang'
      );
      
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['responseData'] != null) {
          return data['responseData']['translatedText'];
        }
      }
      return null;
    } catch (e) {
      print('Error translating: $e');
      return null;
    }
  }

  // Fetch complete word data for English word
  Future<Map<String, String?>> fetchEnglishWordData(String word) async {
    final cleanWord = word.trim().toLowerCase();
    
    // Get definition from dictionary API
    final defData = await fetchDefinition(cleanWord);
    
    // Get Arabic translation
    final translation = await translate(cleanWord, fromLang: 'en', toLang: 'ar');
    
    // Use example from dictionary or generate simple one
    String? example = defData?['example'];
    if (example == null || example.isEmpty) {
      example = 'I learned a new word: $cleanWord.';
    }

    return {
      'definition': defData?['definition'] ?? 'Definition not found',
      'translation': translation ?? 'ترجمة غير متوفرة',
      'example': example,
    };
  }

  // Fetch complete word data for Arabic word
  Future<Map<String, String?>> fetchArabicWordData(String word) async {
    final cleanWord = word.trim();
    
    // Get English translation
    final translation = await translate(cleanWord, fromLang: 'ar', toLang: 'en');
    
    // For Arabic, we'll use translation as definition
    final definition = await translate(cleanWord, fromLang: 'ar', toLang: 'en');
    
    // Simple example
    final example = 'كلمة جديدة: $cleanWord';

    return {
      'definition': definition ?? 'التعريف غير متوفر',
      'translation': translation ?? 'Translation not found',
      'example': example,
    };
  }

  // Auto-detect language and fetch appropriate data
  Future<Map<String, dynamic>> fetchWordData(String word) async {
    final cleanWord = word.trim();
    
    // Simple language detection: check if contains Arabic characters
    final isArabic = RegExp(r'[\u0600-\u06FF]').hasMatch(cleanWord);
    
    final language = isArabic ? 'ar' : 'en';
    final data = isArabic
        ? await fetchArabicWordData(cleanWord)
        : await fetchEnglishWordData(cleanWord);

    return {
      'language': language,
      'word': cleanWord,
      'definition': data['definition'],
      'translation': data['translation'],
      'example': data['example'],
    };
  }
}
