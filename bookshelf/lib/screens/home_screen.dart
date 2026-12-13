import 'package:flutter/material.dart';

import '../models/book.dart';
import '../widgets/book_card.dart';
import 'detail_screen.dart';
import '../app_routes.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;

  const HomeScreen({super.key, required this.onToggleTheme});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Book> _books = [
    const Book(
      title: 'Мастер и Маргарита',
      author: 'М. Булгаков',
      year: 1967,
      pages: 480,
      rating: 4.8,
      genres: {'Роман', 'Мистика'},
      status: ReadingStatus.finished,
    ),
    const Book(
      title: 'Война и мир',
      author: 'Л. Толстой',
      year: 1869,
      pages: 1300,
      rating: 4.5,
      genres: {'Роман-эпопея'},
      status: ReadingStatus.reading,
    ),
    const Book(
      title: '1984',
      author: 'Дж. Оруэлл',
      year: 1949,
      pages: 320,
      rating: 4.7,
      genres: {'Антиутопия'},
      status: ReadingStatus.planned,
    ),
  ];

  Book? _selectedBook;

  // --- Мобильный режим: открытие деталей с ожиданием результата ---
  Future<void> _openDetail(Book book) async {
    final result = await Navigator.of(context)
        .pushNamed<Object?>(AppRoutes.detail, arguments: book);

    if (!mounted) return;

    switch (result) {
      case Book updated:
        setState(() {
          final index = _books.indexOf(book);
          if (index != -1) _books[index] = updated;
        });
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Изменения сохранены')));
      case 'deleted':
        setState(() => _books.remove(book));
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('«${book.title}» удалена')));
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    debugPrint(
      'Размер экрана: ${size.width}x${size.height}, Ориентация: ${MediaQuery.orientationOf(context)}',
    );

    return Scaffold(
      appBar: AppBar(
        title: Text('Моя библиотека (${_books.length})'),
        actions: [
          IconButton(
            icon: const Icon(Icons.brightness_6),
            onPressed: widget.onToggleTheme,
            tooltip: 'Сменить тему',
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Text(
                    'BookShelf',
                    style: TextStyle(color: Colors.white, fontSize: 24),
                  ),
                  Text(
                    'Книг в каталоге: ${_books.length}',
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.file_upload),
              title: const Text('Импорт из файла'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context)
                    .showSnackBar(const SnackBar(content: Text('Импорт')));
              },
            ),
            ListTile(
              leading: const Icon(Icons.file_download),
              title: const Text('Экспорт в файл'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context)
                    .showSnackBar(const SnackBar(content: Text('Экспорт')));
              },
            ),
            ListTile(
              leading: const Icon(Icons.info),
              title: const Text('О программе'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, AppRoutes.about);
              },
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth >= 700) {
              return Row(
                children: [
                  SizedBox(width: 320, child: _buildBookList()),
                  const VerticalDivider(width: 1),
                  Expanded(
                    child: _selectedBook == null
                        ? const Center(
                            child: Text('Выберите книгу из списка слева'),
                          )
                        : DetailScreen(
                            book: _selectedBook!,
                            // --- Колбэк для обновления (Задание преподавателя) ---
                            onBookUpdated: (updatedBook) {
                              setState(() {
                                final index = _books.indexOf(_selectedBook!);
                                if (index != -1) {
                                  _books[index] = updatedBook;
                                  _selectedBook =
                                      updatedBook; // Обновляем выбранную
                                }
                              });
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Изменения сохранены'),
                                ),
                              );
                            },
                            // --- Колбэк для удаления (Задание преподавателя) ---
                            onBookDeleted: (bookToDelete) {
                              setState(() {
                                _books.remove(bookToDelete);
                                _selectedBook = null; // Очищаем правую панель
                              });
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '«${bookToDelete.title}» удалена',
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              );
            }
            return _buildBookList();
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text('Скоро будет')));
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBookList() {
    return ListView.builder(
      itemCount: _books.length,
      itemBuilder: (context, index) {
        final book = _books[index];
        return BookCard(
          book: book,
          onTap: () {
            if (MediaQuery.sizeOf(context).width < 700) {
              _openDetail(book);
            } else {
              setState(() => _selectedBook = book);
            }
          },
        );
      },
    );
  }
}
