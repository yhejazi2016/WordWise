import 'package:flutter/material.dart';
import 'package:memorize_me/models/word_model.dart';
import 'package:memorize_me/services/database_service.dart';
import 'package:memorize_me/services/tts_service.dart';
import 'package:memorize_me/services/srs_service.dart';
import 'package:memorize_me/theme/colors.dart';

class ReviewScreen extends StatefulWidget {
  final DatabaseService databaseService;
  final TtsService ttsService;
  final VoidCallback? onComplete;

  const ReviewScreen({
    super.key,
    required this.databaseService,
    required this.ttsService,
    this.onComplete,
  });

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  List<Word> _words = [];
  int _currentIndex = 0;
  bool _showAnswer = false;
  bool? _isCorrect;
  final TextEditingController _answerController = TextEditingController();
  final SrsService _srsService = SrsService();
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _loadWords();
  }

  @override
  void dispose() {
    _answerController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _loadWords() {
    final allWords = widget.databaseService.getAllWords();
    setState(() {
      _words = List.from(allWords);
      _words.shuffle();
    });
  }

  String _getMaskedExample(String example, String word) {
    if (example.isEmpty) return "";
    final regExp = RegExp(RegExp.escape(word), caseSensitive: false);
    return example.replaceAll(regExp, "____");
  }

  void _checkAnswer() {
    if (_answerController.text.isEmpty) return;

    final currentWord = _words[_currentIndex];
    final userInput = _answerController.text.trim().toLowerCase();
    final correctWord = currentWord.word.trim().toLowerCase();

    setState(() {
      _showAnswer = true;
      _isCorrect = userInput == correctWord;
    });
    
    widget.ttsService.speak(currentWord.word, language: currentWord.language);
  }

  void _processReview(int grade) {
    if (_currentIndex >= _words.length) return;

    final currentWord = _words[_currentIndex];
    
    final srsData = _srsService.calculateNextReview(
      currentInterval: currentWord.interval,
      currentEaseFactor: currentWord.easeFactor,
      currentRepetitions: currentWord.repetitions,
      grade: grade,
    );

    currentWord.interval = srsData['interval'];
    currentWord.easeFactor = srsData['easeFactor'];
    currentWord.repetitions = srsData['repetitions'];
    currentWord.nextReviewDate = srsData['nextReviewDate'];
    currentWord.reviewCount++;
    currentWord.save();

    setState(() {
      _currentIndex++;
      _answerController.clear();
      _showAnswer = false;
      _isCorrect = null;
    });
    
    if (_currentIndex < _words.length) {
      Future.delayed(const Duration(milliseconds: 100), () {
        _focusNode.requestFocus();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    if (_words.isEmpty) {
      return _buildEmptyState('No words yet!', 'Add some words in the Home tab to start reviewing.', Icons.info_outline, Colors.blue);
    }

    if (_currentIndex >= _words.length) {
      return _buildEmptyState('Session Complete!', 'You reviewed all ${_words.length} words.', Icons.emoji_events, Colors.amber);
    }

    final currentWord = _words[_currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text('Review (${_currentIndex + 1}/${_words.length})'),
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LinearProgressIndicator(
                value: (_currentIndex + 1) / _words.length,
                backgroundColor: isDark ? Colors.grey[800] : Colors.grey[200],
                color: AppColors.primaryBlue,
              ),
              const SizedBox(height: 25),
              
              Text(
                'WHAT IS THIS WORD?',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: AppColors.primaryBlue, 
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.bold
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 15),
              
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      // Translation Clue
                      Text(
                        currentWord.translation,
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                        textDirection: currentWord.language == 'en' ? TextDirection.rtl : TextDirection.ltr,
                      ),
                      const Divider(height: 30),
                      
                      // Definition
                      Text(
                        currentWord.definition,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontStyle: FontStyle.italic,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      
                      // Example Sentence Clue (Cloze)
                      if (currentWord.exampleSentence != null && currentWord.exampleSentence!.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isDark ? Colors.blue.withOpacity(0.15) : Colors.blue.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.blue.withOpacity(0.2))
                          ),
                          child: Text(
                            _getMaskedExample(currentWord.exampleSentence!, currentWord.word),
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: isDark ? Colors.white70 : Colors.black54,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                      
                      const SizedBox(height: 30),
                      
                      if (!_showAnswer)
                        TextField(
                          controller: _answerController,
                          focusNode: _focusNode,
                          autofocus: true,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Type the word...',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            filled: true,
                            fillColor: isDark ? Colors.grey[900] : Colors.grey[50],
                          ),
                          onSubmitted: (_) => _checkAnswer(),
                          textInputAction: TextInputAction.done,
                        )
                      else
                        _buildAnswerFeedback(currentWord),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 30),

              if (!_showAnswer)
                ElevatedButton(
                  onPressed: _checkAnswer,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.all(18),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Check Answer', style: TextStyle(fontSize: 18)),
                )
              else
                Column(
                  children: [
                    Text(
                      'Rate your recall difficulty:',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 15),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildGradeButton('Again', Colors.red, 0),
                        _buildGradeButton('Hard', Colors.orange, 3),
                        _buildGradeButton('Good', Colors.blue, 4),
                        _buildGradeButton('Easy', Colors.green, 5),
                      ],
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnswerFeedback(Word word) {
    final bool correct = _isCorrect ?? false;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(correct ? Icons.check_circle : Icons.cancel, color: correct ? Colors.green : Colors.red),
            const SizedBox(width: 8),
            Text(
              correct ? 'Correct!' : 'Incorrect',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: correct ? Colors.green : Colors.red),
            ),
          ],
        ),
        const SizedBox(height: 15),
        Text(
          word.word,
          style: Theme.of(context).textTheme.displaySmall?.copyWith(
            color: AppColors.primaryBlue,
            fontWeight: FontWeight.bold,
          ),
        ),
        IconButton(
          icon: const Icon(Icons.volume_up, size: 32, color: AppColors.primaryBlue),
          onPressed: () => widget.ttsService.speak(word.word, language: word.language),
        ),
      ],
    );
  }

  Widget _buildEmptyState(String title, String subtitle, IconData icon, Color color) {
    return Scaffold(
      appBar: AppBar(title: const Text('Review')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 80, color: color),
            const SizedBox(height: 20),
            Text(title, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 10),
            Text(subtitle, style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 30),
            if (widget.onComplete != null)
              ElevatedButton(
                onPressed: widget.onComplete,
                child: const Text('Back to Home'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildGradeButton(String label, Color color, int grade) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4.0),
        child: ElevatedButton(
          onPressed: () => _processReview(grade),
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            padding: const EdgeInsets.symmetric(vertical: 16),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
        ),
      ),
    );
  }
}
