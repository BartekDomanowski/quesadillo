import 'package:flutter/material.dart';
import 'package:quesadillo/app_colors.dart';
import 'package:quesadillo/app_theme.dart';
import 'package:quesadillo/widgets/mascot.dart';

class const Caption(
  final String text, {
  super.key,
  final Color color = AppColors.onPrimaryMuted,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Text(text, style: AppTheme.caption.copyWith(color: color)),
    );
  }
}

class const WhiteCard({
  super.key,
  required final Widget child,
  final EdgeInsetsGeometry padding = const EdgeInsets.all(20),
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: padding,
        child: SizedBox(width: double.infinity, child: child),
      ),
    );
  }
}

class const Pill({
  super.key,
  required final String label,
  required final Color background,
  required final Color foreground,
  final VoidCallback? onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: foreground,
          ),
        ),
      ),
    );
  }
}

class const LessonCard({
  super.key,
  required final String caption,
  required final String title,
  final String? body,
  final MascotMood mood = MascotMood.main,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 16, 12, 20),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  caption,
                  style: AppTheme.caption.copyWith(color: AppColors.accent),
                ),
                const SizedBox(height: 10),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 24,
                    height: 1.3,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                if (body case final text?) ...[
                  const SizedBox(height: 12),
                  Text(
                    text,
                    style: const TextStyle(
                      fontSize: 17,
                      height: 1.45,
                      color: AppColors.onPrimaryMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Mascot(mood: mood, size: 56),
        ],
      ),
    );
  }
}

class const LessonTopBar({
  super.key,
  required final double progress,
  final VoidCallback? onBack,
  final IconData icon = Icons.chevron_left_rounded,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 20, 4),
      child: Row(
        children: [
          IconButton(
            onPressed: onBack,
            icon: Icon(icon, color: AppColors.primary, size: 28),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                color: AppColors.accent,
                backgroundColor: AppColors.onDisabled,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class const ValidationHint(final String text, {super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.error, width: 2),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 11,
            backgroundColor: AppColors.error,
            child: Text(
              '!',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 16))),
        ],
      ),
    );
  }
}

class const ChoicePill({
  super.key,
  required final String label,
  required final bool selected,
  required final VoidCallback? onTap,
  final bool outlined = false,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final Color background;
    final Border? border;
    final TextStyle style;
    if (outlined) {
      background = selected ? AppColors.tintYellow : Colors.white;
      border = Border.all(
        color: selected ? AppColors.accent : AppColors.tileBorder,
        width: 3,
      );
      style = const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: AppColors.text,
      );
    } else {
      background = selected ? AppColors.accent : AppColors.primaryContainer;
      border = null;
      style = TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: selected ? AppColors.onAccent : AppColors.primary,
      );
    }
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: outlined ? 56 : 44,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: background,
          border: border,
          borderRadius: BorderRadius.circular(999),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(label, style: style),
        ),
      ),
    );
  }
}

class const OptionCard({
  super.key,
  required final String title,
  required final String subtitle,
  required final bool selected,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? AppColors.tintYellow : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.accent : Colors.white,
            width: 3,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            if (selected)
              const CircleAvatar(
                radius: 12,
                backgroundColor: AppColors.accent,
                child: Icon(Icons.check, size: 16, color: AppColors.onAccent),
              )
            else
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.outline, width: 2),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class const CodeWindow({
  super.key,
  required final String fileName,
  final String? code,
  final Widget? child,
}) extends StatelessWidget {
  static const _keywords = {
    'SELECT',
    'FROM',
    'WHERE',
    'JOIN',
    'ON',
    'GROUP',
    'BY',
    'ORDER',
    'COUNT',
    'AND',
    'OR',
    'AS',
    'LEFT',
    'INNER',
    'DESC',
    'ASC',
    'LIMIT',
    'NOT',
    'NULL',
    'def',
    'return',
    'for',
    'in',
    'if',
    'else',
    'elif',
    'while',
    'print',
    'len',
    'range',
    'True',
    'False',
  };

  static List<TextSpan> highlight(String code) {
    return [
      for (final match in RegExp(r'\w+|\W+').allMatches(code))
        TextSpan(
          text: match[0],
          style: _keywords.contains(match[0])
              ? const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                )
              : RegExp(r'^\d+$').hasMatch(match[0]!)
              ? const TextStyle(color: AppColors.turquoise)
              : null,
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final text = code;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (final color in const [
                Color(0xFFF25F57),
                AppColors.accent,
                AppColors.success,
              ])
                Container(
                  width: 10,
                  height: 10,
                  margin: const EdgeInsets.only(right: 6),
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
              const SizedBox(width: 6),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  color: AppColors.surfaceVariant,
                  child: Text(
                    fileName,
                    style: AppTheme.code.copyWith(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (text != null)
            Text.rich(
              TextSpan(style: AppTheme.code, children: highlight(text)),
            ),
          ?child,
        ],
      ),
    );
  }
}
