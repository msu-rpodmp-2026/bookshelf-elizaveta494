import 'package:flutter/material.dart';

import '../models/book.dart';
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

  // Генерируем книги один раз здесь, чтобы оба экрана видели один и тот же список
  final List<Book> _books = List.generate(
    5000,
    (i) => Book(
      id: i + 1,
      title: 'Книга №${i + 1}',
      author: 'Автор ${i % 10 + 1}',
      year: 1900 + (i % 120),
      pages: 100 + (i % 500),
      rating: 3.0 + (i % 3),
      status: ReadingStatus.values[i % 3],
      genres: {'Жанр ${i % 5 + 1}'},
    ),
  );

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      HomeScreen(onToggleTheme: widget.onToggleTheme, books: _books),
      const SearchScreen(),
      StatsScreen(books: _books),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() => _currentIndex = index);
        },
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
  }
}
