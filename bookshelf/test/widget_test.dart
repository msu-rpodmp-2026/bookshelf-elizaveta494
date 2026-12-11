import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bookshelf/screens/home_screen.dart';

void main() {
  testWidgets('Проверка отображения заголовка и списка книг', (
    WidgetTester tester,
  ) async {
    // Собираем виджет HomeScreen
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));

    // Проверяем, что заголовок содержит "Моя библиотека (3)"
    expect(find.text('Моя библиотека (3)'), findsOneWidget);

    // Проверяем, что в списке есть хотя бы одна демонстрационная книга
    expect(find.text('Мастер и Маргарита'), findsOneWidget);
  });
}
