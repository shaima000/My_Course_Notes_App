import 'package:flutter/material.dart';
import 'package:notes_app/models/course.dart';
import 'package:notes_app/models/note.dart';
import 'package:notes_app/pages/add_note_page.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'dart:io';

class CourseDetailsPage extends StatefulWidget {
  final Course course;
  const CourseDetailsPage({super.key, required this.course});

  @override
  State<CourseDetailsPage> createState() => _CourseDetailsPageState();
}

class _CourseDetailsPageState extends State<CourseDetailsPage> {
  final _supabase = Supabase.instance.client;

  bool _isLoading = true;

  String? _error;

  Future<void> _loadNotes() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await _supabase
          .from('notes')
          .select()
          .eq('course_id', widget.course.id!)
          .order('created_at');

      if (!mounted) return;

      setState(() {
        widget.course.notes.clear();
        widget.course.notes.addAll(
          response.map((json) => Note.fromJson(json)).toList(),
        );
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _addNote() async {
    final note = await Navigator.push<Note>(
      context,
      MaterialPageRoute(builder: (_) => const AddNotePage()),
    );

    if (!mounted || note == null) return;

    try {
      String? imgPath;

      if (note.choosenImgPath != null) {
        final uId = _supabase.auth.currentUser!.id;
        final extension = note.choosenImgPath!.split('.').last;
        imgPath = '$uId/${DateTime.now().millisecondsSinceEpoch}.$extension';

        await _supabase.storage
            .from('notes images')
            .upload(imgPath, File(note.choosenImgPath!));
      }
      await _supabase.from('notes').insert({
        'course_id': widget.course.id,
        'title': note.title,
        'body': note.body,
        'category': note.category,
        'event': note.event?.toIso8601String(),
      });
      if (!mounted) return;

      await _loadNotes();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not add note: $e')));
    }
  }

  Future<void> _editNote(Note note) async {
    final updated = await Navigator.push<Note>(
      context,
      MaterialPageRoute(builder: (_) => AddNotePage(note: note)),
    );

    if (!mounted || updated == null) return;

    try {
      await _supabase
          .from('notes')
          .update({
            'title': updated.title,
            'body': updated.body,
            'category': updated.category,
            'event': updated.event?.toIso8601String(),
          })
          .eq('id', note.id!);

      if (!mounted) return;

      await _loadNotes();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not edit note: $e')));
    }
  }

  Future<void> _deleteNote(Note note) async {
    try {
      if (note.imgPath != null) {
        await _supabase.storage.from('notes images').remove([note.imgPath!]);
      }

      await _supabase.from('notes').delete().eq('id', note.id!);

      if (!mounted) return;

      await _loadNotes();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not delete note: $e')));
    }
  }

  Future<void> _toggleBookmark(Note note) async {
    try {
      await _supabase
          .from('notes')
          .update({'is_bookmarked': !note.isBookmarked})
          .eq('id', note.id!);

      if (!mounted) return;

      await _loadNotes();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not update note: $e')));
    }
  }

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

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
              child: _error != null
                  ? Center(child: Text(_error!))
                  : _isLoading && widget.course.notes.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : widget.course.notes.isEmpty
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
                                  onPressed: () => _editNote(note),
                                  icon: Icon(Icons.edit_note_outlined),
                                ),

                                IconButton(
                                  onPressed: () => _deleteNote(note),
                                  icon: const Icon(Icons.delete),
                                ),
                                IconButton(
                                  onPressed: () => _toggleBookmark(note),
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
        onPressed: _addNote,
        backgroundColor: const Color.fromARGB(255, 93, 140, 104),
        child: const Icon(Icons.add, size: 30),
      ),
    );
  }
}
