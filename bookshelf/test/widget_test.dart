import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bookshelf/models/book.dart';
import 'package:bookshelf/repositories/book_repository.dart';
import 'package:bookshelf/screens/home_screen.dart';

class _FakeRepo implements BookRepository {
  @override
  Future<List<Book>> findAll({String? query, ReadingStatus? status}) async =>
      [];
  @override
  Future<Book?> findByID(int id) async => null;
  @override
  Future<Book> insert(Book book) async => book;
  @override
  Future<void> update(Book book) async {}
  @override
  Future<void> delete(int id) async {}
  @override
  Future<int> count() async => 0;
  @override
  Future<Map<ReadingStatus, int>> statistics() async => {};
  @override
  Future<void> close() async {}
}

void main() {
  testWidgets('Проверка заголовка', (tester) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final books = [
      const Book(id: 1, title: 'Тестовая книга', author: 'Автор', year: 2020),
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: HomeScreen(
          onToggleTheme: () {},
          books: books,
          onReload: () {},
          repository: _FakeRepo(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Моя библиотека (1)'), findsOneWidget);
  });
}
