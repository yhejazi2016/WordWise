class SrsService {
  // SM-2 Algorithm Implementation
  // Returns a map with new interval, easeFactor, repetitions, and nextReviewDate

  Map<String, dynamic> calculateNextReview({
    required int currentInterval,
    required double currentEaseFactor,
    required int currentRepetitions,
    required int grade, // 0: Again, 3: Hard, 4: Good, 5: Easy
  }) {
    int nextInterval;
    double nextEaseFactor = currentEaseFactor;
    int nextRepetitions = currentRepetitions;

    if (grade >= 3) {
      // Correct response
      if (currentRepetitions == 0) {
        nextInterval = 1;
      } else if (currentRepetitions == 1) {
        nextInterval = 6;
      } else {
        nextInterval = (currentInterval * currentEaseFactor).round();
      }
      nextRepetitions++;
    } else {
      // Incorrect response (Again)
      nextInterval = 1;
      nextRepetitions = 0;
    }

    // Update Ease Factor
    // EF' = EF + (0.1 - (5 - q) * (0.08 + (5 - q) * 0.02))
    // where q is grade (3-5)
    // We treat grade 0 as failing, so we don't adjust EF usually, or we can drop it.
    // Standard SM-2 adjusts EF only on correct answers >= 3, or all?
    // Let's follow standard: adjust EF on grade >= 3.
    // But typically if failed, we might want to decrease EF?
    // Let's stick to standard formula for grade >= 3
    
    if (grade >= 3) {
      nextEaseFactor = currentEaseFactor + (0.1 - (5 - grade) * (0.08 + (5 - grade) * 0.02));
      if (nextEaseFactor < 1.3) nextEaseFactor = 1.3;
    } else {
      // If failed, we keep EF same or decrease? SM-2 doesn't specify decreasing on fail explicitly in some versions,
      // but usually resets interval. 
      // Let's keep EF same for simplicity.
    }
    
    // Calculate Next Date
    final nextReviewDate = DateTime.now().add(Duration(days: nextInterval));

    return {
      'interval': nextInterval,
      'easeFactor': nextEaseFactor,
      'repetitions': nextRepetitions,
      'nextReviewDate': nextReviewDate,
    };
  }
}
