import 'package:flutter/material.dart';

import '../models/book.dart';

class DetailScreen extends StatelessWidget {
  final Book book;

  const DetailScreen({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('О книге')),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Stack с обложкой и меткой года
            Stack(
              children: [
                Container(
                  height: 250,
                  width: double.infinity,
                  color: colors.surfaceContainerHighest,
                  child: Icon(
                    Icons.book,
                    size: 100,
                    color: colors.primary.withValues(alpha: 0.5),
                  ),
                ),
                Positioned(
                  top: 16,
                  right: 16,
                  child: Chip(
                    label: Text('${book.year}'),
                    backgroundColor: colors.secondaryContainer,
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 2. Название и автор
                  Text(book.title, style: theme.textTheme.headlineSmall),
                  const SizedBox(height: 8),
                  Text(
                    book.author,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Метки жанров
                  Wrap(
                    spacing: 8,
                    children: book.genres
                        .map((genre) => Chip(label: Text(genre)))
                        .toList(),
                  ),
                  const SizedBox(height: 24),
                  // 3. Характеристики
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildInfoColumn(context, '${book.pages}', 'стр.'),
                      _buildInfoColumn(
                        context,
                        (book.pages / 50).toStringAsFixed(1),
                        'часов',
                      ),
                      _buildInfoColumn(context, '${book.rating}', 'оценка'),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // 4. Описание
                  Text('Описание', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text(
                    'Это захватывающая книга, которая оставит след в вашей душе. '
                    'Подробное описание будет добавлено позже.',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 32),
                  // 5. Кнопки
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.check),
                          label: const Text('Отметить прочитанной'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.edit),
                          label: const Text('Редактировать'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoColumn(BuildContext context, String value, String label) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(label, style: theme.textTheme.bodySmall),
      ],
    );
  }
}
