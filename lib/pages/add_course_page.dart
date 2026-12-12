import 'package:flutter/material.dart';
import 'package:notes_app/models/course.dart';

class AddCoursePage extends StatefulWidget {
  const AddCoursePage({super.key, required this.onNewCourseAdded});

  final Function(Course) onNewCourseAdded;

  @override
  State<AddCoursePage> createState() => _AddCoursePageState();
}

class _AddCoursePageState extends State<AddCoursePage> {
  final titleContrller = TextEditingController();
  final descriptonController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Course')),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [
            TextFormField(
              controller: titleContrller,
              style: const TextStyle(fontSize: 26),
              decoration: const InputDecoration(
                hintText: 'Course Title',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: TextField(
                controller: descriptonController,
                textAlignVertical: TextAlignVertical.top,
                expands: true,
                maxLines: null,
                decoration: const InputDecoration(
                  hintText: 'course Description',
                  border: OutlineInputBorder(),
                ),
              ),
            ),

            const SizedBox(height: 18),

            TextButton(
              onPressed: () {
                final newCourse = Course(
                  title: titleContrller.text,
                  description: descriptonController.text,
                  notes: [],
                );
                widget.onNewCourseAdded(newCourse);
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
