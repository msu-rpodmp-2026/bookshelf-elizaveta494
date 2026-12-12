import 'package:flutter/material.dart';

import '../models/book.dart';
import '../app_routes.dart'; // <--- Добавлен импорт маршрутов

class DetailScreen extends StatelessWidget {
  final Book book;

  const DetailScreen({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('О книге'),
        actions: [
          // Кнопка "Редактировать"
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              // Переходим на экран редактирования и ждем результат (Book?)
              final updatedBook = await Navigator.pushNamed(
                context,
                AppRoutes.edit,
                arguments: book,
              );
              // Если вернулась обновленная книга, возвращаем ее на HomeScreen
              if (updatedBook != null && context.mounted) {
                Navigator.pop(context, updatedBook);
              }
            },
          ),
          // Кнопка "Удалить"
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () async {
              // Показываем диалог подтверждения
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

              // Если пользователь подтвердил удаление, возвращаем строку 'deleted'
              if (confirm == true && context.mounted) {
                Navigator.pop(context, 'deleted');
              }
            },
          ),
        ],
      ),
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
                  // 5. Кнопки (оставил для совместимости с заданием 3, хотя действия теперь в AppBar)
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
