import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:provider/provider.dart';
import '../models/note_model.dart';
import '../models/category_model.dart';
import '../models/template_model.dart';
import '../providers/notes_provider.dart';
import '../providers/ai_provider.dart';
import '../widgets/ai_chat_dialog.dart';
import '../services/export_service.dart';
import 'templates_screen.dart';

class NoteEditorScreen extends StatefulWidget {
  final int? noteId;

  const NoteEditorScreen({super.key, this.noteId});

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _tagController = TextEditingController();
  late QuillController _quillController;
  
  String _selectedCategory = 'General';
  List<String> _tags = [];
  NoteModel? _currentNote;
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    _quillController = QuillController.basic();
    _loadNote();
  }

  void _loadNote() {
    if (widget.noteId != null) {
      final notesProvider = context.read<NotesProvider>();
      _currentNote = notesProvider.getNoteById(widget.noteId!);
      
      if (_currentNote != null) {
        _titleController.text = _currentNote!.title;
        _selectedCategory = _currentNote!.category;
        _tags = List.from(_currentNote!.tags);
        
        // Load Quill content
        try {
          final delta = jsonDecode(_currentNote!.content);
          _quillController.document = Document.fromJson(delta);
        } catch (e) {
          // If content is plain text, create a new document with it
          _quillController.document = Document()..insert(0, _currentNote!.content);
        }
      }
    }

    // Listen for changes
    _titleController.addListener(() => _hasChanges = true);
    _quillController.addListener(() => _hasChanges = true);
  }

  Future<void> _selectTemplate() async {
    final template = await Navigator.push<TemplateModel>(
      context,
      MaterialPageRoute(
        builder: (context) => const TemplatesScreen(),
      ),
    );

    if (template != null && mounted) {
      setState(() {
        _selectedCategory = template.category;
        _tags = List.from(template.tags);
        
        // Load template content into editor
        try {
          _quillController.document = Document()..insert(0, template.content);
        } catch (e) {
          _quillController.document = Document()..insert(0, template.content);
        }
        
        _hasChanges = true;
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _tagController.dispose();
    _quillController.dispose();
    super.dispose();
  }

  Future<bool> _saveNote() async {
    final notesProvider = context.read<NotesProvider>();
    
    // Get content as Delta JSON
    final delta = _quillController.document.toDelta();
    final content = jsonEncode(delta.toJson());

    final note = NoteModel(
      id: widget.noteId,
      title: _titleController.text.trim(),
      content: content,
      category: _selectedCategory,
      tags: _tags,
      createdAt: _currentNote?.createdAt,
      updatedAt: DateTime.now(),
    );

    if (widget.noteId == null) {
      await notesProvider.createNote(note);
    } else {
      await notesProvider.updateNote(note);
    }

    _hasChanges = false;
    return true;
  }

  void _addTag(String tag) {
    final trimmedTag = tag.trim();
    if (trimmedTag.isNotEmpty && !_tags.contains(trimmedTag)) {
      setState(() {
        _tags.add(trimmedTag);
        _hasChanges = true;
      });
      _tagController.clear();
    }
  }

  void _removeTag(String tag) {
    setState(() {
      _tags.remove(tag);
      _hasChanges = true;
    });
  }

  void _showAIChat() {
    // Clear previous chat history for new conversation
    context.read<AIProvider>().clearChatHistory();
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AIChatDialog(
        noteContext: _quillController.document.toPlainText(),
      ),
    );
  }

  Future<void> _enhanceSelectedText() async {
    final selection = _quillController.selection;
    if (!selection.isCollapsed) {
      final selectedText = _quillController.document
          .toPlainText()
          .substring(selection.start, selection.end);

      final aiProvider = context.read<AIProvider>();
      final enhanced = await aiProvider.enhanceText(selectedText);

      if (enhanced != null && mounted) {
        _quillController.replaceText(
          selection.start,
          selection.end - selection.start,
          enhanced,
          TextSelection.collapsed(offset: selection.start + enhanced.length),
        );
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Text enhanced!')),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to enhance: ${aiProvider.error ?? "Unknown error"}')),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select text to enhance')),
      );
    }
  }

  Future<void> _summarizeNote() async {
    final content = _quillController.document.toPlainText();
    if (content.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Note is empty')),
      );
      return;
    }

    final aiProvider = context.read<AIProvider>();
    final summary = await aiProvider.summarizeNote(content);

    if (summary != null && mounted) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Note Summary'),
          content: Text(summary),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
            TextButton(
              onPressed: () {
                // Insert summary at the beginning
                _quillController.document.insert(0, '📝 Summary: $summary\n\n');
                Navigator.pop(context);
              },
              child: const Text('Insert at Top'),
            ),
          ],
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to summarize: ${aiProvider.error ?? "Unknown error"}')),
      );
    }
  }

  Future<void> _getSuggestions() async {
    final content = _quillController.document.toPlainText();
    if (content.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Note is empty')),
      );
      return;
    }

    final aiProvider = context.read<AIProvider>();
    final suggestions = await aiProvider.getSuggestions(content);

    if (suggestions != null && mounted) {
      final suggestedCategory = suggestions['category'] ?? 'General';
      final suggestedTags = List<String>.from(suggestions['tags'] ?? []);

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('AI Suggestions'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Category: $suggestedCategory'),
              const SizedBox(height: 8),
              const Text('Tags:'),
              Wrap(
                spacing: 6,
                children: suggestedTags.map((tag) => Chip(label: Text(tag))).toList(),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _selectedCategory = suggestedCategory;
                  for (var tag in suggestedTags) {
                    if (!_tags.contains(tag)) {
                      _tags.add(tag);
                    }
                  }
                  _hasChanges = true;
                });
                Navigator.pop(context);
              },
              child: const Text('Apply'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_hasChanges,
      onPopInvokedWithResult: (didPop, result) async {
        if (!didPop && _hasChanges) {
          final shouldPop = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Unsaved Changes'),
              content: const Text('Do you want to save your changes?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Discard'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Save'),
                ),
              ],
            ),
          );

          if (shouldPop == true) {
            await _saveNote();
          }
          
          if (context.mounted) {
            Navigator.pop(context, shouldPop ?? false);
          }
        }
      },
      child: Scaffold(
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
          title: const Text('Edit Note'),
          actions: [
            // Template button (only for new notes)
            if (widget.noteId == null)
              IconButton(
                icon: const Icon(Icons.lightbulb_outline_rounded),
                tooltip: 'Use Template',
                onPressed: _selectTemplate,
              ),
            // Pin button
            Consumer<NotesProvider>(
              builder: (context, provider, child) {
                final note = provider.getNoteById(widget.noteId ?? -1);
                final isPinned = note?.isPinned ?? false;
                return IconButton(
                  icon: Icon(
                    isPinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
                    color: isPinned ? Colors.orange.shade600 : Colors.grey.shade600,
                  ),
                  tooltip: isPinned ? 'Unpin' : 'Pin',
                  onPressed: widget.noteId != null ? () async {
                    if (!mounted) return;
                    await provider.togglePin(widget.noteId!, !isPinned);
                    if (!mounted) return;
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(isPinned ? 'Note unpinned' : 'Note pinned'),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  } : null,
                );
              },
            ),
            // Favorite button
            Consumer<NotesProvider>(
              builder: (context, provider, child) {
                final note = provider.getNoteById(widget.noteId ?? -1);
                final isFavorite = note?.isFavorite ?? false;
                return IconButton(
                  icon: Icon(
                    isFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
                    color: isFavorite ? Colors.amber.shade600 : Colors.grey.shade600,
                  ),
                  tooltip: isFavorite ? 'Remove from favorites' : 'Add to favorites',
                  onPressed: widget.noteId != null ? () async {
                    if (!mounted) return;
                    await provider.toggleFavorite(widget.noteId!, !isFavorite);
                    if (!mounted) return;
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(isFavorite ? 'Removed from favorites' : 'Added to favorites'),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  } : null,
                );
              },
            ),
            // AI Suggestions
            Container(
              margin: const EdgeInsets.only(right: 4),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.purple.shade400,
                    Colors.purple.shade600,
                  ],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: IconButton(
                icon: const Icon(Icons.auto_awesome, color: Colors.white),
                tooltip: 'AI Suggestions',
                onPressed: _getSuggestions,
              ),
            ),
            // Share/Export button
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              onSelected: (value) async {
                if (widget.noteId != null) {
                  final provider = context.read<NotesProvider>();
                  final note = provider.getNoteById(widget.noteId!);
                  if (note != null) {
                    final exportService = ExportService();
                    if (value == 'share_markdown') {
                      await exportService.shareNote(note, format: 'markdown');
                    } else if (value == 'share_text') {
                      await exportService.shareNote(note, format: 'text');
                    }
                  }
                }
              },
              itemBuilder: (context) => [
                if (widget.noteId != null)
                  const PopupMenuItem(
                    value: 'share_markdown',
                    child: Row(
                      children: [
                        Icon(Icons.share_rounded),
                        SizedBox(width: 12),
                        Text('Share as Markdown'),
                      ],
                    ),
                  ),
                if (widget.noteId != null)
                  const PopupMenuItem(
                    value: 'share_text',
                    child: Row(
                      children: [
                        Icon(Icons.text_fields_rounded),
                        SizedBox(width: 12),
                        Text('Share as Text'),
                      ],
                    ),
                  ),
              ],
            ),
            // Save button
            Container(
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Theme.of(context).colorScheme.primary,
                    Theme.of(context).colorScheme.tertiary,
                  ],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: IconButton(
                icon: const Icon(Icons.save_rounded, color: Colors.white),
                tooltip: 'Save',
                onPressed: () async {
                  await _saveNote();
                  if (!mounted || !context.mounted) return;
                  Navigator.of(context).pop(true);
                  if (!mounted || !context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.white, size: 20),
                          SizedBox(width: 8),
                          Text('Note saved'),
                        ],
                      ),
                      backgroundColor: Colors.green,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            // Scrollable header section
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Title input
                    Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: TextField(
                        controller: _titleController,
                        style: Theme.of(context).textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF111827),
                        ),
                        decoration: InputDecoration(
                          hintText: 'Note Title',
                          hintStyle: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey.shade400,
                          ),
                          border: InputBorder.none,
                          filled: false,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),

                    // Category selector
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: CategoryModel.getByName(_selectedCategory)?.color.withValues(alpha: 0.15) ?? Colors.grey.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                Icons.category_rounded,
                                size: 20,
                                color: CategoryModel.getByName(_selectedCategory)?.color ?? Colors.grey,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: DropdownButton<String>(
                                value: _selectedCategory,
                                underline: const SizedBox(),
                                isExpanded: true,
                                icon: const Icon(Icons.keyboard_arrow_down_rounded),
                                items: CategoryModel.getAllNames().map((category) {
                                  final cat = CategoryModel.getByName(category);
                                  return DropdownMenuItem(
                                    value: category,
                                    child: Row(
                                      children: [
                                        Icon(cat?.icon, size: 18, color: cat?.color),
                                        const SizedBox(width: 12),
                                        Text(
                                          category,
                                          style: Theme.of(context).textTheme.bodyLarge,
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                                onChanged: (value) {
                                  if (value != null) {
                                    setState(() {
                                      _selectedCategory = value;
                                      _hasChanges = true;
                                    });
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Tags input
                    Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.purple.shade50,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    Icons.label_rounded,
                                    size: 20,
                                    color: Theme.of(context).colorScheme.primary,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: TextField(
                                    controller: _tagController,
                                    style: Theme.of(context).textTheme.bodyLarge,
                                    decoration: InputDecoration(
                                      hintText: 'Add tags...',
                                      hintStyle: TextStyle(color: Colors.grey.shade400),
                                      border: InputBorder.none,
                                      filled: false,
                                    ),
                                    onSubmitted: _addTag,
                                  ),
                                ),
                                Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Theme.of(context).colorScheme.primary,
                                        Theme.of(context).colorScheme.tertiary,
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: IconButton(
                                    icon: const Icon(Icons.add_rounded, color: Colors.white),
                                    onPressed: () => _addTag(_tagController.text),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (_tags.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: _tags.map((tag) {
                                final categoryColor = CategoryModel.getByName(_selectedCategory)?.color ?? Colors.grey;
                                return Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        categoryColor.withValues(alpha: 0.15),
                                        categoryColor.withValues(alpha: 0.25),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: categoryColor.withValues(alpha: 0.3),
                                      width: 1,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        tag,
                                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                          color: categoryColor,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      GestureDetector(
                                        onTap: () => _removeTag(tag),
                                        child: Icon(
                                          Icons.close_rounded,
                                          size: 16,
                                          color: categoryColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ],
                      ),
                    ),

                    const Divider(),

                    // Quill toolbar
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        child: Row(
                          children: [
                            QuillToolbarHistoryButton(
                              controller: _quillController,
                              isUndo: true,
                            ),
                            QuillToolbarHistoryButton(
                              controller: _quillController,
                              isUndo: false,
                            ),
                            const SizedBox(width: 8),
                            Container(width: 1, height: 24, color: Colors.grey.shade300),
                            const SizedBox(width: 8),
                            QuillToolbarToggleStyleButton(
                              attribute: Attribute.bold,
                              controller: _quillController,
                            ),
                            QuillToolbarToggleStyleButton(
                              attribute: Attribute.italic,
                              controller: _quillController,
                            ),
                            QuillToolbarToggleStyleButton(
                              attribute: Attribute.underline,
                              controller: _quillController,
                            ),
                            const SizedBox(width: 8),
                            Container(width: 1, height: 24, color: Colors.grey.shade300),
                            const SizedBox(width: 8),
                            QuillToolbarClearFormatButton(
                              controller: _quillController,
                            ),
                            const SizedBox(width: 8),
                            QuillToolbarSelectHeaderStyleDropdownButton(
                              controller: _quillController,
                            ),
                          ],
                        ),
                      ),
                    ),

                    // AI toolbar
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.purple.shade50,
                            Colors.purple.shade100.withValues(alpha: 0.5),
                          ],
                        ),
                        border: Border(
                          bottom: BorderSide(color: Colors.grey.shade200),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.purple.shade400,
                                  Colors.purple.shade600,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.auto_awesome_rounded,
                              size: 16,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'AI Tools:',
                            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.purple.shade800,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: Colors.purple.shade300),
                                    ),
                                    child: TextButton.icon(
                                      icon: const Icon(Icons.edit_rounded, size: 16),
                                      label: const Text('Enhance'),
                                      onPressed: _enhanceSelectedText,
                                      style: TextButton.styleFrom(
                                        foregroundColor: Colors.purple.shade700,
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: Colors.purple.shade300),
                                    ),
                                    child: TextButton.icon(
                                      icon: const Icon(Icons.summarize_rounded, size: 16),
                                      label: const Text('Summarize'),
                                      onPressed: _summarizeNote,
                                      style: TextButton.styleFrom(
                                        foregroundColor: Colors.purple.shade700,
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Quill editor
            Expanded(
              child: Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: QuillEditor(
                  controller: _quillController,
                  scrollController: ScrollController(),
                  focusNode: FocusNode(),
                ),
              ),
            ),
          ],
        ),
        floatingActionButton: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.purple.shade500,
                Colors.purple.shade700,
              ],
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.purple.withValues(alpha: 0.4),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: FloatingActionButton(
            onPressed: _showAIChat,
            tooltip: 'AI Assistant',
            backgroundColor: Colors.transparent,
            elevation: 0,
            child: const Icon(Icons.chat_bubble_rounded, color: Colors.white),
          ),
        ),
      ),
    );
  }
}

