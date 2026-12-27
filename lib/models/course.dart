import 'package:notes_app/models/note.dart';

// ignore: must_be_immutable
class Course {
  final String? id;
  final String title;
  final String code;
  final List<Note> notes = [];

  Course({
    this.id,
    required this.title,
    required this.code,
  });

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id: json['id'],
      title: json['title'],
      code: json['code'],
    );
  }
}

/*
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
*/
