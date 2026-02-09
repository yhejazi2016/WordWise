import 'package:hive_flutter/hive_flutter.dart';
import 'package:memorize_me/models/word_model.dart';

class DatabaseService {
  static const String _wordsBoxName = 'words';
  
  Box<Word>? _wordsBox;

  // Initialize Hive database
  Future<void> init() async {
    await Hive.initFlutter();
    
    // Register adapter if not already registered
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(WordAdapter());
    }
    
    _wordsBox = await Hive.openBox<Word>(_wordsBoxName);
  }

  // Get the words box
  Box<Word> get wordsBox {
    if (_wordsBox == null || !_wordsBox!.isOpen) {
      throw Exception('Database not initialized. Call init() first.');
    }
    return _wordsBox!;
  }

  // Add a new word
  Future<void> addWord(Word word) async {
    await wordsBox.put(word.id, word);
  }

  // Get a word by ID
  Word? getWord(String id) {
    return wordsBox.get(id);
  }

  // Get all words
  List<Word> getAllWords() {
    return wordsBox.values.toList();
  }

  // Get words by language
  List<Word> getWordsByLanguage(String language) {
    return wordsBox.values.where((word) => word.language == language).toList();
  }

  // Get words by difficulty
  List<Word> getWordsByDifficulty(String difficulty) {
    return wordsBox.values.where((word) => word.difficulty == difficulty).toList();
  }

  // Get shared words (words that have sharedBy field)
  List<Word> getSharedWords() {
    return wordsBox.values.where((word) => word.sharedBy != null).toList();
  }

  // Update a word
  Future<void> updateWord(Word word) async {
    await word.save();
  }

  // Delete a word
  Future<void> deleteWord(String id) async {
    await wordsBox.delete(id);
  }

  // Update word difficulty
  Future<void> updateDifficulty(String id, String difficulty) async {
    final word = getWord(id);
    if (word != null) {
      word.difficulty = difficulty;
      await word.save();
    }
  }

  // Increment review count
  Future<void> incrementReviewCount(String id) async {
    final word = getWord(id);
    if (word != null) {
      word.reviewCount++;
      await word.save();
    }
  }

  // Get total word count
  int getTotalWordCount() {
    return wordsBox.length;
  }

  // Get words sorted by date (newest first)
  List<Word> getWordsByDate({bool ascending = false}) {
    final words = getAllWords();
    words.sort((a, b) => ascending
        ? a.dateAdded.compareTo(b.dateAdded)
        : b.dateAdded.compareTo(a.dateAdded));
    return words;
  }

  // Search words by text
  List<Word> searchWords(String query) {
    final lowerQuery = query.toLowerCase();
    return wordsBox.values.where((word) {
      return word.word.toLowerCase().contains(lowerQuery) ||
          word.definition.toLowerCase().contains(lowerQuery) ||
          word.translation.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  // Clear all data (for testing or user reset)
  Future<void> clearAllData() async {
    await wordsBox.clear();
  }

  // Close database
  Future<void> close() async {
    await wordsBox.close();
  }
}
