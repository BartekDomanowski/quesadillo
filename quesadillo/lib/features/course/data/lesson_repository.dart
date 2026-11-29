import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:quesadillo/features/course/domain/lesson.dart';

class LessonRepository({required final AssetBundle bundle}) {
  Future<Lesson> loadLesson(String id) async {
    final text = await bundle.loadString('assets/content/$id.json');
    return Lesson.fromJson(jsonDecode(text) as Map<String, dynamic>);
  }
}
