import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quesadillo/features/course/data/lesson_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every lesson from the catalog loads', () async {
    final catalog = jsonDecode(
      await rootBundle.loadString('assets/content/catalog.json'),
    ) as Map<String, dynamic>;
    final repository = LessonRepository(bundle: rootBundle);
    var count = 0;

    for (final section in catalog['sections'] as List) {
      for (final path in (section as Map<String, dynamic>)['paths'] as List) {
        final lessons = (path as Map<String, dynamic>)['lessons'] as List;
        for (final entry in lessons) {
          final id = (entry as Map<String, dynamic>)['id'] as String;
          final lesson = await repository.loadLesson(id);
          expect(lesson.id, id);
          expect(lesson.steps, isNotEmpty);
          if (id.startsWith('sql_')) {
            for (final step in lesson.steps) {
              expect(step.tables, isNotEmpty, reason: '$id/${step.id}');
            }
          }
          count++;
        }
      }
    }

    expect(count, 24);
  });
}
