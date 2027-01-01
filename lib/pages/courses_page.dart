import 'package:flutter/material.dart';
import 'package:notes_app/models/course.dart';
import 'package:notes_app/my%20widgets/course_item.dart';
import 'package:notes_app/pages/add_course_page.dart';
import 'package:notes_app/pages/course_details.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CoursesPage extends StatefulWidget {
  const CoursesPage({super.key});

  @override
  State<CoursesPage> createState() => _CoursesPageState();
}

class _CoursesPageState extends State<CoursesPage> {
  List<Course> _courses = [];
  final _supabase = Supabase.instance.client;

  bool _isLoading = true;
  String? _error;

  Future<void> _loadCourses() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await _supabase
          .from('courses')
          .select()
          .order('created_at');
      if (!mounted) return;
      setState(() {
        _courses = response.map((json) => Course.fromJson(json)).toList();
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

  Future<void> _openCourse(Course course) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CourseDetailsPage(course: course)),
    );

    if (!mounted) return;
    setState(() {});
  }

  Future<void> _addCourse() async {
    final course = await Navigator.push<Course>(
      context,
      MaterialPageRoute(builder: (_) => const AddCoursePage()),
    );
    if (!mounted || course == null) return; 

    try {
      await _supabase.from('courses').insert({
        'title': course.title,
        'code': course.code,
      });

      if (!mounted) return;

      await _loadCourses();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not add course: $e')));
    }
  }

  Future<void> _deleteCourse(Course course) async {
    try {
      await _supabase.from('courses').delete().eq('id', course.id!);

      if (!mounted) return;
      await _loadCourses();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not delete course: $e')));
    }
  }

  @override
  void initState() {
    super.initState();
    _loadCourses();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color.fromARGB(255, 93, 140, 104),
        onPressed: _addCourse,
        child: Icon(Icons.add, color: Colors.white, size: 30),
      ),
      body: _error != null
          ? Center(child: Text(_error!))
          : _isLoading && _courses.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : CoursesPageBody(
              courses: _courses,
              onOpen: _openCourse,
              onDelete: _deleteCourse,
            ),
    );
  }
}

class CoursesPageBody extends StatefulWidget {
  final List<Course> courses;
  final Function(Course) onOpen;
  final Function(Course) onDelete;

  const CoursesPageBody({
    super.key,
    required this.courses,
    required this.onDelete,
    required this.onOpen,
  });

  @override
  State<CoursesPageBody> createState() => _CoursesPageBodyState();
}

class _CoursesPageBodyState extends State<CoursesPageBody> {
  String searchCourse = '';
  String? selectedCategory;
  bool isBookmarkSelected = false;
  bool importantDates = false;

  @override
  Widget build(BuildContext context) {
    final filterCourses = widget.courses.where((course) {
      final search = searchCourse.toLowerCase();

      return course.title.toLowerCase().contains(search) ||
          course.code.toLowerCase().contains(search) ||
          course.notes.any(
            (note) =>
                note.title.toLowerCase().contains(search) ||
                note.body.toLowerCase().contains(search),
          );
    }).toList();

    final filterNotes = widget.courses.expand((course) => course.notes).where((
      note,
    ) {
      final course = widget.courses.firstWhere(
        (course) => course.notes.contains(note),
      );
      final search = searchCourse.toLowerCase();

      final matchSearch =
          note.title.toLowerCase().contains(search) ||
          note.body.toLowerCase().contains(search) ||
          course.title.toLowerCase().contains(search);

      final matchCategory =
          selectedCategory == null || note.category == selectedCategory;

      final matchBookmark = !isBookmarkSelected || note.isBookmarked; 

      final matchImportantDate =
          !importantDates ||
          (note.category == 'Important Date' && note.event != null);

      return matchSearch &&
          matchImportantDate &&
          matchBookmark &&
          matchCategory;
    }).toList();

    if (importantDates) {
      filterNotes.sort((a, b) => a.event!.compareTo(b.event!));
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          const SizedBox(height: 30),

          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              "My Courses",
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
          ),

          const SizedBox(height: 20),
          TextField(
            onChanged: (value) {
              setState(() {
                searchCourse = value;
              });
            },
            decoration: InputDecoration(
              hintText: 'Search Courses / Notes',
              prefixIcon: const Icon(Icons.search),
              fillColor: const Color.fromARGB(105, 64, 64, 64),
              filled: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: selectedCategory,
                  hint: const Text('Category'),
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                  items:
                      [
                        'Lecture Note',
                        'Announcement',
                        'Resource',
                        'General Note',
                      ].map((category) {
                        return DropdownMenuItem(
                          value: category,
                          child: Text(category),
                        );
                      }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedCategory = value;
                    });
                  },
                ),
              ),

              const SizedBox(width: 8),

              IconButton(
                onPressed: () {
                  setState(() {
                    isBookmarkSelected = !isBookmarkSelected;
                    importantDates = false;
                  });
                },
                icon: Icon(
                  isBookmarkSelected ? Icons.bookmark : Icons.bookmark_border,
                  color: isBookmarkSelected
                      ? const Color(0xAFB54F71)
                      : Colors.white,
                ),
                tooltip: 'Bookmarks',
              ),

              IconButton(
                onPressed: () {
                  setState(() {
                    importantDates = !importantDates;
                    isBookmarkSelected = false;
                    selectedCategory = null;
                  });
                },
                icon: Icon(
                  importantDates
                      ? Icons.calendar_month
                      : Icons.calendar_month_outlined,
                  color: importantDates
                      ? const Color(0xAFB54F71)
                      : Colors.white,
                ),
                tooltip: 'Important Date',
              ),
            ],
          ),

          const SizedBox(height: 20),

          Expanded(
            child:
                selectedCategory == null &&
                    !isBookmarkSelected &&
                    !importantDates
                ? filterCourses.isEmpty
                      ? const Center(child: Text('No Courses found'))
                      : ListView.builder(
                          itemCount: filterCourses.length,
                          itemBuilder: (context, index) {
                            final course = filterCourses[index];

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: CourseItem(
                                course: course,
                                onDelete: () => widget.onDelete(course),
                                onOpen: () => widget.onOpen(course),
                              ),
                            );
                          },
                        )
                : filterNotes.isEmpty
                ? const Center(child: Text('No Notes Found'))
                : ListView.builder(
                    itemCount: filterNotes.length,
                    itemBuilder: (context, index) {
                      final note = filterNotes[index];

                      final course = widget.courses.firstWhere(
                        (course) => course.notes.contains(note),
                      );

                      return Card(
                        child: ListTile(
                          title: Text(note.title),
                          subtitle: Text('${course.title} / ${note.category}'),
                          leading: Icon(
                            note.isBookmarked ? Icons.bookmark : Icons.note,
                          ),
                          trailing: importantDates
                              ? Text(
                                  '${note.event!.day}/${note.event!.month}/${note.event!.year}',
                                )
                              : null,
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
