import 'package:flutter/material.dart';

import 'models/book.dart';
import 'screens/main_screen.dart';
import 'screens/detail_screen.dart';
import 'screens/edit_screen.dart';
import 'screens/about_screen.dart';

abstract final class AppRoutes {
  static const main = '/';
  static const detail = '/book';
  static const edit = '/book/edit';
  static const search = '/search';
  static const about = '/about';

  static Route<dynamic>? generate(RouteSettings settings) =>
      switch (settings.name) {
        main => MaterialPageRoute(
          builder: (_) => MainScreen(onToggleTheme: _dummyToggle),
        ),
        detail => MaterialPageRoute<Object>(
          builder: (_) => DetailScreen(book: settings.arguments as Book),
          settings: settings,
        ),
        edit => MaterialPageRoute<Book>(
          builder: (_) => EditScreen(book: settings.arguments as Book?),
          fullscreenDialog: true,
        ),
        about => MaterialPageRoute(builder: (_) => const AboutScreen()),
        _ => null,
      };
}

void _dummyToggle() {}
