import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:quesadillo/app_colors.dart';
import 'package:quesadillo/app_theme.dart';
import 'package:quesadillo/features/auth/auth_cubit.dart';
import 'package:quesadillo/features/auth/password_reset.dart';
import 'package:quesadillo/features/progress/domain/progress_cubit.dart';
import 'package:quesadillo/features/settings/settings_cubit.dart';
import 'package:quesadillo/screens/course_overview.dart';
import 'package:quesadillo/widgets/ui_parts.dart';

class const ProfileScreen({super.key}) extends StatelessWidget {
  static const _weeklyGoal = 15;

  Future<void> _signOut(BuildContext context) async {
    final router = GoRouter.of(context);
    FocusManager.instance.primaryFocus?.unfocus();
    context.read<SettingsCubit>().clear();
    await context.read<AuthCubit>().signOut();
    router.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuthCubit>().state;
    final email = state is AuthStateSignedIn ? state.email : '';
    final name = email.split('@').first;
    final initials = name.isEmpty
        ? '?'
        : name.substring(0, name.length < 2 ? name.length : 2).toUpperCase();
    final progress = CourseOverview.progressOf(context);
    final done = progress.completedLessonIds.length;
    final percent = (done * 100 ~/ _weeklyGoal).clamp(0, 100);
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: AppColors.accent,
                  child: Text(
                    initials,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onAccent,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        email,
                        style: const TextStyle(
                          fontSize: 16,
                          color: AppColors.onPrimaryMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const Pill(
                  label: '🔥 5',
                  background: AppColors.accent,
                  foreground: AppColors.onAccent,
                ),
              ],
            ),
            const SizedBox(height: 16),
            WhiteCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'CEL NA TEN TYDZIEŃ',
                    style: AppTheme.caption.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        '$done',
                        style: const TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'z $_weeklyGoal lekcji',
                          style: TextStyle(
                            fontSize: 18,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                      Pill(
                        label: '$percent%',
                        background: AppColors.success,
                        foreground: AppColors.onSuccess,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: percent / 100,
                      minHeight: 10,
                      color: AppColors.accent,
                      backgroundColor: AppColors.primaryContainer,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            WhiteCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'PODZIAŁ NA KURSY',
                    style: AppTheme.caption.copyWith(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                  for (final section in const ['sql', 'python', 'excel'])
                    _CourseRow(
                      section: section,
                      done: CourseOverview.completedIn(progress, section),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            WhiteCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _Row(
                    label: 'Ustawienia',
                    onTap: () => context.push('/settings'),
                  ),
                  const Divider(height: 1, color: AppColors.surfaceVariant),
                  _Row(
                    label: 'Zmień hasło',
                    onTap: email.isEmpty
                        ? null
                        : () => PasswordReset.send(context, email),
                  ),
                  const Divider(height: 1, color: AppColors.surfaceVariant),
                  _Row(
                    label: 'Resetuj postęp',
                    onTap: () => context.read<ProgressCubit>().reset(),
                  ),
                  const Divider(height: 1, color: AppColors.surfaceVariant),
                  _Row(
                    label: 'Wyloguj się',
                    danger: true,
                    onTap: () => _signOut(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class const _CourseRow({required final String section, required final int done})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final color = AppColors.section(section);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        children: [
          SizedBox(
            width: 44,
            height: 44,
            child: CircularProgressIndicator(
              value: done / CourseOverview.lessonsPerSection,
              strokeWidth: 8,
              color: color,
              backgroundColor: color.withValues(alpha: 0.2),
            ),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppColors.sectionTitle(section),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '$done/${CourseOverview.lessonsPerSection} lekcji',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class const _Row({
  required final String label,
  required final VoidCallback? onTap,
  final bool danger = false,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      title: Text(
        label,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: danger ? AppColors.error : AppColors.text,
        ),
      ),
      trailing: danger ? null : const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
  }
}
