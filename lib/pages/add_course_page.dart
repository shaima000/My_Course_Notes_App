import 'package:flutter/material.dart';
import 'package:notes_app/models/course.dart';

class AddCoursePage extends StatefulWidget {
  const AddCoursePage({super.key});

  //final Function(Course) onNewCourseAdded;

  @override
  State<AddCoursePage> createState() => _AddCoursePageState();
}

class _AddCoursePageState extends State<AddCoursePage> {
  final _formKey = GlobalKey<FormState>();
  String _title = '';
  // ignore: prefer_final_fields
  String _code = '';

  void _submit() {
    final form = _formKey.currentState!;
    if (!form.validate()) return;
    form.save();
    Navigator.pop(context, Course(title: _title, code: _code));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Course')),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Form(
          key: _formKey,

          child: Column(
            children: [
              TextFormField(
                style: const TextStyle(fontSize: 26),
                decoration: const InputDecoration(
                  hintText: 'Course Title',
                  border: OutlineInputBorder(),
                ),

                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Enter a course title'
                    : null,
                onSaved: (value) => _title = value!.trim(),
              ),

              const SizedBox(height: 20),

              TextFormField(
                style: const TextStyle(fontSize: 26),
                decoration: const InputDecoration(
                  hintText: 'Course Code',
                  border: OutlineInputBorder(),
                ),

                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Enter course code'
                    : null,
                onSaved: (value) => _code = value!.trim(),
              ),

              const SizedBox(height: 18),

              TextButton(onPressed: _submit, child: const Text('Save')),
            ],
          ),
        ),
      ),
    );
  }
}
