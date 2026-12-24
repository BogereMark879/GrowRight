// Data sent by the platform API. Questions come from the server, so the
// app always shows the current questionnaire without an app update.

String? _str(dynamic v) => v?.toString();

List<T> _list<T>(dynamic v, T Function(Map<String, dynamic>) parse) =>
    ((v as List?) ?? const [])
        .map((e) => parse(e as Map<String, dynamic>))
        .toList();

Map<String, String> _stringMap(dynamic v) => v is Map
    ? v.map((k, val) => MapEntry(k.toString(), val?.toString() ?? ''))
    : <String, String>{};

class QuestionOption {
  final String value;
  final String label;
  final String? key;
  const QuestionOption(this.value, this.label, [this.key]);

  factory QuestionOption.fromJson(Map<String, dynamic> j) => QuestionOption(
      j['value'].toString(), j['label'].toString(), _str(j['key']));
}

class SurveyQuestion {
  final String code;
  final String label;
  final String text;
  final String type; // yes_no | numeric
  final String? hint;
  final bool isConsent;
  final List<QuestionOption> options;

  const SurveyQuestion({
    required this.code,
    required this.text,
    required this.type,
    this.label = '',
    this.hint,
    this.isConsent = false,
    this.options = const [],
  });

  bool get isYesNo => type == 'yes_no';

  factory SurveyQuestion.fromJson(Map<String, dynamic> j) => SurveyQuestion(
        code: j['code'] as String,
        label: (j['label'] as String?) ?? '',
        text: j['text'] as String,
        type: j['type'] as String,
        hint: _str(j['hint']),
        isConsent: j['is_consent'] == true,
        options: _list(j['options'], QuestionOption.fromJson),
      );
}

class SurveySection {
  final String title;
  final List<SurveyQuestion> questions;
  const SurveySection(this.title, this.questions);

  factory SurveySection.fromJson(Map<String, dynamic> j) => SurveySection(
      j['title'] as String, _list(j['questions'], SurveyQuestion.fromJson));
}

class InfoField {
  final String key;
  final String label;
  final String
      type; // readonly | text | tel | date | number | select | textarea
  final List<QuestionOption> options;
  final String? min;
  final String? max;
  final String? step;
  final String? hint;
  final bool required;
  final bool fromChild;
  final bool allowFuture;

  const InfoField({
    required this.key,
    required this.label,
    required this.type,
    this.options = const [],
    this.min,
    this.max,
    this.step,
    this.hint,
    this.required = false,
    this.fromChild = false,
    this.allowFuture = false,
  });

  factory InfoField.fromJson(Map<String, dynamic> j) => InfoField(
        key: j['key'] as String,
        label: j['label'] as String,
        type: j['type'] as String,
        options: _list(j['options'], QuestionOption.fromJson),
        min: _str(j['min']),
        max: _str(j['max']),
        step: _str(j['step']),
        hint: _str(j['hint']),
        required: j['required'] == true,
        fromChild: j['from_child'] == true,
        allowFuture: j['allow_future'] == true,
      );
}

class BaselineQuestionnaire {
  final String key; // A | BC
  final String title;
  final String short;
  final String audience;
  final String purpose;
  final String instructions;
  final List<InfoField> infoFields;
  final List<SurveySection> sections;

  const BaselineQuestionnaire({
    required this.key,
    required this.title,
    required this.short,
    required this.audience,
    required this.purpose,
    required this.instructions,
    required this.infoFields,
    required this.sections,
  });

  SurveyQuestion? get consentQuestion {
    for (final s in sections) {
      for (final q in s.questions) {
        if (q.isConsent) return q;
      }
    }
    return null;
  }

  factory BaselineQuestionnaire.fromJson(Map<String, dynamic> j) =>
      BaselineQuestionnaire(
        key: j['key'] as String,
        title: j['title'] as String,
        short: j['short'] as String,
        audience: j['audience'] as String,
        purpose: j['purpose'] as String,
        instructions: j['instructions'] as String,
        infoFields: _list(j['info_fields'], InfoField.fromJson),
        sections: _list(j['sections'], SurveySection.fromJson),
      );
}

class ChildSummary {
  final int id;
  final String code;
  final String name;
  final String sex; // M | F
  final String dateOfBirth;
  final double ageMonths;

  const ChildSummary({
    required this.id,
    required this.code,
    required this.name,
    required this.sex,
    required this.dateOfBirth,
    required this.ageMonths,
  });

  String get sexLabel => sex == 'M' ? 'Boy' : 'Girl';

  factory ChildSummary.fromJson(Map<String, dynamic> j) => ChildSummary(
        id: j['id'] as int,
        code: j['code'] as String,
        name: j['name'] as String,
        sex: j['sex'] as String,
        dateOfBirth: j['date_of_birth'] as String,
        ageMonths: (j['age_months'] as num?)?.toDouble() ?? 0,
      );
}

class BaselineStatus {
  final String status; // completed | declined
  final String surveyDate;
  const BaselineStatus(this.status, this.surveyDate);

  static BaselineStatus? fromJson(dynamic j) => j is Map
      ? BaselineStatus(j['status'].toString(), j['survey_date'].toString())
      : null;
}

class BaselineState {
  final BaselineStatus? saved;
  final String surveyDate;
  final Map<String, String> info;
  final Map<String, String> answers;
  final String childChoice; // 'new', '' or a child id
  final List<ChildSummary> children;

  const BaselineState({
    required this.saved,
    required this.surveyDate,
    required this.info,
    required this.answers,
    required this.childChoice,
    required this.children,
  });

  /// Empty form for a mother who is not registered yet.
  factory BaselineState.blank(BaselineQuestionnaire q, String today) =>
      BaselineState(
        saved: null,
        surveyDate: today,
        info: {
          for (final f in q.infoFields)
            f.key: f.key == 'participant_sex' ? 'F' : '',
        },
        answers: const {},
        childChoice: q.key == 'BC' ? 'new' : '',
        children: const [],
      );

  factory BaselineState.fromJson(Map<String, dynamic> j) => BaselineState(
        saved: BaselineStatus.fromJson(j['survey']),
        surveyDate: j['survey_date'] as String,
        info: _stringMap(j['info']),
        answers: _stringMap(j['answers']),
        childChoice: (j['child_choice'] ?? '').toString(),
        children: _list(j['children'], ChildSummary.fromJson),
      );
}

class MotherSummary {
  final int id;
  final String code;
  final String name;
  final String phone;
  final String? village;
  final List<String> modules;
  final String baselineDefault;
  final Map<String, BaselineStatus?> baseline;
  final String? nextCallDate;
  final List<ChildSummary> children;

  const MotherSummary({
    required this.id,
    required this.code,
    required this.name,
    required this.phone,
    required this.modules,
    required this.baselineDefault,
    required this.baseline,
    this.village,
    this.nextCallDate,
    this.children = const [],
  });

  /// Questionnaires that apply to her modules, plus any already recorded.
  List<String> get baselineQuestionnaires => [
        if (modules.contains('A') || baseline['A'] != null) 'A',
        if (modules.contains('B') ||
            modules.contains('C') ||
            baseline['BC'] != null)
          'BC',
      ];

  factory MotherSummary.fromJson(Map<String, dynamic> j) {
    final b = (j['baseline'] as Map?) ?? const {};
    return MotherSummary(
      id: j['id'] as int,
      code: j['code'] as String,
      name: j['name'] as String,
      phone: (j['phone'] ?? '').toString(),
      village: _str(j['village']),
      modules: ((j['modules'] as List?) ?? const []).cast<String>(),
      baselineDefault: (j['baseline_default'] ?? 'BC').toString(),
      baseline: {
        'A': BaselineStatus.fromJson(b['A']),
        'BC': BaselineStatus.fromJson(b['BC']),
      },
      nextCallDate: _str(j['next_call_date']),
      children: _list(j['children'], ChildSummary.fromJson),
    );
  }
}

class MonitoringModule {
  final String key; // A | B | C
  final String label;
  final bool usesChild;
  final List<SurveySection> sections;

  const MonitoringModule(this.key, this.label, this.usesChild, this.sections);

  int get questionCount =>
      sections.fold(0, (sum, s) => sum + s.questions.length);

  factory MonitoringModule.fromJson(Map<String, dynamic> j) => MonitoringModule(
        j['key'] as String,
        j['label'] as String,
        j['uses_child'] == true,
        _list(j['sections'], SurveySection.fromJson),
      );
}

class MonitoringData {
  final int motherId;
  final String motherName;
  final String? motherCode; // only sent to guides
  final String? nextCallDate;
  final String consentQuestion;
  final List<MonitoringModule> modules;
  final List<ChildSummary> children;
  final String? lastSessionDate;

  const MonitoringData({
    required this.motherId,
    required this.motherName,
    required this.consentQuestion,
    this.motherCode,
    required this.modules,
    required this.children,
    this.nextCallDate,
    this.lastSessionDate,
  });

  factory MonitoringData.fromJson(Map<String, dynamic> j) {
    final m = j['mother'] as Map<String, dynamic>;
    final last = j['last_session'] as Map<String, dynamic>?;
    return MonitoringData(
      motherId: m['id'] as int,
      motherName: m['name'] as String,
      motherCode: _str(m['code']),
      nextCallDate: _str(m['next_call_date']),
      consentQuestion: j['consent_question'] as String,
      modules: _list(j['modules'], MonitoringModule.fromJson),
      children: _list(j['children'], ChildSummary.fromJson),
      lastSessionDate: _str(last?['date']),
    );
  }
}

/// Result of saving a survey.
class SubmitResult {
  final String status;
  final List<String> messages;
  final String? nextCallDate;
  const SubmitResult(this.status, this.messages, this.nextCallDate);

  factory SubmitResult.fromJson(Map<String, dynamic> j) => SubmitResult(
        (j['status'] ?? '').toString(),
        [
          ...((j['notes'] as List?) ?? const []).map((e) => e.toString()),
          ...((j['messages'] as List?) ?? const []).map((e) => e.toString()),
        ],
        _str(j['next_call_date']),
      );
}
