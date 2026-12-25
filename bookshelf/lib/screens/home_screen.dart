import 'package:flutter/material.dart';

import '../models/book.dart';
import '../widgets/book_card.dart';
import 'detail_screen.dart';
import '../app_routes.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;
  final List<Book> books;

  const HomeScreen({
    super.key,
    required this.onToggleTheme,
    required this.books,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Список книг приходит снаружи (из MainScreen)
  List<Book> get _books => widget.books;

  Book? _selectedBook;
  bool _isGrid = false;

  Future<void> _openDetail(Book book) async {
    final result = await Navigator.of(context)
        .pushNamed<Object?>(AppRoutes.detail, arguments: book);

    if (!mounted) return;

    switch (result) {
      case Book updated:
        setState(() {
          final index = _books.indexOf(book);
          if (index != -1) _books[index] = updated;
        });
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Изменения сохранены')));
      case 'deleted':
        _removeBook(book);
      default:
        break;
    }
  }

  // Задание 3: удаление книги с возможностью отмены
  void _removeBook(Book book) {
    final index = _books.indexOf(book);
    if (index == -1) return;

    setState(() => _books.removeAt(index));
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('«${book.title}» удалена'),
        action: SnackBarAction(
          label: 'Отменить',
          onPressed: () {
            final safeIndex = index.clamp(0, _books.length);
            setState(() => _books.insert(safeIndex, book));
          },
        ),
      ),
    );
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
                            onBookUpdated: (updatedBook) {
                              setState(() {
                                final index = _books.indexOf(_selectedBook!);
                                if (index != -1) {
                                  _books[index] = updatedBook;
                                  _selectedBook = updatedBook;
                                }
                              });
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Изменения сохранены'),
                                ),
                              );
                            },
                            onBookDeleted: (bookToDelete) {
                              setState(() {
                                _books.remove(bookToDelete);
                                _selectedBook = null;
                              });
                              _removeBook(bookToDelete);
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
          // Сохраняем мессенджер до await — это убирает предупреждение
          final messenger = ScaffoldMessenger.of(context);
          final result = await Navigator.pushNamed(
            context,
            AppRoutes.edit,
            arguments: null,
          );
          if (!mounted) return;
          if (result is Book) {
            setState(() => _books.add(result));
            messenger.hideCurrentSnackBar();
            messenger.showSnackBar(
              SnackBar(content: Text('«${result.title}» добавлена')),
            );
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
