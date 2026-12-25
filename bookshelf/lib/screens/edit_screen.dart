import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/book.dart';
import '../widgets/rating_stars.dart';

class EditScreen extends StatefulWidget {
  final Book? book;

  const EditScreen({super.key, this.book});

  @override
  State<EditScreen> createState() => _EditScreenState();
}

class _EditScreenState extends State<EditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  final _yearController = TextEditingController();
  final _pagesController = TextEditingController();
  final _genresController = TextEditingController();
  final _notesController = TextEditingController();

  final _authorFocus = FocusNode();
  final _yearFocus = FocusNode();
  final _pagesFocus = FocusNode();
  final _genresFocus = FocusNode();
  final _notesFocus = FocusNode();

  ReadingStatus _status = ReadingStatus.planned;
  double _rating = 0;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final b = widget.book;
    if (b != null) {
      _titleController.text = b.title;
      _authorController.text = b.author;
      _yearController.text = b.year.toString();
      _pagesController.text = b.pages.toString();
      _genresController.text = b.genres.join(', ');
      _notesController.text = b.notes;
      _status = b.status;
      _rating = b.rating;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _yearController.dispose();
    _pagesController.dispose();
    _genresController.dispose();
    _notesController.dispose();
    _authorFocus.dispose();
    _yearFocus.dispose();
    _pagesFocus.dispose();
    _genresFocus.dispose();
    _notesFocus.dispose();
    super.dispose();
  }

  Book _buildBook() {
    final genres = _genresController.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toSet();

    return Book(
      id: widget.book?.id ?? DateTime.now().millisecondsSinceEpoch,
      title: _titleController.text.trim(),
      author: _authorController.text.trim(),
      year: int.tryParse(_yearController.text) ?? 0,
      pages: int.tryParse(_pagesController.text) ?? 0,
      rating: _rating,
      genres: genres,
      status: _status,
      coverUrl: widget.book?.coverUrl,
      notes: _notesController.text.trim(),
      isFavorite: widget.book?.isFavorite ?? false,
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final book = _buildBook();
      await Future<void>.delayed(const Duration(milliseconds: 300));
      if (!mounted) return;
      Navigator.of(context).pop(book);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentYear = DateTime.now().year;
    final isEdit = widget.book != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Редактирование' : 'Новая книга'),
        actions: [
          IconButton(
            tooltip: 'Сохранить',
            icon: const Icon(Icons.save),
            onPressed: _saving ? null : _save,
          ),
        ],
      ),
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => FocusScope.of(context).unfocus(),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Название'),
                textInputAction: TextInputAction.next,
                onFieldSubmitted: (_) => _authorFocus.requestFocus(),
                validator: (v) {
                  if (v == null || v.trim().length < 2) {
                    return 'Введите название (не менее 2 символов)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _authorController,
                focusNode: _authorFocus,
                decoration: const InputDecoration(labelText: 'Автор'),
                textInputAction: TextInputAction.next,
                onFieldSubmitted: (_) => _yearFocus.requestFocus(),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Введите автора';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _yearController,
                focusNode: _yearFocus,
                decoration: const InputDecoration(labelText: 'Год издания'),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(4),
                ],
                textInputAction: TextInputAction.next,
                onFieldSubmitted: (_) => _pagesFocus.requestFocus(),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Введите год';
                  final year = int.tryParse(v);
                  if (year == null) return 'Введите число';
                  if (year < 1450 || year > currentYear + 1) {
                    return 'Год от 1450 до ${currentYear + 1}';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _pagesController,
                focusNode: _pagesFocus,
                decoration: const InputDecoration(
                  labelText: 'Количество страниц',
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(5),
                ],
                textInputAction: TextInputAction.next,
                onFieldSubmitted: (_) => _genresFocus.requestFocus(),
                validator: (v) {
                  if (v == null || v.isEmpty) {
                    return 'Введите количество страниц';
                  }
                  final pages = int.tryParse(v);
                  if (pages == null || pages <= 0 || pages > 10000) {
                    return 'От 1 до 10000';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _genresController,
                focusNode: _genresFocus,
                decoration: const InputDecoration(
                  labelText: 'Жанры (через запятую)',
                ),
                textInputAction: TextInputAction.next,
                onFieldSubmitted: (_) => _notesFocus.requestFocus(),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<ReadingStatus>(
                initialValue: _status,
                decoration: const InputDecoration(labelText: 'Состояние'),
                items: ReadingStatus.values.map((s) {
                  return DropdownMenuItem(
                    value: s,
                    child: Text(_statusLabel(s)),
                  );
                }).toList(),
                onChanged: (v) {
                  if (v != null) {
                    setState(() => _status = v);
                  }
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Text('Оценка:'),
                  const SizedBox(width: 8),
                  RatingStars(
                    rating: _rating,
                    onChanged: (v) => setState(() => _rating = v),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                focusNode: _notesFocus,
                decoration: const InputDecoration(labelText: 'Заметки'),
                maxLines: 4,
                maxLength: 500,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save),
                label: Text(_saving ? 'Сохранение...' : 'Сохранить'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _statusLabel(ReadingStatus s) {
    switch (s) {
      case ReadingStatus.planned:
        return 'В планах';
      case ReadingStatus.reading:
        return 'Читаю';
      case ReadingStatus.finished:
        return 'Прочитано';
    }
  }
}
