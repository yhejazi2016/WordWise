import 'package:hive/hive.dart';

part 'word_model.g.dart';

@HiveType(typeId: 0)
class Word extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String word;

  @HiveField(2)
  late String language; // 'en' or 'ar'

  @HiveField(3)
  late String definition;

  @HiveField(4)
  late String translation;

  @HiveField(5)
  String? exampleSentence;

  @HiveField(6)
  String difficulty; // 'easy', 'medium', 'hard'

  @HiveField(7)
  late DateTime dateAdded;

  @HiveField(8)
  int reviewCount;

  @HiveField(9)
  String? sharedBy; // Attribution for shared words

  @HiveField(10)
  late DateTime nextReviewDate;

  @HiveField(11)
  int interval; // Interval in days

  @HiveField(12)
  double easeFactor; // SM-2 Ease Factor

  @HiveField(13)
  int repetitions; // Consecutive correct reviews

  Word({
    required this.id,
    required this.word,
    required this.language,
    required this.definition,
    required this.translation,
    this.exampleSentence,
    this.difficulty = 'medium',
    required this.dateAdded,
    this.reviewCount = 0,
    this.sharedBy,
    DateTime? nextReviewDate,
    this.interval = 0,
    this.easeFactor = 2.5,
    this.repetitions = 0,
  }) {
    this.nextReviewDate = nextReviewDate ?? DateTime.now();
  }

  // Convert to JSON for sharing
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'word': word,
      'language': language,
      'definition': definition,
      'translation': translation,
      'exampleSentence': exampleSentence,
      'difficulty': difficulty,
      'dateAdded': dateAdded.toIso8601String(),
      'reviewCount': reviewCount,
      'sharedBy': sharedBy,
      'nextReviewDate': nextReviewDate.toIso8601String(),
      'interval': interval,
      'easeFactor': easeFactor,
      'repetitions': repetitions,
    };
  }

  // Create from JSON (for importing shared words)
  factory Word.fromJson(Map<String, dynamic> json) {
    return Word(
      id: json['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      word: json['word'],
      language: json['language'],
      definition: json['definition'],
      translation: json['translation'],
      exampleSentence: json['exampleSentence'],
      difficulty: json['difficulty'] ?? 'medium',
      dateAdded: json['dateAdded'] != null
          ? DateTime.parse(json['dateAdded'])
          : DateTime.now(),
      reviewCount: json['reviewCount'] ?? 0,
      sharedBy: json['sharedBy'],
      nextReviewDate: json['nextReviewDate'] != null
          ? DateTime.parse(json['nextReviewDate'])
          : null,
      interval: json['interval'] ?? 0,
      easeFactor: (json['easeFactor'] as num?)?.toDouble() ?? 2.5,
      repetitions: json['repetitions'] ?? 0,
    );
  }

  // Create a copy with updated sharedBy attribution
  Word copyWithSharedBy(String sharer) {
    return Word(
      id: DateTime.now().millisecondsSinceEpoch.toString(), // New ID for imported word
      word: word,
      language: language,
      definition: definition,
      translation: translation,
      exampleSentence: exampleSentence,
      difficulty: difficulty,
      dateAdded: DateTime.now(),
      reviewCount: 0,
      sharedBy: sharer,
      // Reset SRS stats for new imported word
      nextReviewDate: DateTime.now(),
      interval: 0,
      easeFactor: 2.5,
      repetitions: 0,
    );
  }
}
