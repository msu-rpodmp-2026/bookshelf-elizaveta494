import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

void main() async {
  print('=== Task 5: Network Error Handling ===\n');

  // Тест 1: SocketException — обращение к несуществующему хосту
  print('Test 1: SocketException (unreachable host)');
  try {
    final client = http.Client();
    final uri = Uri.https(
      'this-host-does-not-exist-xyz123.org',
      '/search.json',
      {'q': 'dart'},
    );
    final response = await client.get(uri).timeout(const Duration(seconds: 5));
    print('  -> Unexpected success: ${response.statusCode}');
    client.close();
  } on SocketException {
    print('  -> No network connection. Working with local catalog.');
  } on TimeoutException {
    print('  -> Service did not respond in time.');
  } catch (e) {
    print('  -> Other error: ${e.runtimeType}: $e');
  }
  print('');

  // Тест 2: TimeoutException — таймаут 1 мс на реальный запрос
  print('Test 2: TimeoutException (1ms timeout)');
  try {
    final client = http.Client();
    final uri = Uri.https('openlibrary.org', '/search.json', {
      'q': 'dart',
      'limit': '1',
    });
    final response = await client
        .get(uri)
        .timeout(const Duration(milliseconds: 1));
    print('  -> Unexpected success: ${response.statusCode}');
    client.close();
  } on TimeoutException {
    print('  -> Service did not respond in 1ms. Try again later.');
  } on SocketException {
    print('  -> No network connection.');
  } catch (e) {
    print('  -> Other error: ${e.runtimeType}: $e');
  }
  print('');

  // Тест 3: HttpException — неверный статус (404)
  print('Test 3: HttpException (404 bad endpoint)');
  try {
    final client = http.Client();
    final uri = Uri.https('openlibrary.org', '/nonexistent-endpoint-xyz.json');
    final response = await client.get(uri).timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) {
      throw HttpException('Open Library returned ${response.statusCode}');
    }
    client.close();
  } on HttpException catch (e) {
    print('  -> Service error: ${e.message}');
  } catch (e) {
    print('  -> Other error: ${e.runtimeType}: $e');
  }
  print('');

  // Тест 4: FormatException — битый JSON
  print('Test 4: FormatException (corrupted JSON)');
  try {
    final brokenJson = 'this is not valid json {{{';
    final parsed = jsonDecode(brokenJson) as Map<String, dynamic>;
    print('  -> Unexpected success: $parsed');
  } on FormatException {
    print('  -> Service returned data in unexpected format.');
  } catch (e) {
    print('  -> Other error: ${e.runtimeType}: $e');
  }
  print('');

  // Тест 5: успешный запрос для сравнения
  print('Test 5: Normal search (success)');
  try {
    final client = http.Client();
    final uri = Uri.https('openlibrary.org', '/search.json', {
      'q': 'dart',
      'limit': '2',
    });
    final response = await client.get(uri).timeout(const Duration(seconds: 10));
    final json =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    final docs = (json['docs'] as List?) ?? const [];
    print('  -> Found: ${docs.length} books');
    for (final d in docs.take(2)) {
      print('     - ${d['title']}');
    }
    client.close();
  } catch (e) {
    print('  -> Error: $e');
  }

  print('\nDone.');
}
