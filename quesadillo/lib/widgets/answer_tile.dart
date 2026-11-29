import 'package:flutter/material.dart';
import 'package:quesadillo/app_colors.dart';

enum AnswerState() {
  idle,
  selected,
  correct,
  wrong,
}

class const AnswerTile({
  super.key,
  required final String letter,
  required final String label,
  required final AnswerState state,
  required final VoidCallback? onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final (background, border, width, circle, letterColor) = switch (state) {
      AnswerState.idle => (
        Colors.white,
        AppColors.tileBorder,
        2.0,
        AppColors.primaryContainer,
        AppColors.primary,
      ),
      AnswerState.selected => (
        AppColors.tintYellow,
        AppColors.accent,
        3.0,
        AppColors.accent,
        AppColors.onAccent,
      ),
      AnswerState.correct => (
        AppColors.tintLime,
        AppColors.success,
        3.0,
        AppColors.success,
        AppColors.onSuccess,
      ),
      AnswerState.wrong => (
        AppColors.tintChili,
        AppColors.error,
        3.0,
        AppColors.error,
        Colors.white,
      ),
    };
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 12),
        constraints: const BoxConstraints(minHeight: 68),
        padding: const EdgeInsets.fromLTRB(14, 12, 16, 12),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: border, width: width),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: circle, shape: BoxShape.circle),
              child: Text(
                letter,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: letterColor,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontSize: 18, color: AppColors.text),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
