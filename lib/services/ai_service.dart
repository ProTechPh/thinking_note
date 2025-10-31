import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AIService {
  static const String _apiUrl = 'https://openrouter.ai/api/v1/chat/completions';
  static const String _model = 'z-ai/glm-4.5-air:free';
  
  // Get API key from environment variables
  String get _apiKey {
    final apiKey = dotenv.env['OPENROUTER_API_KEY'];
    if (apiKey == null || apiKey.isEmpty) {
      throw Exception('OPENROUTER_API_KEY is not set in .env file');
    }
    return apiKey;
  }

  // General chat with AI
  Future<String> chatWithAI(String message, {List<Map<String, String>>? conversationHistory}) async {
    try {
      final messages = conversationHistory ?? [];
      messages.add({
        'role': 'user',
        'content': message,
      });

      final response = await http.post(
        Uri.parse(_apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          'model': _model,
          'messages': messages,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'] ?? 'No response';
      } else {
        throw Exception('Failed to get AI response: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error communicating with AI: $e');
    }
  }

  // Enhance selected text
  Future<String> enhanceText(String text) async {
    try {
      final response = await http.post(
        Uri.parse(_apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          'model': _model,
          'messages': [
            {
              'role': 'system',
              'content': 'You are a helpful writing assistant. Improve the given text by making it clearer, more concise, and more professional while maintaining the original meaning. Return only the improved text without any explanations.',
            },
            {
              'role': 'user',
              'content': text,
            },
          ],
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'] ?? text;
      } else {
        throw Exception('Failed to enhance text: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error enhancing text: $e');
    }
  }

  // Summarize note content
  Future<String> summarizeNote(String content) async {
    try {
      final response = await http.post(
        Uri.parse(_apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          'model': _model,
          'messages': [
            {
              'role': 'system',
              'content': 'You are a helpful assistant that creates concise summaries. Summarize the given text in 2-3 sentences, capturing the main points.',
            },
            {
              'role': 'user',
              'content': content,
            },
          ],
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'] ?? 'Unable to summarize';
      } else {
        throw Exception('Failed to summarize: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error summarizing note: $e');
    }
  }

  // Auto-complete text based on context
  Future<String> autoComplete(String currentText) async {
    try {
      final response = await http.post(
        Uri.parse(_apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          'model': _model,
          'messages': [
            {
              'role': 'system',
              'content': 'You are a helpful writing assistant. Complete the given text naturally. Provide only the completion, not the original text. Keep it brief (1-2 sentences).',
            },
            {
              'role': 'user',
              'content': currentText,
            },
          ],
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'] ?? '';
      } else {
        throw Exception('Failed to auto-complete: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error auto-completing: $e');
    }
  }

  // Get suggestions for note organization
  Future<Map<String, dynamic>> getSuggestions(String noteContent) async {
    try {
      final response = await http.post(
        Uri.parse(_apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          'model': _model,
          'messages': [
            {
              'role': 'system',
              'content': 'You are a helpful assistant. Analyze the note and suggest: 1) A suitable category (General, Personal, Work, Ideas, Todo, or Important), 2) 3-5 relevant tags. Respond in this exact format:\nCategory: [category]\nTags: tag1, tag2, tag3',
            },
            {
              'role': 'user',
              'content': noteContent,
            },
          ],
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final suggestion = data['choices'][0]['message']['content'] ?? '';
        
        // Parse the suggestion
        final lines = suggestion.split('\n');
        String category = 'General';
        List<String> tags = [];

        for (var line in lines) {
          if (line.startsWith('Category:')) {
            category = line.replaceFirst('Category:', '').trim();
          } else if (line.startsWith('Tags:')) {
            final tagString = line.replaceFirst('Tags:', '').trim();
            tags = tagString.split(',').map((t) => t.trim()).toList();
          }
        }

        return {
          'category': category,
          'tags': tags,
        };
      } else {
        throw Exception('Failed to get suggestions: ${response.statusCode}');
      }
    } catch (e) {
      return {
        'category': 'General',
        'tags': <String>[],
      };
    }
  }
}

