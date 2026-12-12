import 'package:flutter/material.dart';
import 'package:notes_app/models/course.dart';
import 'package:notes_app/pages/add_note_page.dart';

class CourseDetailsPage extends StatefulWidget {
  final Course course;
  const CourseDetailsPage({super.key, required this.course});

  @override
  State<CourseDetailsPage> createState() => _CourseDetailsPageState();
}

class _CourseDetailsPageState extends State<CourseDetailsPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.course.title)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Notes',
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),
            Expanded(
              child: widget.course.notes.isEmpty
                  ? const Center(child: Text('No notes added yet,,'))
                  : ListView.builder(
                      itemCount: widget.course.notes.length,
                      itemBuilder: (context, index) {
                        final note = widget.course.notes[index];

                        return Card(
                          child: ListTile(
                            title: Text(note.title),
                            subtitle: Text(note.category),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  onPressed: () {},
                                  icon: Icon(Icons.edit_note_outlined),
                                ),
                                IconButton(
                                  onPressed: () {
                                    setState(() {
                                      widget.course.notes.removeAt(index);
                                    });
                                  },
                                  icon: const Icon(Icons.delete),
                                ),
                                IconButton(
                                  onPressed: () {
                                    setState(() {
                                      note.isBookmarked = !note.isBookmarked;
                                    });
                                  },
                                  icon: Icon(
                                    note.isBookmarked
                                        ? Icons.bookmark
                                        : Icons.bookmark_border,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddNotePage(
                onNewNoteAdded: (note) {
                  setState(() {
                    widget.course.notes.add(note);
                  });
                },
              ),
            ),
          );
        },

        backgroundColor: const Color.fromARGB(255, 93, 140, 104),
        child: const Icon(Icons.add, size: 30),
      ),
    );
  }
}
