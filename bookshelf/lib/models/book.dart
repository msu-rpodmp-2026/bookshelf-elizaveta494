enum ReadingStatus { planned, reading, finished }

class Book {
  final int id;
  final String title;
  final String author;
  final int year;
  final int pages;
  final double rating;
  final Set<String> genres;
  final ReadingStatus status;
  final String? coverUrl;

  const Book({
    this.id = 0,
    required this.title,
    required this.author,
    required this.year,
    this.pages = 0,
    this.rating = 0.0,
    this.genres = const {},
    this.status = ReadingStatus.planned,
    this.coverUrl,
  });

  Book copyWith({int? id, ReadingStatus? status}) {
    return Book(
      id: id ?? this.id,
      title: title,
      author: author,
      year: year,
      pages: pages,
      rating: rating,
      genres: genres,
      status: status ?? this.status,
      coverUrl: coverUrl,
    );
  }
}
