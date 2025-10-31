import 'dart:convert';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../models/note_model.dart';

class ExportService {
  // Export note to markdown
  Future<String> exportToMarkdown(NoteModel note) async {
    final buffer = StringBuffer();
    buffer.writeln('# ${note.title}');
    buffer.writeln();
    buffer.writeln('**Category:** ${note.category}');
    if (note.tags.isNotEmpty) {
      buffer.writeln('**Tags:** ${note.tags.join(", ")}');
    }
    buffer.writeln('**Created:** ${note.createdAt.toString()}');
    buffer.writeln('**Updated:** ${note.updatedAt.toString()}');
    buffer.writeln();
    buffer.writeln('---');
    buffer.writeln();
    
    // Convert Quill delta to markdown (simplified)
    final plainText = note.getPlainText();
    buffer.writeln(plainText);
    
    return buffer.toString();
  }

  // Export note to plain text
  String exportToText(NoteModel note) {
    final buffer = StringBuffer();
    buffer.writeln(note.title);
    buffer.writeln('=' * note.title.length);
    buffer.writeln();
    buffer.writeln('Category: ${note.category}');
    if (note.tags.isNotEmpty) {
      buffer.writeln('Tags: ${note.tags.join(", ")}');
    }
    buffer.writeln('Created: ${note.createdAt.toString()}');
    buffer.writeln('Updated: ${note.updatedAt.toString()}');
    buffer.writeln();
    buffer.writeln('-' * 40);
    buffer.writeln();
    buffer.writeln(note.getPlainText());
    
    return buffer.toString();
  }

  // Share note
  Future<void> shareNote(NoteModel note, {String format = 'markdown'}) async {
    String content;
    
    if (format == 'markdown') {
      content = await exportToMarkdown(note);
    } else {
      content = exportToText(note);
    }
    
    await Share.share(content, subject: note.title);
  }

  // Export all notes as JSON backup
  Future<String> exportAllNotesAsJson(List<NoteModel> notes) async {
    final notesJson = notes.map((note) => {
      'id': note.id,
      'title': note.title,
      'content': note.content,
      'category': note.category,
      'tags': note.tags,
      'created_at': note.createdAt.toIso8601String(),
      'updated_at': note.updatedAt.toIso8601String(),
      'is_pinned': note.isPinned,
      'is_favorite': note.isFavorite,
      'is_archived': note.isArchived,
    }).toList();
    
    return jsonEncode({
      'version': '1.0.0',
      'exported_at': DateTime.now().toIso8601String(),
      'notes': notesJson,
    });
  }

  // Save backup to file
  Future<File> saveBackupToFile(List<NoteModel> notes) async {
    final jsonContent = await exportAllNotesAsJson(notes);
    final directory = await getApplicationDocumentsDirectory();
    final fileName = 'thinking_note_backup_${DateTime.now().millisecondsSinceEpoch}.json';
    final file = File('${directory.path}/$fileName');
    await file.writeAsString(jsonContent);
    return file;
  }

  // Share backup
  Future<void> shareBackup(List<NoteModel> notes) async {
    final file = await saveBackupToFile(notes);
    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'Thinking Note Backup',
    );
  }
}
