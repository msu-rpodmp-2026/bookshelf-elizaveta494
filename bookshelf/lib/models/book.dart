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

  /// Преобразование в строку таблицы SQLite.
  Map<String, dynamic> toMap() => {
      'id': id == 0 ? null : id,
      'title': title,
      'author': author,
      'year': year,
      'pages': pages,
      'genres': genres.join(','),
      'status': status.name,
      'rating': rating,
      'cover': coverUrl,
      'notes': notes,
      'added': DateTime.now().millisecondsSinceEpoch,
    };

  /// Обратное преобразование из строки SQLite.
  factory Book.fromMap(Map<String, dynamic> m) {
    final genresStr = (m['genres'] as String?) ?? '';
    final genres = genresStr
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toSet();

    return Book(
      id: (m['id'] as int?) ?? 0,
      title: (m['title'] as String?) ?? '',
      author: (m['author'] as String?) ?? '',
      year: (m['year'] as int?) ?? 0,
      pages: (m['pages'] as int?) ?? 0,
      rating: ((m['rating'] as num?) ?? 0).toDouble(),
      genres: genres,
      status: ReadingStatus.values.firstWhere(
        (s) => s.name == (m['status'] as String?),
        orElse: () => ReadingStatus.planned,
      ),
      coverUrl: m['cover'] as String?,
      notes: (m['notes'] as String?) ?? '',
    );
  }
}
