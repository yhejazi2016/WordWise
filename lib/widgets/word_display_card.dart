import 'package:flutter/material.dart';
import 'package:memorize_me/models/word_model.dart';
import 'package:memorize_me/services/tts_service.dart';
import 'package:memorize_me/services/share_service.dart';
import 'package:memorize_me/theme/colors.dart';

class WordDisplayCard extends StatelessWidget {
  final Word word;
  final TtsService ttsService;
  final ShareService shareService;
  final String? userDisplayName;

  const WordDisplayCard({
    super.key,
    required this.word,
    required this.ttsService,
    required this.shareService,
    this.userDisplayName,
  });

  @override
  Widget build(BuildContext context) {
    final isEnglish = word.language == 'en';
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Language label and share button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isEnglish ? 'English' : 'Arabic',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.primaryBlue,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                IconButton(
                  icon: const Icon(Icons.share, size: 20),
                  onPressed: () => _showShareDialog(context),
                  tooltip: 'Share word',
                ),
              ],
            ),
            const SizedBox(height: 8),
            
            // Word
            Text(
              word.word,
              style: Theme.of(context).textTheme.displayMedium,
              textDirection: isEnglish ? TextDirection.ltr : TextDirection.rtl,
            ),
            const SizedBox(height: 12),
            
            // Definition/Translation
            Text(
              isEnglish ? word.definition : word.translation,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.textSecondary,
                  ),
              textDirection: isEnglish ? TextDirection.ltr : TextDirection.rtl,
            ),
            const SizedBox(height: 12),
            
            // Pronunciation button
            Align(
              alignment: isEnglish ? Alignment.centerLeft : Alignment.centerRight,
              child: IconButton(
                icon: const Icon(Icons.volume_up, color: AppColors.primaryBlue),
                onPressed: () => _speak(),
                tooltip: 'Pronounce',
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _speak() {
    ttsService.speak(word.word, language: word.language);
  }

  void _showShareDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Share Word'),
        content: const Text('Share this word with friends via social media or directly with WordWise users!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              shareService.shareWord(word, sharedByName: userDisplayName);
            },
            child: const Text('Share'),
          ),
        ],
      ),
    );
  }
}
