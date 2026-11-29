import 'package:flutter/material.dart';
import 'package:quesadillo/app_colors.dart';
import 'package:quesadillo/app_theme.dart';
import 'package:quesadillo/widgets/app_button.dart';
import 'package:quesadillo/widgets/mascot.dart';
import 'package:quesadillo/widgets/ui_parts.dart';

class const CorrectFeedback({
  super.key,
  required final String explanation,
  required final int streak,
  required final VoidCallback onNext,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.tintLime,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
                children: [
                  const Center(
                    child: MascotBadge(
                      mood: MascotMood.success,
                      size: 240,
                      background: Colors.white,
                      ring: Color(0xFFD3EDBB),
                    ),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    'Dobrze!',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    explanation,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    children: [
                      const Pill(
                        label: '+10 pkt',
                        background: AppColors.success,
                        foreground: AppColors.onSuccess,
                      ),
                      Pill(
                        label: 'Seria: $streak z rzędu',
                        background: AppColors.accent,
                        foreground: AppColors.onAccent,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: AppButton(label: 'Dalej', onPressed: onNext),
            ),
          ],
        ),
      ),
    );
  }
}

class const WrongSheet({
  super.key,
  required final String explanation,
  required final VoidCallback onNext,
  required final VoidCallback onExplain,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        16 + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [BoxShadow(color: Color(0x22000000), blurRadius: 16)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Mascot(mood: MascotMood.error, size: 64),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Prawie!',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(
                      explanation,
                      style: const TextStyle(
                        fontSize: 16,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          AppButton(label: 'Dalej', onPressed: onNext),
          const SizedBox(height: 12),
          AppButton(
            label: 'Zobacz wyjaśnienie',
            type: AppButtonType.secondary,
            onPressed: onExplain,
          ),
        ],
      ),
    );
  }
}

class const ExplainView({
  super.key,
  required final String yourAnswer,
  required final String correctAnswer,
  required final String explanation,
  required final VoidCallback onClose,
  required final VoidCallback onNext,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.tint,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(8, 8, 16, 16),
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      onPressed: onClose,
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LessonCard(
                          caption: 'WYJAŚNIENIE',
                          title: 'Dlaczego nie ta odpowiedź?',
                          body: explanation,
                          mood: MascotMood.explain,
                        ),
                        const SizedBox(height: 16),
                        _AnswerBox(
                          caption: 'TWOJA ODPOWIEDŹ',
                          text: yourAnswer,
                          background: AppColors.tintChili,
                          color: AppColors.error,
                        ),
                        _AnswerBox(
                          caption: 'POPRAWNIE',
                          text: correctAnswer,
                          background: AppColors.tintLime,
                          color: const Color(0xFF4E8A1E),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: AppButton(label: 'Rozumiem, dalej', onPressed: onNext),
            ),
          ],
        ),
      ),
    );
  }
}

class const _AnswerBox({
  required final String caption,
  required final String text,
  required final Color background,
  required final Color color,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(caption, style: AppTheme.caption.copyWith(color: color)),
          const SizedBox(height: 6),
          Text(text, style: AppTheme.code),
        ],
      ),
    );
  }
}
