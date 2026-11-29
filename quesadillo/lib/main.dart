import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:quesadillo/app.dart';
import 'package:quesadillo/firebase_options.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final preferences = await SharedPreferences.getInstance();
  runApp(QuesadilloApp(preferences: preferences));
}
