import 'package:flutter/material.dart';

import '../models/book.dart';
import '../repositories/book_repository.dart';
import '../repositories/sqflite_book_repository.dart';
import 'home_screen.dart';
import 'search_screen.dart';
import 'stats_screen.dart';

class MainScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;

  const MainScreen({super.key, required this.onToggleTheme});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  final BookRepository _repo = SqfliteBookRepository();
  late Future<List<Book>> _booksFuture;

  @override
  void initState() {
    super.initState();
    _booksFuture = _loadBooks();
  }

  Future<List<Book>> _loadBooks() async {
    final list = await _repo.findAll();
    if (list.isEmpty) {
      await _repo.insert(
        const Book(
          title: 'Мастер и Маргарита',
          author: 'М. Булгаков',
          year: 1967,
          pages: 480,
          rating: 4.8,
          genres: {'Роман', 'Мистика'},
          status: ReadingStatus.finished,
        ),
      );
      await _repo.insert(
        const Book(
          title: 'Война и мир',
          author: 'Л. Толстой',
          year: 1869,
          pages: 1300,
          rating: 4.5,
          genres: {'Роман-эпопея'},
          status: ReadingStatus.reading,
        ),
      );
      await _repo.insert(
        const Book(
          title: '1984',
          author: 'Дж. Оруэлл',
          year: 1949,
          pages: 320,
          rating: 4.7,
          genres: {'Антиутопия'},
          status: ReadingStatus.planned,
        ),
      );
      return _repo.findAll();
    }
    return list;
  }

  void _reload() {
    setState(() => _booksFuture = _loadBooks());
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Book>>(
      future: _booksFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Ошибка: ${snapshot.error}'),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _reload,
                    child: const Text('Повторить'),
                  ),
                ],
              ),
            ),
          );
        }
        final books = snapshot.data ?? [];
        return Scaffold(
          body: IndexedStack(
            index: _currentIndex,
            children: [
              HomeScreen(
                onToggleTheme: widget.onToggleTheme,
                books: books,
                onReload: _reload,
                repository: _repo,
              ),
              const SearchScreen(),
              StatsScreen(books: books),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _currentIndex,
            onDestinationSelected: (i) => setState(() => _currentIndex = i),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.library_books),
                label: 'Библиотека',
              ),
              NavigationDestination(icon: Icon(Icons.search), label: 'Поиск'),
              NavigationDestination(
                icon: Icon(Icons.insights),
                label: 'Статистика',
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _repo.close();
    super.dispose();
  }
}
