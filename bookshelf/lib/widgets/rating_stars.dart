import 'package:flutter/material.dart';

class RatingStars extends StatelessWidget {
  final double rating; // 0..5
  final ValueChanged<double>? onChanged;

  const RatingStars({super.key, required this.rating, this.onChanged});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      label: 'Оценка ${rating.round()} из 5',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(5, (i) {
          final filled = i < rating.round();
          return IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            icon: Icon(
              filled ? Icons.star : Icons.star_border,
              color: filled ? Colors.amber : colors.outline,
              size: 28,
            ),
            onPressed: onChanged == null
                ? null
                : () {
                    final newRating = (i + 1).toDouble();
                    // Повторное нажатие на текущую оценку сбрасывает в 0
                    onChanged!(newRating == rating ? 0 : newRating);
                  },
          );
        }),
      ),
    );
  }
}
