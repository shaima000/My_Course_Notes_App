import 'package:flutter/material.dart';
import 'package:notes_app/models/course.dart';
import 'package:notes_app/pages/course_details.dart';

class CourseItem extends StatelessWidget {
  final VoidCallback onDelete;
  final Course course;
  const CourseItem({super.key, required this.course, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(left: 24, top: 24, bottom: 24),
      decoration: BoxDecoration(color: const Color.fromARGB(255, 57, 75, 135)),

      child: Column(
        children: [
          ListTile(
            title: Text(
              course.title,
              style: TextStyle(color: Colors.white, fontSize: 24),
            ),

            subtitle: Text(
              course.description,
              style: TextStyle(color: Color.fromARGB(255, 218, 212, 212)),
            ),

            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => CourseDetailsPage(course: course),
                      ),
                    );
                  },

                  icon: const Icon(Icons.edit_outlined, color: Colors.white),
                ),

                IconButton(
                  onPressed: () {
                    onDelete();
                  },
                  icon: const Icon(Icons.delete_outline, color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
