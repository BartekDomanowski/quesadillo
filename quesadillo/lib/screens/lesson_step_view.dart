import 'package:flutter/material.dart';
import 'package:quesadillo/app_colors.dart';
import 'package:quesadillo/app_theme.dart';
import 'package:quesadillo/features/course/domain/lesson.dart';
import 'package:quesadillo/widgets/answer_tile.dart';
import 'package:quesadillo/widgets/app_button.dart';
import 'package:quesadillo/widgets/sql_table.dart';
import 'package:quesadillo/widgets/ui_parts.dart';

class StepTexts() {
  static String explanation(LessonStep step) {
    return switch (step) {
      ChoiceStep() => step.explanation,
      OrderingStep() => step.explanation,
      GapStep() => step.explanation,
    };
  }

  static String _texts(List<AnswerOption> options, List<String> ids) {
    return [
      for (final id in ids)
        options.firstWhere((option) => option.id == id).text,
    ].join('\n');
  }

  static String answer(LessonStep step, List<String> ids) {
    return switch (step) {
      ChoiceStep() => _texts(step.options, ids),
      OrderingStep() => _texts(step.fragments, ids),
      GapStep() => _texts(step.options, ids),
    };
  }

  static String correct(LessonStep step) {
    return switch (step) {
      ChoiceStep() => _texts(step.options, [step.correctOptionId]),
      OrderingStep() => _texts(step.fragments, step.correctOrder),
      GapStep() => _texts(step.options, [step.correctOptionId]),
    };
  }
}

class const StepView({
  super.key,
  required final LessonStep step,
  required final String lessonTitle,
  required final String caption,
  required final String fileName,
  required final bool locked,
  required final void Function(List<String> answer) onAnswer,
  required final VoidCallback onNext,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final current = step;
    return switch (current) {
      ChoiceStep() => _OptionsView(
        caption: caption,
        prompt: current.prompt,
        tables: current.tables,
        code: current.code,
        fileName: fileName,
        options: current.options,
        correctId: current.correctOptionId,
        locked: locked,
        onCheck: (id) => onAnswer([id]),
      ),
      GapStep() => _OptionsView(
        caption: caption,
        prompt: current.prompt,
        tables: current.tables,
        code: current.code,
        fileName: fileName,
        options: current.options,
        correctId: current.correctOptionId,
        locked: locked,
        onCheck: (id) => onAnswer([id]),
      ),
      OrderingStep() => _OrderingView(
        caption: caption,
        step: current,
        fileName: fileName,
        locked: locked,
        onCheck: onAnswer,
      ),
    };
  }
}

class const _StepLayout({
  required final List<Widget> children,
  required final Widget? button,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final action = button;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            children: children,
          ),
        ),
        if (action != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: action,
          ),
      ],
    );
  }
}

class const _OptionsView({
  required final String caption,
  required final String prompt,
  required final List<LessonTable> tables,
  required final String? code,
  required final String fileName,
  required final List<AnswerOption> options,
  required final String correctId,
  required final bool locked,
  required final void Function(String optionId) onCheck,
}) extends StatefulWidget {
  @override
  State<_OptionsView> createState() => _OptionsViewState();
}

class _OptionsViewState() extends State<_OptionsView> {
  String? _selected;

  AnswerState _stateOf(String id) {
    if (widget.locked) {
      if (id == widget.correctId) {
        return AnswerState.correct;
      }
      return id == _selected ? AnswerState.wrong : AnswerState.idle;
    }
    return id == _selected ? AnswerState.selected : AnswerState.idle;
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selected;
    return _StepLayout(
      button: widget.locked
          ? null
          : AppButton(
              label: 'Sprawdź',
              onPressed: selected == null
                  ? null
                  : () => widget.onCheck(selected),
            ),
      children: [
        LessonCard(caption: widget.caption, title: widget.prompt),
        for (final table in widget.tables) SqlTable(table: table),
        if (widget.code case final code?)
          CodeWindow(fileName: widget.fileName, code: code)
        else
          const SizedBox(height: 16),
        for (final (index, option) in widget.options.indexed)
          AnswerTile(
            letter: String.fromCharCode(65 + index),
            label: option.text,
            state: _stateOf(option.id),
            onTap: widget.locked
                ? null
                : () => setState(() => _selected = option.id),
          ),
      ],
    );
  }
}

class const _OrderingView({
  required final String caption,
  required final OrderingStep step,
  required final String fileName,
  required final bool locked,
  required final void Function(List<String> order) onCheck,
}) extends StatefulWidget {
  @override
  State<_OrderingView> createState() => _OrderingViewState();
}

class _OrderingViewState() extends State<_OrderingView> {
  late final List<AnswerOption> _items = [...widget.step.fragments];

  void _move(int oldIndex, int newIndex) {
    if (widget.locked) {
      return;
    }
    setState(() => _items.insert(newIndex, _items.removeAt(oldIndex)));
  }

  @override
  Widget build(BuildContext context) {
    return _StepLayout(
      button: widget.locked
          ? null
          : AppButton(
              label: 'Sprawdź',
              onPressed: () =>
                  widget.onCheck([for (final item in _items) item.id]),
            ),
      children: [
        LessonCard(caption: widget.caption, title: widget.step.prompt),
        for (final table in widget.step.tables) SqlTable(table: table),
        CodeWindow(
          fileName: widget.fileName,
          child: ReorderableListView(
            shrinkWrap: true,
            buildDefaultDragHandles: false,
            physics: const NeverScrollableScrollPhysics(),
            onReorderItem: _move,
            children: [
              for (final (index, item) in _items.indexed)
                Container(
                  key: ValueKey(item.id),
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: widget.locked
                          ? AppColors.error
                          : AppColors.turquoise,
                      width: 2,
                    ),
                  ),
                  child: Row(
                    children: [
                      ReorderableDragStartListener(
                        index: index,
                        child: const Padding(
                          padding: EdgeInsets.all(12),
                          child: Icon(
                            Icons.drag_indicator,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            style: AppTheme.code,
                            children: CodeWindow.highlight(item.text),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        Text(
          'PRZECIĄGNIJ FRAGMENTY',
          style: AppTheme.caption.copyWith(color: AppColors.textMuted),
        ),
      ],
    );
  }
}
