import 'package:flutter/material.dart';

import '../models/book.dart';
import '../repositories/book_repository.dart';
import '../widgets/book_card.dart';
import 'detail_screen.dart';
import '../app_routes.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;
  final List<Book> books;
  final VoidCallback onReload;
  final BookRepository repository;

  const HomeScreen({
    super.key,
    required this.onToggleTheme,
    required this.books,
    required this.onReload,
    required this.repository,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Book> get _books => widget.books;

  Book? _selectedBook;
  bool _isGrid = false;

  Future<void> _openDetail(Book book) async {
    final result = await Navigator.of(context)
        .pushNamed<Object?>(AppRoutes.detail, arguments: book);

    if (!mounted) return;

    switch (result) {
      case Book updated:
        await widget.repository.update(updated);
        widget.onReload();
      case 'deleted':
        await widget.repository.delete(book.id);
        widget.onReload();
      default:
        break;
    }
  }

  Future<void> _removeBook(Book book) async {
    await widget.repository.delete(book.id);
    widget.onReload();
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('«${book.title}» удалена')));
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    debugPrint(
      'Размер экрана: ${size.width}x${size.height}, Ориентация: ${MediaQuery.orientationOf(context)}',
    );

    return Scaffold(
      appBar: AppBar(
        title: Text('Моя библиотека (${_books.length})'),
        actions: [
          IconButton(
            icon: Icon(_isGrid ? Icons.view_list : Icons.grid_view),
            onPressed: () => setState(() => _isGrid = !_isGrid),
            tooltip: 'Список / Плитка',
          ),
          IconButton(
            icon: const Icon(Icons.brightness_6),
            onPressed: widget.onToggleTheme,
            tooltip: 'Сменить тему',
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Text(
                    'BookShelf',
                    style: TextStyle(color: Colors.white, fontSize: 24),
                  ),
                  Text(
                    'Книг в каталоге: ${_books.length}',
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.file_upload),
              title: const Text('Импорт из файла'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context)
                    .showSnackBar(const SnackBar(content: Text('Импорт')));
              },
            ),
            ListTile(
              leading: const Icon(Icons.file_download),
              title: const Text('Экспорт в файл'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context)
                    .showSnackBar(const SnackBar(content: Text('Экспорт')));
              },
            ),
            ListTile(
              leading: const Icon(Icons.info),
              title: const Text('О программе'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, AppRoutes.about);
              },
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth >= 700) {
              return Row(
                children: [
                  SizedBox(width: 320, child: _buildBookList()),
                  const VerticalDivider(width: 1),
                  Expanded(
                    child: _selectedBook == null
                        ? const Center(
                            child: Text('Выберите книгу из списка слева'),
                          )
                        : DetailScreen(
                            book: _selectedBook!,
                            onBookUpdated: (updatedBook) async {
                              await widget.repository.update(updatedBook);
                              widget.onReload();
                              setState(() => _selectedBook = updatedBook);
                            },
                            onBookDeleted: (bookToDelete) async {
                              await widget.repository.delete(bookToDelete.id);
                              widget.onReload();
                              setState(() => _selectedBook = null);
                            },
                          ),
                  ),
                ],
              );
            }
            return _buildBookList();
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Добавить книгу',
        onPressed: () async {
          final result = await Navigator.pushNamed(
            context,
            AppRoutes.edit,
            arguments: null,
          );
          if (!mounted) return;
          if (result is Book) {
            await widget.repository.insert(result);
            widget.onReload();
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBookList() {
    if (_isGrid) {
      return GridView.builder(
        padding: const EdgeInsets.all(8),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 220,
          childAspectRatio: 0.75,
        ),
        itemCount: _books.length,
        itemBuilder: (context, index) {
          final book = _books[index];
          return BookCard(
            key: ValueKey(book.id),
            book: book,
            showOpacity: true,
            onTap: () => _handleTap(book),
            onDismissed: () => _removeBook(book),
          );
        },
      );
    }

    return ListView.builder(
      itemCount: _books.length,
      itemBuilder: (context, index) {
        final book = _books[index];
        return BookCard(
          key: ValueKey(book.id),
          book: book,
          showOpacity: true,
          onTap: () => _handleTap(book),
          onDismissed: () => _removeBook(book),
        );
      },
    );
  }

  void _handleTap(Book book) {
    if (MediaQuery.sizeOf(context).width < 700) {
      _openDetail(book);
    } else {
      setState(() => _selectedBook = book);
    }
  }
}
