# Thinking Note 🧠📝

An intelligent note-taking app powered by AI, built with Flutter.

## Features

### 📱 Core Note-Taking
- **Rich Text Editor**: Full-featured text editing with formatting options (bold, italic, underline, headers)
- **Categories**: Organize notes with color-coded categories (General, Personal, Work, Ideas, Todo, Important)
- **Tags**: Add multiple tags to notes for easy filtering and organization
- **Search**: Quick search across note titles and content
- **Local Storage**: All notes stored locally using SQLite for offline access

### 🤖 AI-Powered Features
- **AI Chat Assistant**: Context-aware AI assistant that can discuss your notes
- **Text Enhancement**: Improve selected text with AI suggestions
- **Auto-Summarization**: Generate concise summaries of your notes
- **Smart Suggestions**: Get AI-powered category and tag recommendations
- **Auto-Complete**: AI-assisted text completion (context-aware)

### 🎨 Modern UI/UX
- Material 3 design
- Color-coded categories with intuitive icons
- Swipe to delete notes
- Pull to refresh
- Smooth animations and transitions
- Responsive layout

## Screenshots

(App screenshots would go here)

## Getting Started

### Prerequisites
- Flutter SDK (3.9.2 or higher)
- Dart SDK
- Android Studio / VS Code with Flutter extensions
- An OpenRouter API key (already configured in the app)

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd thinking_note
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the app:
```bash
flutter run
```

### Building for Production

**Android:**
```bash
flutter build apk --release
```

**iOS:**
```bash
flutter build ios --release
```

**Windows:**
```bash
flutter build windows --release
```

## AI Integration

This app uses the OpenRouter API with the `z-ai/glm-4.5-air:free` model for AI features. The API key is already configured, but you can update it in `lib/services/ai_service.dart` if needed.

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/                   # Data models
│   ├── note_model.dart      # Note entity
│   └── category_model.dart  # Category definitions
├── services/                 # Business logic
│   ├── database_service.dart # SQLite operations
│   └── ai_service.dart      # OpenRouter API integration
├── providers/                # State management
│   ├── notes_provider.dart  # Notes state
│   └── ai_provider.dart     # AI interactions state
├── screens/                  # UI screens
│   ├── home_screen.dart     # Notes list view
│   └── note_editor_screen.dart # Note editing view
└── widgets/                  # Reusable components
    ├── note_card.dart       # Note list item
    ├── ai_chat_dialog.dart  # AI chat interface
    └── category_filter.dart # Category filter chips
```

## Dependencies

- **flutter_quill**: Rich text editor
- **sqflite**: Local SQLite database
- **provider**: State management
- **http**: API requests
- **intl**: Date/time formatting
- **path_provider**: File system access
- **shared_preferences**: Settings storage

## How to Use

### Creating a Note
1. Tap the "New Note" floating action button
2. Enter a title and start writing
3. Use the rich text toolbar for formatting
4. Select a category from the dropdown
5. Add tags by typing and pressing Enter
6. Tap the save icon to save your note

### Using AI Features

**AI Chat:**
- Tap the chat floating action button in the editor
- Ask questions about your note or get writing suggestions
- The AI has context of your current note

**Text Enhancement:**
- Select any text in your note
- Tap the "Enhance" button in the AI toolbar
- The AI will improve the selected text

**Summarization:**
- Tap the "Summarize" button with content in your note
- View the AI-generated summary
- Optionally insert it at the top of your note

**Smart Suggestions:**
- Tap the magic wand icon in the app bar
- Get AI suggestions for category and tags
- Apply them with one tap

### Organizing Notes
- Use the category filter chips at the top of the home screen
- Search using the search icon
- Filter by categories: General, Personal, Work, Ideas, Todo, Important
- Swipe left on a note to delete it

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Acknowledgments

- OpenRouter for AI API access
- Flutter and the Flutter community
- flutter_quill for the rich text editor
- All open-source contributors

## Support

For issues, questions, or suggestions, please open an issue on GitHub.

---

Built with ❤️ using Flutter and AI

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
