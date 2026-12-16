import 'package:flutter/material.dart';

import '../models/book.dart';
import '../widgets/reading_donut.dart';

class StatsScreen extends StatelessWidget {
  final List<Book> books;

  const StatsScreen({super.key, required this.books});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    // Считаем количество книг по каждому статусу
    final data = <ReadingStatus, int>{
      ReadingStatus.planned: 0,
      ReadingStatus.reading: 0,
      ReadingStatus.finished: 0,
    };
    for (final book in books) {
      data[book.status] = (data[book.status] ?? 0) + 1;
    }

    final statusColors = {
      ReadingStatus.finished: colors.primary,
      ReadingStatus.reading: colors.tertiary,
      ReadingStatus.planned: colors.secondary,
    };
    final total = data.values.fold<int>(0, (a, b) => a + b);

    return Scaffold(
      appBar: AppBar(title: const Text('Статистика')),
      body: Center(
        child: Column(
          children: [
            const SizedBox(height: 32),
            ReadingDonut(data: data, colors: statusColors),
            const SizedBox(height: 32),
            ...data.entries.map((e) {
              final percent = total == 0 ? 0 : (e.value / total * 100).round();
              return ListTile(
                leading: CircleAvatar(
                  radius: 10,
                  backgroundColor: statusColors[e.key],
                ),
                title: Text(_label(e.key)),
                trailing: Text('${e.value} ($percent%)'),
              );
            }),
          ],
        ),
      ),
    );
  }

  String _label(ReadingStatus s) {
    switch (s) {
      case ReadingStatus.finished:
        return 'Прочитано';
      case ReadingStatus.reading:
        return 'Читаю';
      case ReadingStatus.planned:
        return 'В планах';
    }
  }
}
