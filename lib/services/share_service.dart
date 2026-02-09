import 'dart:convert';
import 'package:share_plus/share_plus.dart';
import 'package:memorize_me/models/word_model.dart';

class ShareService {
  // Share a word to social media or other apps
  Future<void> shareWord(Word word, {String? sharedByName}) async {
    try {
      // Create shareable text message
      final message = _createShareMessage(word);
      
      // Create deep link for app-to-app sharing
      final deepLink = _createDeepLink(word, sharedByName);
      
      // Combine message and link
      final fullMessage = '$message\n\n$deepLink';
      
      // Trigger share sheet
      await Share.share(
        fullMessage,
        subject: 'WordWise: ${word.word}',
      );
    } catch (e) {
      print('Error sharing word: $e');
    }
  }

  // Create a formatted message for sharing
  String _createShareMessage(Word word) {
    final buffer = StringBuffer();
    buffer.writeln('📚 Learn this word with me on WordWise!');
    buffer.writeln('');
    buffer.writeln('Word: ${word.word}');
    buffer.writeln('${word.language == 'en' ? '🇬🇧' : '🇸🇦'} ${word.definition}');
    buffer.writeln('');
    buffer.writeln('Translation: ${word.translation}');
    
    if (word.exampleSentence != null && word.exampleSentence!.isNotEmpty) {
      buffer.writeln('');
      buffer.writeln('Example: ${word.exampleSentence}');
    }
    
    return buffer.toString();
  }

  // Create deep link for app-to-app sharing
  String _createDeepLink(Word word, String? sharedByName) {
    // Encode word data as JSON
    final wordData = word.toJson();
    if (sharedByName != null) {
      wordData['sharedBy'] = sharedByName;
    }
    
    final jsonString = json.encode(wordData);
    final encodedData = Uri.encodeComponent(jsonString);
    
    // Create deep link
    return 'wordwise://import?data=$encodedData';
  }

  // Parse shared word from deep link
  Word? parseSharedWord(String deepLink) {
    try {
      final uri = Uri.parse(deepLink);
      
      if (uri.scheme != 'wordwise' || uri.host != 'import') {
        return null;
      }
      
      final encodedData = uri.queryParameters['data'];
      if (encodedData == null) return null;
      
      final jsonString = Uri.decodeComponent(encodedData);
      final wordData = json.decode(jsonString);
      
      return Word.fromJson(wordData as Map<String, dynamic>);
    } catch (e) {
      print('Error parsing shared word: $e');
      return null;
    }
  }

  // Export word to JSON string
  String exportWordToJson(Word word) {
    return json.encode(word.toJson());
  }

  // Import word from JSON string
  Word? importWordFromJson(String jsonString) {
    try {
      final data = json.decode(jsonString);
      return Word.fromJson(data as Map<String, dynamic>);
    } catch (e) {
      print('Error importing word: $e');
      return null;
    }
  }
}
