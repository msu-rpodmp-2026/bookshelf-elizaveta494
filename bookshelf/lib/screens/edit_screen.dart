import 'package:flutter/material.dart';

import '../models/book.dart';

class EditScreen extends StatefulWidget {
  final Book? book;

  const EditScreen({super.key, this.book});

  @override
  State<EditScreen> createState() => _EditScreenState();
}

class _EditScreenState extends State<EditScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _authorController;
  late TextEditingController _yearController;
  late TextEditingController _pagesController;
  late TextEditingController _ratingController;
  late ReadingStatus _status;

  @override
  void initState() {
    super.initState();
    // Заполняем поля данными книги (или пустыми, если книги нет)
    final book = widget.book;
    _titleController = TextEditingController(text: book?.title ?? '');
    _authorController = TextEditingController(text: book?.author ?? '');
    _yearController = TextEditingController(text: book?.year.toString() ?? '');
    _pagesController = TextEditingController(
      text: book?.pages.toString() ?? '0',
    );
    _ratingController = TextEditingController(
      text: book?.rating.toString() ?? '0.0',
    );
    _status = book?.status ?? ReadingStatus.planned;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _yearController.dispose();
    _pagesController.dispose();
    _ratingController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    // Создаем обновленную книгу
    final updatedBook = Book(
      title: _titleController.text.trim(),
      author: _authorController.text.trim(),
      year: int.tryParse(_yearController.text) ?? 0,
      pages: int.tryParse(_pagesController.text) ?? 0,
      rating: double.tryParse(_ratingController.text) ?? 0.0,
      genres: widget.book?.genres ?? {},
      status: _status,
      coverUrl: widget.book?.coverUrl,
    );

    // Возвращаем результат на предыдущий экран
    Navigator.pop(context, updatedBook);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Редактирование'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _save,
            tooltip: 'Сохранить',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Название'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Введите название' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _authorController,
                decoration: const InputDecoration(labelText: 'Автор'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Введите автора' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _yearController,
                decoration: const InputDecoration(labelText: 'Год издания'),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _pagesController,
                decoration: const InputDecoration(
                  labelText: 'Количество страниц',
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _ratingController,
                decoration: const InputDecoration(labelText: 'Оценка (0-5)'),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<ReadingStatus>(
                initialValue: _status,
                decoration: const InputDecoration(labelText: 'Статус'),
                items: ReadingStatus.values.map((status) {
                  return DropdownMenuItem(
                    value: status,
                    child: Text(_statusLabel(status)),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _status = value);
                },
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.save),
                  label: const Text('Сохранить'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _statusLabel(ReadingStatus status) {
    switch (status) {
      case ReadingStatus.planned:
        return 'В планах';
      case ReadingStatus.reading:
        return 'Читаю';
      case ReadingStatus.finished:
        return 'Прочитано';
    }
  }
}
