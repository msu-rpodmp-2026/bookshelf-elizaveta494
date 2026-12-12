import 'package:flutter/material.dart';

import '../models/book.dart';

class EditScreen extends StatelessWidget {
  final Book? book;
  const EditScreen({super.key, this.book});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Редактирование')),
      body: Center(
        child: Text(
          book == null ? 'Новая книга' : 'Редактирование: ${book!.title}',
        ),
      ),
    );
  }
}
