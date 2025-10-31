import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/notes_provider.dart';
import '../widgets/note_card.dart';
import '../widgets/category_filter.dart';
import '../widgets/skeleton_loader.dart';
import 'note_editor_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _showSearch = false;

  @override
  void initState() {
    super.initState();
    // Load notes when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotesProvider>().loadNotes();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _navigateToEditor({int? noteId}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NoteEditorScreen(noteId: noteId),
      ),
    );

    // Reload notes when returning from editor
    if (result == true) {
      if (mounted) {
        context.read<NotesProvider>().loadNotes();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white,
                Colors.purple.shade50.withValues(alpha: 0.3),
              ],
            ),
          ),
        ),
        title: _showSearch
            ? AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: TextField(
                  key: const ValueKey('search'),
                  controller: _searchController,
                  autofocus: true,
                  style: theme.textTheme.titleMedium,
                  decoration: InputDecoration(
                    hintText: 'Search notes...',
                    hintStyle: TextStyle(color: Colors.grey.shade400),
                    border: InputBorder.none,
                    filled: false,
                    contentPadding: EdgeInsets.zero,
                  ),
                  onChanged: (value) {
                    context.read<NotesProvider>().searchNotes(value);
                  },
                ),
              )
            : AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Text(
                  'Thinking Note',
                  key: const ValueKey('title'),
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF111827),
                  ),
                ),
              ),
        actions: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            transitionBuilder: (child, animation) {
              return ScaleTransition(scale: animation, child: child);
            },
            child: IconButton(
              key: ValueKey(_showSearch),
              icon: Icon(_showSearch ? Icons.close : Icons.search),
              tooltip: _showSearch ? 'Close search' : 'Search',
              onPressed: () {
                setState(() {
                  if (_showSearch) {
                    _searchController.clear();
                    context.read<NotesProvider>().searchNotes('');
                  }
                  _showSearch = !_showSearch;
                });
              },
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            onSelected: (value) async {
              if (value == 'clear_filters') {
                context.read<NotesProvider>().clearFilters();
                _searchController.clear();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Filters cleared'),
                    duration: Duration(seconds: 1),
                  ),
                );
              } else if (value == 'settings') {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SettingsScreen()),
                );
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'clear_filters',
                child: Row(
                  children: [
                    Icon(Icons.clear_all, color: theme.colorScheme.primary),
                    const SizedBox(width: 12),
                    const Text('Clear Filters'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'settings',
                child: Row(
                  children: [
                    Icon(Icons.settings_rounded, color: theme.colorScheme.primary),
                    const SizedBox(width: 12),
                    const Text('Settings'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Category filter with gradient background
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Consumer<NotesProvider>(
              builder: (context, provider, child) {
                return CategoryFilter(
                  selectedCategory: provider.selectedCategory,
                  onCategorySelected: (category) {
                    provider.filterByCategory(category);
                  },
                );
              },
            ),
          ),

          // Notes list
          Expanded(
            child: Consumer<NotesProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading) {
                  return ListView.builder(
                    padding: const EdgeInsets.only(top: 8, bottom: 80),
                    itemCount: 5,
                    itemBuilder: (context, index) {
                      return TweenAnimationBuilder<double>(
                        duration: Duration(milliseconds: 300 + (index * 50)),
                        tween: Tween(begin: 0.0, end: 1.0),
                        curve: Curves.easeOut,
                        builder: (context, value, child) {
                          return Transform.translate(
                            offset: Offset(0, 20 * (1 - value)),
                            child: Opacity(
                              opacity: value,
                              child: child,
                            ),
                          );
                        },
                        child: const NoteCardSkeleton(),
                      );
                    },
                  );
                }

                if (provider.notes.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              provider.searchQuery.isNotEmpty || 
                                  provider.selectedCategory != null
                                  ? Icons.search_off
                                  : Icons.note_add_outlined,
                              size: 64,
                              color: theme.colorScheme.primary.withValues(alpha: 0.6),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            provider.searchQuery.isNotEmpty || 
                                provider.selectedCategory != null
                                ? 'No notes found'
                                : 'No notes yet',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: Colors.grey.shade800,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            provider.searchQuery.isNotEmpty || 
                                provider.selectedCategory != null
                                ? 'Try adjusting your filters or search terms'
                                : 'Tap the button below to create your first note',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => provider.loadNotes(),
                  color: theme.colorScheme.primary,
                  child: ListView.builder(
                    itemCount: provider.notes.length,
                    padding: const EdgeInsets.only(top: 8, bottom: 80),
                    itemBuilder: (context, index) {
                      final note = provider.notes[index];
                      return TweenAnimationBuilder<double>(
                        duration: Duration(milliseconds: 300 + (index * 50)),
                        tween: Tween(begin: 0.0, end: 1.0),
                        curve: Curves.easeOut,
                        builder: (context, value, child) {
                          return Transform.translate(
                            offset: Offset(0, 20 * (1 - value)),
                            child: Opacity(
                              opacity: value,
                              child: child,
                            ),
                          );
                        },
                        child: NoteCard(
                          note: note,
                          onTap: () => _navigateToEditor(noteId: note.id),
                          onDelete: () async {
                            final messenger = ScaffoldMessenger.of(context);
                            await provider.deleteNote(note.id!);
                            if (mounted) {
                              messenger.showSnackBar(
                                SnackBar(
                                  content: const Row(
                                    children: [
                                      Icon(Icons.check_circle, color: Colors.white, size: 20),
                                      SizedBox(width: 8),
                                      Text('Note deleted'),
                                    ],
                                  ),
                                  backgroundColor: Colors.green,
                                  behavior: SnackBarBehavior.floating,
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            }
                          },
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton(
            heroTag: 'template',
            onPressed: () async {
              if (!mounted) return;
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const NoteEditorScreen(),
                ),
              );
              if (!mounted) return;
              if (result == true) {
                if (!context.mounted) return;
                context.read<NotesProvider>().loadNotes();
              }
            },
            tooltip: 'New Note from Template',
            backgroundColor: Colors.orange.shade600,
            child: const Icon(Icons.lightbulb_outline_rounded),
          ),
          const SizedBox(height: 12),
          FloatingActionButton.extended(
            onPressed: () => _navigateToEditor(),
            icon: const Icon(Icons.add, size: 24),
            label: Text(
              'New Note',
              style: theme.textTheme.labelLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            extendedPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            extendedIconLabelSpacing: 12,
          ),
        ],
      ),
    );
  }
}

