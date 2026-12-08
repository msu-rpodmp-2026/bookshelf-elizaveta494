import 'package:flutter/material.dart';
import '../models/book.dart';
import '../widgets/book_tile.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  final List<Book> books = const [
    Book(title: 'Мастер и Маргарита', author: 'М. Булгаков', year: 1967),
    Book(title: 'Война и мир', author: 'Л. Толстой', year: 1869),
    Book(title: '1984', author: 'Дж. Оруэлл', year: 1949),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Моя библиотека (${books.length})'),
      ),
      body: books.isEmpty
          ? const Center(child: Text('Каталог пуст'))
          : ListView.builder(
              itemCount: books.length,
              itemBuilder: (context, index) => BookTile(book: books[index]),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Скоро будет')),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}