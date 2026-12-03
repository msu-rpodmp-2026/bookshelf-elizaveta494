import 'package:bookshelf_console/services/open_library_service.dart';

void main() async {
  print('=== Task 4: Open Library Search ===\n');

  final service = OpenLibraryService();

  try {
    print('Searching for "dart programming"...');
    final books = await service.search('dart programming', limit: 5);

    print('Found: ${books.length} books\n');

    for (int i = 0; i < books.length; i++) {
      final b = books[i];
      print(
        '${i + 1}. "${b.title}" - ${b.author}, ${b.year}, ${b.pages} pages',
      );
      print('   Genres: ${b.genres.join(', ')}');
      print('');
    }
  } catch (e) {
    print('Error: $e');
  } finally {
    service.dispose();
  }
}
