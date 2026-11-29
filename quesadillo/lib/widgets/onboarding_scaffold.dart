import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quesadillo/app_colors.dart';
import 'package:quesadillo/widgets/app_button.dart';
import 'package:quesadillo/widgets/mascot.dart';
import 'package:quesadillo/widgets/ui_parts.dart';

class const OnboardingScaffold({
  super.key,
  required final int step,
  required final String title,
  required final List<Widget> children,
  required final VoidCallback? onNext,
  final String buttonLabel = 'Dalej',
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.tint,
      body: SafeArea(
        child: Column(
          children: [
            LessonTopBar(
              progress: step / 4,
              onBack: context.canPop() ? context.pop : null,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                children: [
                  LessonCard(
                    caption: 'KROK $step Z 4',
                    title: title,
                    mood: MascotMood.happy,
                  ),
                  const SizedBox(height: 12),
                  ...children,
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: AppButton(label: buttonLabel, onPressed: onNext),
            ),
          ],
        ),
      ),
    );
  }
}
