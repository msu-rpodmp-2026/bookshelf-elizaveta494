import 'package:flutter/material.dart';

import '../models/book.dart';

class BookCard extends StatefulWidget {
  final Book book;
  final VoidCallback? onTap;
  final VoidCallback? onDismissed;
  final bool showOpacity;

  const BookCard({
    super.key,
    required this.book,
    this.onTap,
    this.onDismissed,
    this.showOpacity = false,
  });

  @override
  State<BookCard> createState() => _BookCardState();
}

class _BookCardState extends State<BookCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final card = AnimatedOpacity(
      duration: const Duration(milliseconds: 300),
      opacity:
          widget.showOpacity && widget.book.status == ReadingStatus.finished
          ? 0.6
          : 1.0,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: _pressed
              ? colors.primaryContainer
              : colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12),
        ),
        child: InkWell(
          onTap: () {
            setState(() => _pressed = !_pressed);
            widget.onTap?.call();
          },
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Hero(
                  tag: 'cover_${widget.book.id}',
                  child: SizedBox(
                    width: 56,
                    height: 84,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: widget.book.coverUrl != null
                          ? Image.network(
                              widget.book.coverUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Container(
                                    color: colors.surfaceContainerHighest,
                                    child: Icon(
                                      Icons.book,
                                      color: colors.primary,
                                    ),
                                  ),
                            )
                          : Container(
                              color: colors.surfaceContainerHighest,
                              child: Icon(Icons.book, color: colors.primary),
                            ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.book.title,
                        style: theme.textTheme.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.book.author,
                        style: theme.textTheme.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          Chip(
                            label: Text('${widget.book.year}'),
                            visualDensity: VisualDensity.compact,
                          ),
                          Chip(
                            label: Text(
                              widget.book.status == ReadingStatus.finished
                                  ? 'Прочитана'
                                  : widget.book.status == ReadingStatus.reading
                                  ? 'Читаю'
                                  : 'В планах',
                            ),
                            visualDensity: VisualDensity.compact,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    // Оборачиваем в Dismissible, если передан onDismissed
    if (widget.onDismissed == null) return card;

    return Dismissible(
      key: ValueKey(widget.book.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (direction) async {
        return await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('Удалить книгу?'),
                content: Text('Удалить "${widget.book.title}"?'),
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
            ) ??
            false;
      },
      onDismissed: (_) => widget.onDismissed!.call(),
      child: card,
    );
  }
}
