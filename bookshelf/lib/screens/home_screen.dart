import 'package:flutter/material.dart';

import '../models/book.dart';
import '../widgets/book_card.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onToggleTheme; // <--- Добавили переменную для кнопки темы

  const HomeScreen({
    super.key,
    required this.onToggleTheme,
  }); // <--- Обновили конструктор

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Book> _books = const [
    Book(
      title: 'Мастер и Маргарита',
      author: 'М. Булгаков',
      year: 1967,
      pages: 480,
      rating: 4.8,
      genres: {'Роман', 'Мистика'},
      status: ReadingStatus.finished,
    ),
    Book(
      title: 'Война и мир',
      author: 'Л. Толстой',
      year: 1869,
      pages: 1300,
      rating: 4.5,
      genres: {'Роман-эпопея'},
      status: ReadingStatus.reading,
    ),
    Book(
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
          // Вот та самая кнопка переключения темы
          IconButton(
            icon: const Icon(Icons.brightness_6),
            onPressed: widget.onToggleTheme, // Вызываем функцию из main.dart
            tooltip: 'Сменить тему',
          ),
        ],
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
                        : DetailScreen(book: _selectedBook!),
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
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DetailScreen(book: book),
                ),
              );
            } else {
              setState(() => _selectedBook = book);
            }
          },
        );
      },
    );
  }
}
