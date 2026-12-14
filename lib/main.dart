import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';

import 'notes_search_cubit.dart';
import 'notes_sort_provider.dart';
import 'theme_provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => NotesSortProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Notes',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.deepPurple)),
      darkTheme: ThemeData(
        colorScheme: .fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: context.watch<ThemeProvider>().themeMode,
      home: BlocProvider(
        create: (_) => NotesSearchCubit(),
        child: const NotesPage(),
      ),
    );
  }
}

class NotesPage extends StatefulWidget {
  const NotesPage({super.key});

  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _Note {
  _Note(this.text);

  String text;
  bool isImportant = false;
}

class _NotesPageState extends State<NotesPage> {
  final _formKey = GlobalKey<FormState>();
  final _textController = TextEditingController();
  final _scrollController = ScrollController();
  final _inputFocus = FocusNode();
  final _notes = <_Note>[];
  _Note? _editingNote;

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    _inputFocus.dispose();
    super.dispose();
  }

  void _saveNote() {
    if (!_formKey.currentState!.validate()) return;

    final text = _textController.text.trim();

    setState(() {
      if (_editingNote case final note?) {
        note.text = text;
      } else {
        _notes.add(_Note(text));
      }
      _editingNote = null;
    });

    _formKey.currentState!.reset();
    _textController.clear();
    _inputFocus.unfocus();
  }

  void _viewNote(_Note note) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Note'),
        scrollable: true,
        content: SelectableText(note.text),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _editNote(_Note note) {
    _formKey.currentState!.reset();
    setState(() => _editingNote = note);

    _textController.value = TextEditingValue(
      text: note.text,
      selection: TextSelection.collapsed(offset: note.text.length),
    );
    _scrollController.jumpTo(0);
    _inputFocus.requestFocus();
  }

  void _cancelEditing() {
    setState(() => _editingNote = null);
    _formKey.currentState!.reset();
    _textController.clear();
    _inputFocus.unfocus();
  }

  void _deleteNote(_Note note) {
    if (_editingNote == note) {
      _cancelEditing();
    }

    setState(() => _notes.remove(note));
  }

  Widget _buildNoteCard(BuildContext context, _Note note) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      key: ObjectKey(note),
      padding: const EdgeInsets.all(4),
      child: Dismissible(
        key: ObjectKey(note),
        dragStartBehavior: DragStartBehavior.down,
        direction: note.isImportant
            ? DismissDirection.horizontal
            : DismissDirection.endToStart,
        background: Container(
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: colors.secondaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(Icons.star_border, color: colors.onSecondaryContainer),
        ),
        secondaryBackground: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: colors.errorContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(Icons.delete_outline, color: colors.onErrorContainer),
        ),
        confirmDismiss: (direction) async {
          if (direction == DismissDirection.endToStart) return true;

          setState(() => note.isImportant = false);
          return false;
        },
        onDismissed: (_) => _deleteNote(note),
        child: Card(
          margin: EdgeInsets.zero,
          color: note.isImportant ? colors.tertiaryContainer : null,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _viewNote(note),
            onDoubleTap: () => setState(() => note.isImportant = true),
            onLongPress: () => _editNote(note),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(note.text, maxLines: 3, overflow: TextOverflow.ellipsis),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (note.isImportant)
                        Icon(
                          Icons.star,
                          color: colors.onTertiaryContainer,
                          semanticLabel: 'Important',
                        ),
                      IconButton(
                        tooltip: 'Edit note',
                        onPressed: () => _editNote(note),
                        icon: const Icon(Icons.edit_outlined),
                      ),
                      IconButton(
                        tooltip: 'Delete note',
                        onPressed: () => _deleteNote(note),
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;
    final newestFirst = context.watch<NotesSortProvider>().newestFirst;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notes'),
        actions: [
          IconButton(
            tooltip: isDark ? 'Switch to light theme' : 'Switch to dark theme',
            onPressed: () => context.read<ThemeProvider>().toggleTheme(),
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: CustomScrollView(
          controller: _scrollController,
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverToBoxAdapter(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: _textController,
                        focusNode: _inputFocus,
                        minLines: 3,
                        maxLines: 5,
                        decoration: InputDecoration(
                          labelText: _editingNote == null
                              ? 'New note'
                              : 'Edit note',
                          hintText: 'Enter your note here',
                          border: const OutlineInputBorder(),
                          alignLabelWithHint: true,
                        ),
                        validator: (value) => value!.trim().isEmpty
                            ? 'Please enter a note.'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: _saveNote,
                        icon: const Icon(Icons.save_outlined),
                        label: Text(
                          _editingNote == null ? 'Save' : 'Save changes',
                        ),
                      ),
                      if (_editingNote != null)
                        TextButton(
                          onPressed: _cancelEditing,
                          child: const Text('Cancel'),
                        ),
                      const SizedBox(height: 24),
                      Text(
                        'Your notes (${_notes.length})',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        onChanged: context.read<NotesSearchCubit>().search,
                        decoration: const InputDecoration(
                          labelText: 'Search notes',
                          prefixIcon: Icon(Icons.search),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Text('Sort notes: '),
                          const SizedBox(width: 8),
                          Expanded(
                            child: DropdownButton<bool>(
                              value: newestFirst,
                              isExpanded: true,
                              items: const [
                                DropdownMenuItem(
                                  value: false,
                                  child: Text('Oldest first'),
                                ),
                                DropdownMenuItem(
                                  value: true,
                                  child: Text('Newest first'),
                                ),
                              ],
                              onChanged: (value) {
                                if (value != null) {
                                  context
                                      .read<NotesSortProvider>()
                                      .setNewestFirst(value);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            BlocBuilder<NotesSearchCubit, String>(
              builder: (context, query) {
                final sortedNotes = newestFirst ? _notes.reversed : _notes;
                final matchingNotes = sortedNotes
                    .where((note) => note.text.toLowerCase().contains(query))
                    .toList();

                if (matchingNotes.isEmpty) {
                  return SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        _notes.isEmpty
                            ? 'No notes yet. Write a note and tap Save.'
                            : 'No notes match your search.',
                      ),
                    ),
                  );
                }

                return SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  sliver: SliverList.builder(
                    itemCount: matchingNotes.length,
                    findChildIndexCallback: (key) {
                      final index = matchingNotes.indexOf(
                        (key as ObjectKey).value as _Note,
                      );
                      return index == -1 ? null : index;
                    },
                    itemBuilder: (context, index) =>
                        _buildNoteCard(context, matchingNotes[index]),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
