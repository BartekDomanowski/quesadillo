import 'package:flutter/material.dart';
import 'package:quesadillo/app_colors.dart';
import 'package:quesadillo/app_theme.dart';
import 'package:quesadillo/features/course/domain/lesson.dart';

class const SqlTable({super.key, required final LessonTable table})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.tileBorder, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
            child: Row(
              children: [
                const Icon(
                  Icons.table_chart_rounded,
                  size: 18,
                  color: AppColors.turquoise,
                ),
                const SizedBox(width: 6),
                Text(
                  'TABELA ${table.name.toUpperCase()}',
                  style: AppTheme.caption.copyWith(
                    color: AppColors.textMuted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Table(
            border: const TableBorder(
              horizontalInside: BorderSide(color: AppColors.tileBorder),
            ),
            children: [
              TableRow(
                decoration: const BoxDecoration(
                  color: AppColors.primaryContainer,
                ),
                children: [
                  for (final column in table.columns)
                    _Cell(text: column, header: true),
                ],
              ),
              for (final row in table.rows)
                TableRow(
                  children: [for (final value in row) _Cell(text: value)],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class const _Cell({required final String text, final bool header = false})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Text(
        text,
        style: AppTheme.code.copyWith(
          fontSize: 14,
          fontWeight: header ? FontWeight.w700 : FontWeight.w400,
          color: header
              ? AppColors.primary
              : text == 'NULL'
              ? AppColors.textMuted
              : AppColors.text,
        ),
      ),
    );
  }
}
