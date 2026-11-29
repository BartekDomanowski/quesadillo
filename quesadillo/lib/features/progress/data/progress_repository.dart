import 'dart:convert';

import 'package:quesadillo/features/progress/domain/progress.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProgressRepository({required final SharedPreferences preferences}) {
  Progress load(String uid) {
    final text = preferences.getString('progress_$uid');
    if (text == null) {
      return const Progress();
    }
    return Progress.fromJson(jsonDecode(text) as Map<String, dynamic>);
  }

  Future<void> clear(String uid) async {
    await preferences.remove('progress_$uid');
  }

  Future<void> save(String uid, Progress progress) async {
    await preferences.setString('progress_$uid', jsonEncode(progress.toJson()));
  }
}
