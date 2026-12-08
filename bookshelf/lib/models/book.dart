enum ReadingStatus { planned, reading, finished }

class Book {
  final String title;
  final String author;
  final int year;

  const Book({
    required this.title,
    required this.author,
    required this.year,
  });
}