// ignore: must_be_immutable
class Note {
  final String? id;
  final String title;
  final String body;
  final String category;
  DateTime date; // when was it edited or created
  DateTime? event; // optional // important dates
  bool isBookmarked;

  Note({
    this.id,
    required this.title,
    required this.body,
    required this.category,
    DateTime? date,
    this.isBookmarked = false,
    this.event,
  }) : date = date ?? DateTime.now();

  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      id: json['id'],
      title: json['title'],
      body: json['body'],
      category: json['category'],
      date: DateTime.parse(json['created_at']),
      isBookmarked: json['is_bookmarked'],
      event: json['event'] == null ? null : DateTime.parse(json['event']),
    );
  }
}
