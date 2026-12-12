import 'package:flutter/material.dart';
import 'package:notes_app/models/note.dart';

class AddNotePage extends StatefulWidget {
  const AddNotePage({required this.onNewNoteAdded, super.key});

  final Function(Note) onNewNoteAdded;

  @override
  State<AddNotePage> createState() => _AddNotePageState();
}

class _AddNotePageState extends State<AddNotePage> {
  String selectedCategory = 'Lecture Note';
  final List<String> categories = [
    'Lecture Note',
    'Important Date',
    'Announcement',
    'Resource',
    'General Note',
  ];
  final titleContrller = TextEditingController();
  final bodyController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Note')),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextFormField(
              controller: titleContrller,
              style: const TextStyle(fontSize: 26),
              decoration: const InputDecoration(
                hintText: 'Title',
                border: OutlineInputBorder(),
              ),
            ),

            SizedBox(height: 20),
            DropdownButtonFormField<String>(
              initialValue: selectedCategory,
              decoration: const InputDecoration(
                labelText: 'Category',
                border: OutlineInputBorder(),
              ),
              items: categories.map((category) {
                return DropdownMenuItem(value: category, child: Text(category));
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedCategory = value!;
                });
              },
            ),

            const SizedBox(height: 20),

            Expanded(
              child: TextFormField(
                controller: bodyController,
                textAlignVertical: TextAlignVertical.top,
                expands: true,
                maxLines: null,
                decoration: const InputDecoration(
                  hintText: 'start typing..',
                  border: OutlineInputBorder(),
                ),
              ),
            ),

            const SizedBox(height: 16),

            TextButton.icon(
              onPressed: () {},
              icon: Icon(Icons.image),
              label: const Text('Add Image'),
            ),

            const SizedBox(height: 16),

            TextButton(
              onPressed: () {
                final newNote = Note(
                  title: titleContrller.text,
                  body: bodyController.text,
                  category: selectedCategory,
                );

                widget.onNewNoteAdded(newNote);
                Navigator.pop(context);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
