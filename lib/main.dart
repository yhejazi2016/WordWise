import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:memorize_me/models/word_model.dart';
import 'package:memorize_me/services/database_service.dart';
import 'package:memorize_me/services/translation_service.dart';
import 'package:memorize_me/services/tts_service.dart';
import 'package:memorize_me/services/share_service.dart';
import 'package:memorize_me/services/deep_link_service.dart';
import 'package:memorize_me/screens/home_screen.dart';
import 'package:memorize_me/screens/review_screen.dart';
import 'package:memorize_me/screens/lists_screen.dart';
import 'package:memorize_me/screens/profile_screen.dart';
import 'package:memorize_me/widgets/bottom_nav_bar.dart';
import 'package:memorize_me/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize database
  final databaseService = DatabaseService();
  await databaseService.init();

  // Load dark mode preference
  final prefs = await SharedPreferences.getInstance();
  final isDarkMode = prefs.getBool('darkMode') ?? false;

  runApp(WordWiseApp(
    databaseService: databaseService,
    initialDarkMode: isDarkMode,
  ));
}

class WordWiseApp extends StatefulWidget {
  final DatabaseService databaseService;
  final bool initialDarkMode;

  const WordWiseApp({
    super.key,
    required this.databaseService,
    required this.initialDarkMode,
  });

  @override
  State<WordWiseApp> createState() => _WordWiseAppState();
}

class _WordWiseAppState extends State<WordWiseApp> {
  late bool _isDarkMode;

  @override
  void initState() {
    super.initState();
    _isDarkMode = widget.initialDarkMode;
  }

  void _toggleTheme(bool isDark) {
    setState(() {
      _isDarkMode = isDark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WordWise',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: MainScreen(
        databaseService: widget.databaseService,
        onThemeChanged: _toggleTheme,
        isDarkMode: _isDarkMode,
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  final DatabaseService databaseService;
  final Function(bool) onThemeChanged;
  final bool isDarkMode;

  const MainScreen({
    super.key,
    required this.databaseService,
    required this.onThemeChanged,
    required this.isDarkMode,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  late final TranslationService _translationService;
  late final TtsService _ttsService;
  late final ShareService _shareService;
  late final DeepLinkService _deepLinkService;

  @override
  void initState() {
    super.initState();
    _translationService = TranslationService();
    _ttsService = TtsService();
    _shareService = ShareService();
    _deepLinkService = DeepLinkService();

    // Initialize services
    _ttsService.init();
    _initDeepLinking();
  }

  void _initDeepLinking() {
    _deepLinkService.init();
    _deepLinkService.onLinkReceived = (Uri uri) {
      _handleDeepLink(uri);
    };
  }

  void _handleDeepLink(Uri uri) {
    // Parse shared word from deep link
    final sharedWord = _shareService.parseSharedWord(uri.toString());
    
    if (sharedWord != null) {
      // Show dialog to import the word
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Import Shared Word'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Word: ${sharedWord.word}'),
              const SizedBox(height: 8),
              Text('Definition: ${sharedWord.definition}'),
              if (sharedWord.sharedBy != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    'Shared by: ${sharedWord.sharedBy}',
                    style: const TextStyle(fontStyle: FontStyle.italic),
                  ),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                await widget.databaseService.addWord(sharedWord);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Word imported successfully!')),
                  );
                  // Navigate to lists screen
                  setState(() {
                    _currentIndex = 2;
                  });
                }
              },
              child: const Text('Import'),
            ),
          ],
        ),
      );
    }
  }

  @override
  void dispose() {
    _deepLinkService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(
        databaseService: widget.databaseService,
        translationService: _translationService,
        ttsService: _ttsService,
        shareService: _shareService,
      ),
      ReviewScreen(
        databaseService: widget.databaseService,
        ttsService: _ttsService,
        onComplete: () {
          setState(() {
            _currentIndex = 0; // Switch to Home tab
          });
        },
      ),
      ListsScreen(
        databaseService: widget.databaseService,
        ttsService: _ttsService,
      ),
      ProfileScreen(
        databaseService: widget.databaseService,
        onThemeChanged: widget.onThemeChanged,
        isDarkMode: widget.isDarkMode,
      ),
    ];

    return Scaffold(
      body: screens[_currentIndex],
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }
}
