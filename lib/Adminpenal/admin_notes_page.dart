import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:parkinmanagementsystem/models/note.dart'; // Make sure this points to your Note model file

class AdminNotesPage extends StatefulWidget {
  @override
  _AdminNotesPageState createState() => _AdminNotesPageState();
}

class _AdminNotesPageState extends State<AdminNotesPage> {
  final titleController = TextEditingController();
  final descController = TextEditingController();

  void addOrUpdateNote([Note? note]) async {
    if (titleController.text.isEmpty || descController.text.isEmpty) return;

    final newNote = Note(
      id: note?.id ?? '',
      title: titleController.text,
      description: descController.text,
      timestamp: DateTime.now(),
      reactions: note?.reactions ?? {},
    );

    if (note == null) {
      await FirebaseFirestore.instance.collection('notes').add(newNote.toMap());
    } else {
      await FirebaseFirestore.instance
          .collection('notes')
          .doc(note.id)
          .update(newNote.toMap());
    }

    titleController.clear();
    descController.clear();
    Navigator.pop(context);
  }

  void deleteNote(String id) async {
    await FirebaseFirestore.instance.collection('notes').doc(id).delete();
  }

  void showNoteDialog([Note? note]) {
    if (note != null) {
      titleController.text = note.title;
      descController.text = note.description;
    } else {
      titleController.clear();
      descController.clear();
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(note == null ? "Add Note" : "Edit Note"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleController, decoration: InputDecoration(labelText: "Title")),
            TextField(controller: descController, decoration: InputDecoration(labelText: "Description")),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text("Cancel")),
          ElevatedButton(onPressed: () => addOrUpdateNote(note), child: Text("Save")),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Admin Notes"),
        backgroundColor: Colors.teal.shade700,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showNoteDialog(),
        backgroundColor: Colors.teal,
        child: Icon(Icons.add),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.teal.shade100, Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('notes')
              .orderBy('timestamp', descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return Center(child: CircularProgressIndicator());

            final notes = snapshot.data!.docs.map((doc) =>
                Note.fromMap(doc.id, doc.data() as Map<String, dynamic>)).toList();

            return notes.isEmpty
                ? Center(
              child: Text(
                'No Notes Found',
                style: TextStyle(fontSize: 18, color: Colors.black54),
              ),
            )
                : ListView.builder(
              itemCount: notes.length,
              itemBuilder: (_, index) {
                final note = notes[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      title: Text(note.title, style: TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(note.description),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: Icon(Icons.edit, color: Colors.teal),
                            onPressed: () => showNoteDialog(note),
                          ),
                          IconButton(
                            icon: Icon(Icons.delete, color: Colors.red),
                            onPressed: () => deleteNote(note.id),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
