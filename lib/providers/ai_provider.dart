import 'package:flutter/foundation.dart';
import '../services/ai_service.dart';

class AIProvider extends ChangeNotifier {
  final AIService _aiService = AIService();
  
  bool _isLoading = false;
  String? _error;
  final List<ChatMessage> _chatHistory = [];

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<ChatMessage> get chatHistory => _chatHistory;

  // Chat with AI
  Future<String?> chat(String message, {String? context}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Add user message to history
      _chatHistory.add(ChatMessage(
        role: 'user',
        content: message,
        timestamp: DateTime.now(),
      ));

      // Prepare conversation history with context
      final conversationHistory = <Map<String, String>>[];
      
      // Add context if provided
      if (context != null && context.isNotEmpty) {
        conversationHistory.add({
          'role': 'system',
          'content': 'You are a helpful AI assistant integrated into a note-taking app called "Thinking Note". Here is the current note context:\n\n$context',
        });
      }

      // Add chat history
      for (var msg in _chatHistory) {
        conversationHistory.add({
          'role': msg.role,
          'content': msg.content,
        });
      }

      final response = await _aiService.chatWithAI(message, conversationHistory: conversationHistory);

      // Add AI response to history
      _chatHistory.add(ChatMessage(
        role: 'assistant',
        content: response,
        timestamp: DateTime.now(),
      ));

      return response;
    } catch (e) {
      _error = e.toString();
      debugPrint('Error in chat: $e');
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Enhance text
  Future<String?> enhanceText(String text) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final enhanced = await _aiService.enhanceText(text);
      return enhanced;
    } catch (e) {
      _error = e.toString();
      debugPrint('Error enhancing text: $e');
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Summarize note
  Future<String?> summarizeNote(String content) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final summary = await _aiService.summarizeNote(content);
      return summary;
    } catch (e) {
      _error = e.toString();
      debugPrint('Error summarizing note: $e');
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Auto-complete text
  Future<String?> autoComplete(String currentText) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final completion = await _aiService.autoComplete(currentText);
      return completion;
    } catch (e) {
      _error = e.toString();
      debugPrint('Error auto-completing: $e');
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get category and tag suggestions
  Future<Map<String, dynamic>?> getSuggestions(String noteContent) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final suggestions = await _aiService.getSuggestions(noteContent);
      return suggestions;
    } catch (e) {
      _error = e.toString();
      debugPrint('Error getting suggestions: $e');
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Clear chat history
  void clearChatHistory() {
    _chatHistory.clear();
    _error = null;
    notifyListeners();
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}

// Chat message model
class ChatMessage {
  final String role; // 'user' or 'assistant'
  final String content;
  final DateTime timestamp;

  ChatMessage({
    required this.role,
    required this.content,
    required this.timestamp,
  });
}

