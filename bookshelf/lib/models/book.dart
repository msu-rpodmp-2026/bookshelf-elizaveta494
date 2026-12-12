enum ReadingStatus { planned, reading, finished }

class Book {
  final String title;
  final String author;
  final int year;
  final int pages;
  final double rating;
  final Set<String> genres;
  final ReadingStatus status;
  final String? coverUrl;

  const Book({
    required this.title,
    required this.author,
    required this.year,
    this.pages = 0,
    this.rating = 0.0,
    this.genres = const {},
    this.status = ReadingStatus.planned,
    this.coverUrl,
  });

  Book copyWith({ReadingStatus? status}) {
    return Book(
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
