import 'package:flutter/material.dart';

void main() {
  runApp(const NotesApp());
}

class Note {
  String text;
  bool important;

  Note(this.text, {this.important = false});
}

class NotesApp extends StatelessWidget {
  const NotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Заметки',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const NotesPage(),
    );
  }
}

class NotesPage extends StatefulWidget {
  const NotesPage({super.key});

  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  final TextEditingController _controller = TextEditingController();

  final List<Note> _notes = <Note>[];
  Note? _editingNote;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _saveNote() {
    final String text = _controller.text.trim();
    if (text.isEmpty) {
      return;
    }

    setState(() {
      if (_editingNote == null) {
        _notes.add(Note(text));
      } else {
        _editingNote!.text = text;
        _editingNote = null;
      }
      _controller.clear();
    });
  }

  void _startEdit(Note note) {
    setState(() {
      _editingNote = note;
      _controller.text = note.text;
    });
  }

  void _cancelEdit() {
    setState(() {
      _editingNote = null;
      _controller.clear();
    });
  }

  void _deleteNote(Note note) {
    setState(() {
      _notes.remove(note);
      if (_editingNote == note) {
        _cancelEdit();
      }
    });
  }

  void _setImportant(Note note, bool value) {
    setState(() {
      note.important = value;
    });
  }

  void _openNote(Note note) {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Заметка'),
          content: SingleChildScrollView(child: Text(note.text)),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Закрыть'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildNote(Note note, int index) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Dismissible(
        key: ObjectKey(note),
        background: Container(
          color: Colors.green,
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.only(left: 16),
          child: const Icon(Icons.restore, color: Colors.white),
        ),
        secondaryBackground: Container(
          color: Colors.red,
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 16),
          child: const Icon(Icons.delete, color: Colors.white),
        ),
        confirmDismiss: (DismissDirection direction) async {
          if (direction == DismissDirection.startToEnd) {
            _setImportant(note, false);
            return false;
          }
          return true;
        },
        onDismissed: (DismissDirection direction) => _deleteNote(note),
        child: Card(
          margin: EdgeInsets.zero,
          color: note.important ? Colors.amber.shade100 : null,
          child: InkWell(
            onTap: () => _openNote(note),
            onDoubleTap: () => _setImportant(note, true),
            onLongPress: () => _startEdit(note),
            child: ListTile(
              leading: CircleAvatar(child: Text('${index + 1}')),
              title: Text(note.text, maxLines: 2, overflow: TextOverflow.ellipsis),
              trailing: note.important
                  ? const Icon(Icons.star, color: Colors.amber)
                  : null,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isEditing = _editingNote != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Редактирование' : 'Мои заметки'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: <Widget>[
              TextField(
                controller: _controller,
                decoration: InputDecoration(
                  hintText: 'Введите текст заметки',
                  border: const OutlineInputBorder(),
                  suffixIcon: isEditing
                      ? IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: _cancelEdit,
                        )
                      : null,
                ),
                maxLines: null,
                textInputAction: TextInputAction.done,
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _saveNote,
                  icon: Icon(isEditing ? Icons.save : Icons.add),
                  label: Text(isEditing ? 'Обновить' : 'Сохранить'),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: _notes.isEmpty
                    ? const Center(
                        child: Text(
                          'Заметок пока нет',
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                      )
                    : ListView.builder(
                        itemCount: _notes.length,
                        itemBuilder: (BuildContext context, int index) {
                          return _buildNote(_notes[index], index);
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
