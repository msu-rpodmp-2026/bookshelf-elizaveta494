import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bookshelf/models/book.dart';
import 'package:bookshelf/screens/home_screen.dart';

void main() {
  testWidgets('Проверка отображения заголовка и списка книг', (
    WidgetTester tester,
  ) async {
    // Задаём большой размер окна, чтобы карточки не переполнялись
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final books = [
      const Book(id: 1, title: 'Тестовая книга', author: 'Автор', year: 2020),
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: HomeScreen(onToggleTheme: () {}, books: books),
      ),
    );

    // Ждём отрисовки (но не бесконечно)
    await tester.pump();

    expect(find.text('Моя библиотека (1)'), findsOneWidget);
  });
}
