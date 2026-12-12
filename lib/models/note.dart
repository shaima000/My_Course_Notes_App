// ignore: must_be_immutable
class Note {
  String title;
  String body;
  String category;
  DateTime date; // when was it edited or created
  DateTime? event; // optional // important dates
  bool isBookmarked;

  Note({
    required this.title,
    required this.body,
    required this.category,
    DateTime? date,
    this.isBookmarked = false,
    this.event,
  }) : date = date ?? DateTime.now();
}
