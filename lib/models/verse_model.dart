class VerseModel {
  final String bookName;
  final int bookNumber;
  final int chapter;
  final int verse;
  final String text;
  final String language;

  const VerseModel({
    required this.bookName,
    required this.bookNumber,
    required this.chapter,
    required this.verse,
    required this.text,
    required this.language,
  });

  String get reference => '$bookName $chapter:$verse';

  factory VerseModel.fromMap(Map<String, dynamic> map, String language) {
    return VerseModel(
      bookName: map['book_name'] as String? ?? '',
      bookNumber: map['book_number'] as int? ?? 0,
      chapter: map['chapter'] as int? ?? 0,
      verse: map['verse'] as int? ?? 0,
      text: map['text'] as String? ?? '',
      language: language,
    );
  }
}
