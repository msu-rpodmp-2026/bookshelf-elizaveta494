import 'dart:async';

Future<String> slowTask(String name, int seconds) async {
  await Future.delayed(Duration(seconds: seconds));
  return '$name завершена за $seconds сек';
}

void main() async {
  print('=== Задание 2: Future и async/await ===\n');

  print('1. Последовательное выполнение:');
  final sw1 = Stopwatch()..start();
  final r1 = await slowTask('Задача 1', 2);
  final r2 = await slowTask('Задача 2', 3);
  final r3 = await slowTask('Задача 3', 1);
  sw1.stop();
  print(r1);
  print(r2);
  print(r3);
  print('Общее время: ${sw1.elapsedMilliseconds} мс\n');

  print('2. Параллельное выполнение (Future.wait):');
  final sw2 = Stopwatch()..start();
  final results = await Future.wait([
    slowTask('Задача 1', 2),
    slowTask('Задача 2', 3),
    slowTask('Задача 3', 1),
  ]);
  sw2.stop();
  for (final r in results) {
    print(r);
  }
  print('Общее время: ${sw2.elapsedMilliseconds} мс\n');

  print('3. Future.any (первая завершённая):');
  final first = await Future.any([
    slowTask('Задача A', 3),
    slowTask('Задача B', 1),
    slowTask('Задача C', 2),
  ]);
  print('Первая завершена: $first\n');

  print('4. Timeout с перехватом TimeoutException:');
  try {
    final result = await slowTask(
      'Медленная задача',
      5,
    ).timeout(Duration(seconds: 2));
    print(result);
  } on TimeoutException {
    print('Превышено время ожидания (2 сек)');
  }
  print('');

  print('5. Забытое await (демонстрация проблемы):');
  final future = slowTask('Забытая задача', 1);
  print('future = $future');
  print('Программа не дождалась завершения задачи');
}
