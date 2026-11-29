class Lesson {
  const new({
    required this.id,
    required this.revision,
    required this.title,
    required this.steps,
  });

  new fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      revision = json['revision'] as int,
      title = json['title'] as String,
      steps = (json['steps'] as List)
          .map((step) => LessonStep.fromJson(step as Map<String, dynamic>))
          .toList();

  final String id;
  final int revision;
  final String title;
  final List<LessonStep> steps;
}

sealed class const LessonStep({
  required final String id,
  final List<LessonTable> tables = const [],
}) {
  factory fromJson(Map<String, dynamic> json) {
    return switch (json['type']) {
      'choice' => ChoiceStep.fromJson(json),
      'ordering' => OrderingStep.fromJson(json),
      'gap' => GapStep.fromJson(json),
      _ => throw FormatException('Nieznany typ kroku: ${json['type']}'),
    };
  }
}

class ChoiceStep extends LessonStep {
  const new({
    required super.id,
    super.tables,
    required this.prompt,
    this.code,
    required this.options,
    required this.correctOptionId,
    required this.explanation,
  });

  new fromJson(Map<String, dynamic> json)
    : prompt = json['prompt'] as String,
      code = json['code'] as String?,
      options = AnswerOption.listFromJson(json['options'] as List),
      correctOptionId = json['correctOptionId'] as String,
      explanation = json['explanation'] as String,
      super(
        id: json['id'] as String,
        tables: LessonTable.listFromJson(json['tables'] as List? ?? const []),
      );

  final String prompt;
  final String? code;
  final List<AnswerOption> options;
  final String correctOptionId;
  final String explanation;
}

class OrderingStep extends LessonStep {
  const new({
    required super.id,
    super.tables,
    required this.prompt,
    required this.fragments,
    required this.correctOrder,
    required this.explanation,
  });

  new fromJson(Map<String, dynamic> json)
    : prompt = json['prompt'] as String,
      fragments = AnswerOption.listFromJson(json['fragments'] as List),
      correctOrder = (json['correctOrder'] as List).cast<String>(),
      explanation = json['explanation'] as String,
      super(
        id: json['id'] as String,
        tables: LessonTable.listFromJson(json['tables'] as List? ?? const []),
      );

  final String prompt;
  final List<AnswerOption> fragments;
  final List<String> correctOrder;
  final String explanation;
}

class GapStep extends LessonStep {
  const new({
    required super.id,
    super.tables,
    required this.prompt,
    required this.code,
    required this.options,
    required this.correctOptionId,
    required this.explanation,
  });

  new fromJson(Map<String, dynamic> json)
    : prompt = json['prompt'] as String,
      code = json['code'] as String,
      options = AnswerOption.listFromJson(json['options'] as List),
      correctOptionId = json['correctOptionId'] as String,
      explanation = json['explanation'] as String,
      super(
        id: json['id'] as String,
        tables: LessonTable.listFromJson(json['tables'] as List? ?? const []),
      );

  final String prompt;
  final String code;
  final List<AnswerOption> options;
  final String correctOptionId;
  final String explanation;
}

class AnswerOption {
  const new({required this.id, required this.text});

  new fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      text = json['text'] as String;

  static List<AnswerOption> listFromJson(List<dynamic> json) => json
      .map((option) => AnswerOption.fromJson(option as Map<String, dynamic>))
      .toList();

  final String id;
  final String text;
}

class LessonTable {
  const new({required this.name, required this.columns, required this.rows});

  new fromJson(Map<String, dynamic> json)
    : name = json['name'] as String,
      columns = (json['columns'] as List).cast<String>(),
      rows = (json['rows'] as List)
          .map((row) => (row as List).cast<String>())
          .toList();

  static List<LessonTable> listFromJson(List<dynamic> json) => json
      .map((table) => LessonTable.fromJson(table as Map<String, dynamic>))
      .toList();

  final String name;
  final List<String> columns;
  final List<List<String>> rows;
}
