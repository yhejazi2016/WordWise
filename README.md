# WordWise - Bilingual Vocabulary Learning App

A beautiful Flutter mobile application designed to help Arabic speakers learn English and English speakers learn Arabic through an intuitive vocabulary management system.

![WordWise](https://img.shields.io/badge/Flutter-3.0+-blue.svg)
![Platform](https://img.shields.io/badge/platform-Android%20%7C%20iOS-lightgrey.svg)

## Features

### Phase 1 MVP ✓

- **Word Input & Storage**
  - Manual text entry for English and Arabic words
  - Automatic definition fetching from Free Dictionary API
  - Bidirectional English ↔ Arabic translation using MyMemory API
  - Example sentences for context
  - Local storage with Hive database

- **Text-to-Speech**
  - Platform-native pronunciation for both English and Arabic
  - Pronunciation buttons on all word cards
  - Offline functionality

- **Review & Practice Mode**
  - "Blind writing" mode: see definition, type the word
  - Real-time spelling checker with instant feedback
  - Difficulty tracking (Easy, Medium, Hard)
  - Progress indicators

- **Word Management**
  - Search and filter words by language
  - View all saved words organized by date
  - Delete unwanted words
  - Track review statistics

- **Sharing Functionality** 🆕
  - Share words via social media (WhatsApp, Telegram, etc.)
  - Deep linking for app-to-app sharing (wordwise://)
  - Import shared words with attribution
  - "Shared by" labels on imported words

- **Modern UI/UX**
  - Clean, premium design matching mockup aesthetics
  - Soft blue gradient theme
  - Light and dark mode support
  - RTL text support for Arabic
  - Smooth animations and transitions

## Getting Started

### Prerequisites

- Flutter SDK 3.0 or higher
- Dart SDK 3.0 or higher
- Android Studio / Xcode for emulators

### Installation

1. **Clone the repository**
   ```bash
   cd memorize_me
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Generate Hive adapters**
   ```bash
   dart run build_runner build
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/
│   └── word_model.dart       # Word data model with Hive annotations
├── services/
│   ├── database_service.dart # Hive database operations
│   ├── translation_service.dart # API calls for translation/definitions
│   ├── tts_service.dart      # Text-to-speech functionality
│   ├── share_service.dart    # Word sharing via social media
│   └── deep_link_service.dart # Deep link handling
├── screens/
│   ├── home_screen.dart      # Add new words
│   ├── review_screen.dart    # Practice mode
│   ├── lists_screen.dart     # View all words
│   └── profile_screen.dart   # Settings & stats
├── widgets/
│   ├── bottom_nav_bar.dart   # Navigation bar
│   └── word_display_card.dart # Reusable word card
└── theme/
    ├── app_theme.dart        # Theme definitions
    └── colors.dart           # Color palette
```

## APIs Used

- **Free Dictionary API** (dictionaryapi.dev) - English word definitions
- **MyMemory Translation API** - English ↔ Arabic translation
- **Flutter TTS** - Platform-native text-to-speech (offline)

## Deep Linking

The app supports deep linking for sharing words between users:

**URL Scheme**: `wordwise://import?data=<encoded_word_json>`

When a user receives a shared word link and opens it on their device, the app will:
1. Parse the word data from the URL
2. Show a preview dialog
3. Allow the user to import the word with attribution

## Usage Guide

### Adding a New Word

1. Open the app to the Home screen
2. Type a word in English or Arabic
3. The app automatically:
   - Detects the language
   - Fetches the definition
   - Translates to the other language
   - Provides an example sentence
4. Tap "Save Word" to add it to your collection

### Reviewing Words

1. Navigate to the Review tab
2. Words are shown one at a time
3. Read the definition and translation
4. Type the correct word
5. Get instant feedback (correct/incorrect)
6. Mark difficulty level for better learning

### Sharing Words

1. Go to Lists tab
2. Find the word you want to share
3. Tap the share icon
4. Choose how to share (WhatsApp, social media, etc.)
5. Friend receives the word and can import it into their app

## Dark Mode

Toggle dark mode in the Profile screen under Settings. The preference is persisted across app sessions.

## Future Enhancements (Phase 2 & 3)

- Voice input for hands-free word entry
- Gamification (streaks, badges, achievements)
- Advanced review algorithms (spaced repetition)
- Multiple language pair support
- Cloud sync and backup
- Custom word lists and categories
- Audio pronunciation caching

## Contributing

This is a portfolio project. Contributions, issues, and feature requests are welcome!

## License

This project is created for educational purposes.

## Acknowledgments

- Design inspiration from modern language learning apps
- Free Dictionary API for comprehensive definitions
- MyMemory Translation service
- Flutter and Dart communities

---

**Built with ❤️ using Flutter**
