import 'package:flutter/material.dart';

enum MascotMood() {
  main,
  explain,
  success,
  error,
  happy,
  wink,
  joy;

  String get asset =>
      'assets/mascot/mascot_${this == MascotMood.main ? 'default' : name}.png';
}

class const Mascot({
  super.key,
  final MascotMood mood = MascotMood.main,
  final double size = 96,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Image.asset(mood.asset, width: size, height: size);
  }
}

class const MascotBadge({
  super.key,
  required final MascotMood mood,
  required final double size,
  required final Color background,
  final Color? ring,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final ringColor = ring;
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.1),
      decoration: BoxDecoration(
        color: background,
        shape: BoxShape.circle,
        border: ringColor == null
            ? null
            : Border.all(color: ringColor, width: size * 0.05),
      ),
      child: Image.asset(mood.asset),
    );
  }
}
