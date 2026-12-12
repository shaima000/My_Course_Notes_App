import 'package:notes_app/models/note.dart';

// ignore: must_be_immutable
class Course {
  String title;
  String description;
  List<Note> notes;

  Course({required this.title, required this.description, required this.notes});
}

List<Course> courses = [
  Course(
    title: 'Mobile App Development',
    description: 'Description 1',
    notes: [],
  ),
  Course(
    title: 'Software Engineering',
    description: 'Description 2',
    notes: [],
  ),
  Course(
    title: 'Programming Languages',
    description: 'Description 3',
    notes: [],
  ),

  Course(
    title: 'Data Structures and Algorithms',
    description: 'Description 4',
    notes: [],
  ),

  Course(
    title: 'Database Management Systems',
    description: 'Description 5',
    notes: [],
  ),
];
