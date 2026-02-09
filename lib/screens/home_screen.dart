import 'package:flutter/material.dart';
import 'package:memorize_me/models/word_model.dart';
import 'package:memorize_me/services/database_service.dart';
import 'package:memorize_me/services/translation_service.dart';
import 'package:memorize_me/services/tts_service.dart';
import 'package:memorize_me/services/share_service.dart';
import 'package:memorize_me/theme/colors.dart';

class HomeScreen extends StatefulWidget {
  final DatabaseService databaseService;
  final TranslationService translationService;
  final TtsService ttsService;
  final ShareService shareService;

  const HomeScreen({
    super.key,
    required this.databaseService,
    required this.translationService,
    required this.ttsService,
    required this.shareService,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _wordController = TextEditingController();
  bool _isLoading = false;
  Word? _currentWord;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _wordController.dispose();
    super.dispose();
  }

  Future<void> _fetchWordData() async {
    final inputWord = _wordController.text.trim();
    if (inputWord.isEmpty) {
        _showSnackBar('Please enter a word');
        return;
    }

    setState(() {
      _isLoading = true;
      _currentWord = null;
    });

    try {
      final data = await widget.translationService.fetchWordData(inputWord);
      setState(() {
        _currentWord = Word(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          word: data['word'],
          language: data['language'],
          definition: data['definition'] ?? 'No definition',
          translation: data['translation'] ?? 'No translation',
          exampleSentence: data['example'],
          dateAdded: DateTime.now(),
        );
      });
    } catch (e) {
      _showSnackBar('Network error. Please check your connection.');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                const SizedBox(height: 20),
                Text('WordWise', style: Theme.of(context).textTheme.displayMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
                const SizedBox(height: 30),
                
                // Simple Search Input
                Container(
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                  child: TextField(
                    controller: _wordController,
                    decoration: InputDecoration(
                      hintText: 'Type a word to search...',
                      prefixIcon: const Icon(Icons.search, color: AppColors.primaryBlue),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
                    ),
                    onSubmitted: (_) => _fetchWordData(),
                  ),
                ),
                
                const SizedBox(height: 20),
                if (_isLoading) const CircularProgressIndicator(color: Colors.white)
                else if (_currentWord != null) _buildResultCard(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResultCard() {
    final bool isInputEnglish = _currentWord!.language == 'en';
    final String englishWord = isInputEnglish ? _currentWord!.word : _currentWord!.translation;
    final String arabicWord = isInputEnglish ? _currentWord!.translation : _currentWord!.word;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: Text(englishWord, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold))),
                IconButton(
                  icon: const Icon(Icons.volume_up, color: AppColors.primaryBlue),
                  onPressed: () => widget.ttsService.speak(englishWord, language: 'en'),
                ),
              ],
            ),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    arabicWord, 
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    textDirection: TextDirection.rtl,
                  )
                ),
                IconButton(
                  icon: const Icon(Icons.volume_up, color: AppColors.primaryBlue),
                  onPressed: () => widget.ttsService.speak(arabicWord, language: 'ar'),
                ),
              ],
            ),
            const Divider(height: 30),
            Text(_currentWord!.definition, textAlign: TextAlign.center, style: const TextStyle(fontStyle: FontStyle.italic)),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('Save to List'),
                onPressed: () {
                  widget.databaseService.addWord(_currentWord!);
                  _showSnackBar('Word saved!');
                  setState(() {
                     _currentWord = null;
                     _wordController.clear();
                  });
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}
