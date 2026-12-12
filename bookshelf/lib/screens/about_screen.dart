import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('О программе')),
    body: const Center(
      child: Text('BookShelf v1.0\nРазработано в рамках курса'),
    ),
  );
}
