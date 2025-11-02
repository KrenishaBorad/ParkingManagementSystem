import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'models/note.dart';

class WatchmanNotesPage extends StatelessWidget {
  void reactToNote(String noteId, String type) async {
    final noteRef = FirebaseFirestore.instance.collection('notes').doc(noteId);

    await FirebaseFirestore.instance.runTransaction((txn) async {
      final snapshot = await txn.get(noteRef);
      if (!snapshot.exists) return;

      final data = snapshot.data() as Map<String, dynamic>;
      final reactions = Map<String, int>.from(data['reactions'] ?? {});
      reactions[type] = (reactions[type] ?? 0) + 1;

      txn.update(noteRef, {'reactions': reactions});
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.teal.shade100, Colors.white],  // Lighter teal to white
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
            children: [
        Container(
        padding: EdgeInsets.symmetric(vertical: 30),
        alignment: Alignment.center,
        child: Text(
          'Watchmen Notes',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: Colors.teal.shade800,
          ),
        ),
      ),
      Expanded(
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('notes')
              .orderBy('timestamp', descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return Center(child: CircularProgressIndicator());

            final notes = snapshot.data!.docs.map((doc) =>
                Note.fromMap(doc.id, doc.data() as Map<String, dynamic>)).toList();

            return ListView.builder(
              itemCount: notes.length,
              itemBuilder: (_, index) {
                final note = notes[index];
                return Card(
                  margin: EdgeInsets.all(8),
                  child: ListTile(
                    title: Text(note.title),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(note.description),
                        SizedBox(height: 8),
                        Row(
                          children: [
                            IconButton(
                              icon: Icon(Icons.thumb_up),
                              onPressed: () => reactToNote(note.id, 'like'),
                            ),
                            Text('${note.reactions['like'] ?? 0}'),
                            IconButton(
                              icon: Icon(Icons.thumb_down),
                              onPressed: () => reactToNote(note.id, 'dislike'),
                            ),
                            Text('${note.reactions['dislike'] ?? 0}'),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      )]
      )
    )
    );
  }
}
