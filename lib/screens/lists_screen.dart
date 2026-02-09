import 'package:flutter/material.dart';
import 'package:memorize_me/models/word_model.dart';
import 'package:memorize_me/services/database_service.dart';
import 'package:memorize_me/services/tts_service.dart';
import 'package:memorize_me/theme/colors.dart';

class ListsScreen extends StatefulWidget {
  final DatabaseService databaseService;
  final TtsService ttsService;

  const ListsScreen({
    super.key,
    required this.databaseService,
    required this.ttsService,
  });

  @override
  State<ListsScreen> createState() => _ListsScreenState();
}

class _ListsScreenState extends State<ListsScreen> {
  List<Word> _words = [];
  String _filterType = 'all'; // 'all', 'en', 'ar', 'shared'
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadWords();
  }

  void _loadWords() {
    setState(() {
      switch (_filterType) {
        case 'en':
          _words = widget.databaseService.getWordsByLanguage('en');
          break;
        case 'ar':
          _words = widget.databaseService.getWordsByLanguage('ar');
          break;
        case 'shared':
          _words = widget.databaseService.getSharedWords();
          break;
        default:
          _words = widget.databaseService.getWordsByDate();
      }
    });
  }

  void _searchWords(String query) {
    if (query.isEmpty) {
      _loadWords();
      return;
    }

    setState(() {
      _words = widget.databaseService.searchWords(query);
    });
  }

  void _deleteWord(Word word) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Word'),
        content: Text('Are you sure you want to delete "${word.word}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await widget.databaseService.deleteWord(word.id);
      _loadWords();
      
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Word deleted')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Words'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Search words...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: _searchWords,
            ),
          ),
          
          // Stats
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                _buildStatChip('Total: ${_words.length}'),
                const SizedBox(width: 10),
                if (_filterType != 'all')
                  Chip(
                    label: Text(_getFilterLabel()),
                    onDeleted: () {
                      setState(() {
                        _filterType = 'all';
                        _loadWords();
                      });
                    },
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          
          // Word list
          Expanded(
            child: _words.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.library_books, size: 60, color: AppColors.textSecondary),
                        const SizedBox(height: 10),
                        Text(
                          'No words found',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: _words.length,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemBuilder: (context, index) {
                      final word = _words[index];
                      return _buildWordCard(word);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip(String label) {
    return Chip(
      label: Text(label),
      backgroundColor: AppColors.primaryBlue.withOpacity(0.1),
      labelStyle: const TextStyle(color: AppColors.primaryBlue),
    );
  }

  String _getFilterLabel() {
    switch (_filterType) {
      case 'en':
        return 'English Only';
      case 'ar':
        return 'Arabic Only';
      case 'shared':
        return 'Shared Words';
      default:
        return 'All Words';
    }
  }

  Widget _buildWordCard(Word word) {
    final difficultyColor = word.difficulty == 'easy'
        ? AppColors.difficultyEasy
        : word.difficulty == 'hard'
            ? AppColors.difficultyHard
            : AppColors.difficultyMedium;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        title: Row(
          children: [
            Expanded(
              child: Text(
                word.word,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            // Difficulty indicator
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: difficultyColor,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(word.definition, maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    word.language == 'en' ? '🇬🇧 English' : '🇸🇦 Arabic',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
                const SizedBox(width: 8),
                if (word.sharedBy != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.accentGreen.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'Shared by ${word.sharedBy}',
                      style: const TextStyle(fontSize: 12, color: AppColors.accentGreen),
                    ),
                  ),
              ],
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.volume_up, color: AppColors.primaryBlue),
              onPressed: () {
                widget.ttsService.speak(word.word, language: word.language);
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: AppColors.error),
              onPressed: () => _deleteWord(word),
            ),
          ],
        ),
      ),
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter Words'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('All Words'),
              leading: Radio<String>(
                value: 'all',
                groupValue: _filterType,
                onChanged: (value) {
                  setState(() => _filterType = value!);
                  Navigator.pop(context);
                  _loadWords();
                },
              ),
            ),
            ListTile(
              title: const Text('English Only'),
              leading: Radio<String>(
                value: 'en',
                groupValue: _filterType,
                onChanged: (value) {
                  setState(() => _filterType = value!);
                  Navigator.pop(context);
                  _loadWords();
                },
              ),
            ),
            ListTile(
              title: const Text('Arabic Only'),
              leading: Radio<String>(
                value: 'ar',
                groupValue: _filterType,
                onChanged: (value) {
                  setState(() => _filterType = value!);
                  Navigator.pop(context);
                  _loadWords();
                },
              ),
            ),
            ListTile(
              title: const Text('Shared Words'),
              leading: Radio<String>(
                value: 'shared',
                groupValue: _filterType,
                onChanged: (value) {
                  setState(() => _filterType = value!);
                  Navigator.pop(context);
                  _loadWords();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
