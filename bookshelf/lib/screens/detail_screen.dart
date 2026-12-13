import 'package:flutter/material.dart';

import '../models/book.dart';
import '../app_routes.dart';

class DetailScreen extends StatelessWidget {
  final Book book;
  final Function(Book)? onBookUpdated;
  final Function(Book)? onBookDeleted;

  const DetailScreen({
    super.key,
    required this.book,
    this.onBookUpdated,
    this.onBookDeleted,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('О книге'),
        // Скрываем кнопку "назад" на широком экране (если передан колбэк)
        automaticallyImplyLeading: onBookUpdated == null,
        actions: [
          // Кнопка "Редактировать"
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              final updatedBook = await Navigator.pushNamed(
                context,
                AppRoutes.edit,
                arguments: book,
              );
              if (updatedBook != null && context.mounted) {
                if (onBookUpdated != null) {
                  onBookUpdated!(updatedBook as Book); // Режим планшета
                } else {
                  Navigator.pop(context, updatedBook); // Режим телефона
                }
              }
            },
          ),
          // Кнопка "Удалить"
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Удалить книгу?'),
                  content: Text(
                    'Вы уверены, что хотите удалить "${book.title}"?',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Отмена'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Удалить'),
                    ),
                  ],
                ),
              );

              if (confirm == true && context.mounted) {
                if (onBookDeleted != null) {
                  onBookDeleted!(book); // Режим планшета
                } else {
                  Navigator.pop(context, 'deleted'); // Режим телефона
                }
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                  Text(book.title, style: theme.textTheme.headlineSmall),
                  const SizedBox(height: 8),
                  Text(
                    book.author,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    children: book.genres
                        .map((genre) => Chip(label: Text(genre)))
                        .toList(),
                  ),
                  const SizedBox(height: 24),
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
                  Text('Описание', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text(
                    'Это захватывающая книга, которая оставит след в вашей душе. '
                    'Подробное описание будет добавлено позже.',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 32),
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
                          onPressed: () {
                            // Дублируем логику редактирования для нижней кнопки
                            Navigator.pushNamed(
                              context,
                              AppRoutes.edit,
                              arguments: book,
                            );
                          },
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
