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
  final String notes;
  final bool isFavorite;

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
    this.notes = '',
    this.isFavorite = false,
  });

  Book copyWith({
    int? id,
    String? title,
    String? author,
    int? year,
    int? pages,
    double? rating,
    Set<String>? genres,
    ReadingStatus? status,
    String? coverUrl,
    String? notes,
    bool? isFavorite,
  }) {
    return Book(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      year: year ?? this.year,
      pages: pages ?? this.pages,
      rating: rating ?? this.rating,
      genres: genres ?? this.genres,
      status: status ?? this.status,
      coverUrl: coverUrl ?? this.coverUrl,
      notes: notes ?? this.notes,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
