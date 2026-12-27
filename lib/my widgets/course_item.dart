import 'package:flutter/material.dart';
import 'package:notes_app/models/course.dart';

class CourseItem extends StatelessWidget {
  final VoidCallback onDelete;
  final VoidCallback onOpen;
  final Course course;
  const CourseItem({
    super.key,
    required this.course,
    required this.onDelete,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 158, 97, 152),
        borderRadius: BorderRadius.circular(16),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            course.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            course.code,
            style: const TextStyle(
              color: Color.fromARGB(255, 234, 230, 230),
              fontSize: 16,
            ),
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              const Icon(Icons.notes_outlined, color: Colors.white, size: 18),
              const SizedBox(width: 6),
              Text(
                '${course.notes.length} notes',
                style: TextStyle(color: Colors.white),
              ),

              const Spacer(),

              IconButton(
                onPressed: () {
                  onOpen();
                },
                icon: const Icon(Icons.edit_note_outlined, color: Colors.white),
              ),

              IconButton(
                onPressed: () {
                  onDelete();
                },
                icon: const Icon(Icons.delete_outline, color: Colors.white),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
