import 'package:flutter/foundation.dart';
import '../models/note_model.dart';
import '../services/database_service.dart';

class NotesProvider extends ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();
  
  List<NoteModel> _notes = [];
  List<NoteModel> _filteredNotes = [];
  String _searchQuery = '';
  String? _selectedCategory;
  String? _selectedTag;
  bool _isLoading = false;

  List<NoteModel> get notes => _filteredNotes;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  String? get selectedCategory => _selectedCategory;
  String? get selectedTag => _selectedTag;

  // Load all notes
  Future<void> loadNotes() async {
    _isLoading = true;
    notifyListeners();

    try {
      _notes = await _databaseService.getAllNotes();
      _applyFilters();
    } catch (e) {
      debugPrint('Error loading notes: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Create a new note
  Future<int?> createNote(NoteModel note) async {
    try {
      final id = await _databaseService.createNote(note);
      await loadNotes();
      return id;
    } catch (e) {
      debugPrint('Error creating note: $e');
      return null;
    }
  }

  // Update a note
  Future<bool> updateNote(NoteModel note) async {
    try {
      await _databaseService.updateNote(note);
      await loadNotes();
      return true;
    } catch (e) {
      debugPrint('Error updating note: $e');
      return false;
    }
  }

  // Delete a note
  Future<bool> deleteNote(int id) async {
    try {
      await _databaseService.deleteNote(id);
      await loadNotes();
      return true;
    } catch (e) {
      debugPrint('Error deleting note: $e');
      return false;
    }
  }

  // Search notes
  void searchNotes(String query) {
    _searchQuery = query;
    _applyFilters();
    notifyListeners();
  }

  // Filter by category
  void filterByCategory(String? category) {
    _selectedCategory = category;
    _applyFilters();
    notifyListeners();
  }

  // Filter by tag
  void filterByTag(String? tag) {
    _selectedTag = tag;
    _applyFilters();
    notifyListeners();
  }

  // Clear all filters
  void clearFilters() {
    _searchQuery = '';
    _selectedCategory = null;
    _selectedTag = null;
    _applyFilters();
    notifyListeners();
  }

  // Apply all active filters
  void _applyFilters() {
    _filteredNotes = _notes;

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      _filteredNotes = _filteredNotes.where((note) {
        final titleMatch = note.title.toLowerCase().contains(_searchQuery.toLowerCase());
        final contentMatch = note.getPlainText().toLowerCase().contains(_searchQuery.toLowerCase());
        return titleMatch || contentMatch;
      }).toList();
    }

    // Apply category filter
    if (_selectedCategory != null && _selectedCategory!.isNotEmpty) {
      _filteredNotes = _filteredNotes.where((note) {
        return note.category == _selectedCategory;
      }).toList();
    }

    // Apply tag filter
    if (_selectedTag != null && _selectedTag!.isNotEmpty) {
      _filteredNotes = _filteredNotes.where((note) {
        return note.tags.contains(_selectedTag);
      }).toList();
    }
  }

  // Get all unique tags from all notes
  List<String> getAllTags() {
    final tags = <String>{};
    for (var note in _notes) {
      tags.addAll(note.tags);
    }
    return tags.toList()..sort();
  }

  // Get note by ID
  NoteModel? getNoteById(int id) {
    try {
      return _notes.firstWhere((note) => note.id == id);
    } catch (e) {
      return null;
    }
  }

  // Pin/unpin note
  Future<bool> togglePin(int id, bool pin) async {
    try {
      await _databaseService.togglePin(id, pin);
      await loadNotes();
      return true;
    } catch (e) {
      debugPrint('Error toggling pin: $e');
      return false;
    }
  }

  // Favorite/unfavorite note
  Future<bool> toggleFavorite(int id, bool favorite) async {
    try {
      await _databaseService.toggleFavorite(id, favorite);
      await loadNotes();
      return true;
    } catch (e) {
      debugPrint('Error toggling favorite: $e');
      return false;
    }
  }

  // Archive/unarchive note
  Future<bool> toggleArchive(int id, bool archive) async {
    try {
      await _databaseService.toggleArchive(id, archive);
      await loadNotes();
      return true;
    } catch (e) {
      debugPrint('Error toggling archive: $e');
      return false;
    }
  }

  // Get statistics
  Map<String, dynamic> getStatistics() {
    final totalNotes = _notes.length;
    final categoryCounts = <String, int>{};
    final tagCounts = <String, int>{};
    final pinnedCount = _notes.where((n) => n.isPinned).length;
    final favoriteCount = _notes.where((n) => n.isFavorite).length;
    final archivedCount = _notes.where((n) => n.isArchived).length;

    for (var note in _notes) {
      categoryCounts[note.category] = (categoryCounts[note.category] ?? 0) + 1;
      for (var tag in note.tags) {
        tagCounts[tag] = (tagCounts[tag] ?? 0) + 1;
      }
    }

    // Calculate total words
    int totalWords = 0;
    for (var note in _notes) {
      final text = note.getPlainText();
      totalWords += text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
    }

    return {
      'totalNotes': totalNotes,
      'categoryCounts': categoryCounts,
      'tagCounts': tagCounts,
      'pinnedCount': pinnedCount,
      'favoriteCount': favoriteCount,
      'archivedCount': archivedCount,
      'totalWords': totalWords,
    };
  }
}

