// Tests for the online programme features (Surveys tab).

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:growright/api_config.dart';
import 'package:growright/online/api_client.dart';
import 'package:growright/online/models.dart';
import 'package:growright/online/session.dart';
import 'package:growright/screens/online/baseline_form_screen.dart';
import 'package:growright/screens/online/checkin_screen.dart';
import 'package:growright/screens/online/sign_in_screen.dart';
import 'package:growright/screens/online/surveys_screen.dart';
import 'package:growright/theme/app_theme.dart';

http.Response ok(Object data, [int status = 200]) =>
    http.Response(jsonEncode({'ok': true, 'data': data}), status,
        headers: {'content-type': 'application/json; charset=utf-8'});

http.Response fail(String error, int status, [List<String> errors = const []]) =>
    http.Response(
        jsonEncode({'ok': false, 'error': error, 'errors': errors}), status,
        headers: {'content-type': 'application/json; charset=utf-8'});

const yesNo = [
  {'value': 'Yes', 'label': 'Yes', 'key': '1'},
  {'value': 'No', 'label': 'No', 'key': '2'},
];

final monitoringJson = {
  'mother': {'id': 7, 'code': 'ZSF-0007', 'name': 'Nakato Sarah', 'next_call_date': '2026-10-30'},
  'consent_question': 'Do you agree to answer today’s questions?',
  'modules': [
    {
      'key': 'C',
      'label': 'Mother & child (6–24 months)',
      'uses_child': true,
      'sections': [
        {
          'title': 'C1. Child health',
          'questions': [
            {'code': 'C_Q16', 'text': 'Did your child have diarrhoea?', 'type': 'yes_no', 'options': yesNo},
            {'code': 'C_CHILD_LENGTH_CM', 'text': 'Length in cm', 'type': 'numeric', 'options': [], 'hint': 'Leave empty if not measured.'},
          ],
        },
      ],
    },
  ],
  'children': [
    {'id': 31, 'code': 'ZSF-0007-C1', 'name': 'Baby Ivan', 'sex': 'M', 'date_of_birth': '2026-01-10', 'age_months': 9.2},
  ],
  'last_session': null,
};

final baselineJson = {
  'questionnaire': {
    'key': 'A',
    'title': 'Baseline enrolment questionnaire — Module A',
    'short': 'Module A',
    'audience': 'Pregnant women',
    'purpose': 'To establish baseline characteristics.',
    'instructions': 'Press 1 = YES, Press 2 = NO.',
    'info_fields': [
      {'key': 'participant_name', 'label': 'Participant name', 'type': 'readonly'},
      {'key': 'participant_id', 'label': 'Participant ID', 'type': 'readonly'},
      {'key': 'participant_tel', 'label': 'Participant Tel.', 'type': 'tel', 'required': true},
      {'key': 'estimated_delivery', 'label': 'Estimated date of delivery', 'type': 'date', 'allow_future': true},
    ],
    'sections': [
      {
        'title': 'Section A: Participant consent',
        'questions': [
          {'code': 'BA_A_CONSENT', 'label': 'Q1', 'text': 'Do you agree to participate in this monitoring programme?', 'type': 'yes_no', 'is_consent': true, 'hint': 'If No, end the interview.', 'options': [
            {'value': '1', 'label': 'Yes', 'key': '1'},
            {'value': '2', 'label': 'No', 'key': '2'},
          ]},
        ],
      },
      {
        'title': 'Section D: Household WASH',
        'questions': [
          {'code': 'BA_A_LATRINE', 'label': 'Q9', 'text': 'Does your household have access to a toilet or latrine?', 'type': 'yes_no', 'options': [
            {'value': '1', 'label': 'Yes', 'key': '1'},
            {'value': '2', 'label': 'No', 'key': '2'},
          ]},
        ],
      },
    ],
  },
  'mother': {'id': 7, 'code': 'ZSF-0007', 'name': 'Nakato Sarah'},
  'state': {
    'survey': null,
    'survey_date': '2026-10-15',
    'info': {'participant_name': 'Nakato Sarah', 'participant_tel': '+256772123456'},
    'answers': {},
    'child_choice': '',
    'children': [],
  },
};

OnlineSession sessionWith(MockClient mock) {
  final s = OnlineSession(
      client: ApiClient(httpClient: mock, baseUrl: 'http://test/api'));
  s.client.token = 'a' * 64;
  s.kind = SignInKind.guide;
  s.displayName = 'Guide';
  OnlineSession.instance = s;
  return s;
}

Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(theme: AppTheme.light, home: screen));
  await tester.pumpAndSettle();
}

void main() {
  group('ApiClient', () {
    test('returns data and sends the bearer token', () async {
      late http.Request seen;
      final client = ApiClient(
        httpClient: MockClient((r) async {
          seen = r;
          return ok({'hello': 'world'});
        }),
        baseUrl: 'http://test/api',
      )..token = 'b' * 64;
      final data = await client.get(ApiConfig.ping);
      expect(data, {'hello': 'world'});
      expect(seen.url.toString(), 'http://test/api/ping');
      expect(seen.headers['Authorization'], 'Bearer ${'b' * 64}');
    });

    test('maps validation errors', () async {
      final client = ApiClient(
          httpClient: MockClient(
              (_) async => fail('Please check the answers.', 422, ['Q4 missing'])),
          baseUrl: 'http://test/api');
      expect(
        () => client.post(ApiConfig.baseline, {}),
        throwsA(isA<ApiException>()
            .having((e) => e.failure, 'failure', ApiFailure.validation)
            .having((e) => e.errors, 'errors', ['Q4 missing'])),
      );
    });

    test('expired sign-in is reported as unauthorised', () async {
      final client = ApiClient(
          httpClient: MockClient((_) async => fail('Please sign in.', 401)),
          baseUrl: 'http://test/api');
      expect(() => client.get(ApiConfig.mothers),
          throwsA(isA<ApiException>().having((e) => e.failure, 'failure', ApiFailure.unauthorised)));
    });

    test('no connection and non-JSON pages count as offline', () async {
      final down = ApiClient(
          httpClient: MockClient((_) async => throw http.ClientException('no route')),
          baseUrl: 'http://test/api');
      expect(await down.ping(), isFalse);

      final portal = ApiClient(
          httpClient: MockClient((_) async => http.Response('<html>Login to Wi-Fi</html>', 200)),
          baseUrl: 'http://test/api');
      expect(() => portal.get(ApiConfig.ping),
          throwsA(isA<ApiException>().having((e) => e.isOffline, 'offline', isTrue)));
    });

    test('submission ids are unique and accepted by the server format', () {
      final a = ApiClient.newSubmissionId();
      final b = ApiClient.newSubmissionId();
      expect(a, isNot(b));
      expect(RegExp(r'^[A-Za-z0-9-]{16,64}$').hasMatch(a), isTrue);
    });
  });

  group('Models', () {
    test('parse monitoring data', () {
      final m = MonitoringData.fromJson(monitoringJson);
      expect(m.motherName, 'Nakato Sarah');
      expect(m.modules.single.questionCount, 2);
      expect(m.modules.single.usesChild, isTrue);
      expect(m.children.single.sexLabel, 'Boy');
    });

    test('parse baseline questionnaire and state', () {
      final q = BaselineQuestionnaire.fromJson(baselineJson['questionnaire'] as Map<String, dynamic>);
      expect(q.consentQuestion?.code, 'BA_A_CONSENT');
      expect(q.infoFields.firstWhere((f) => f.key == 'estimated_delivery').allowFuture, isTrue);
      final s = BaselineState.fromJson(baselineJson['state'] as Map<String, dynamic>);
      expect(s.saved, isNull);
      expect(s.answers, isEmpty);
    });

    test('a mother sees the questionnaires for her modules', () {
      final m = MotherSummary.fromJson({
        'id': 1, 'code': 'X', 'name': 'Y', 'phone': '1', 'modules': ['A', 'C'],
        'baseline_default': 'BC', 'baseline': {'A': null, 'BC': null},
      });
      expect(m.baselineQuestionnaires, ['A', 'BC']);
    });
  });

  group('Surveys tab', () {
    testWidgets('does not open without internet', (tester) async {
      sessionWith(MockClient((_) async => throw http.ClientException('offline')))
          .clear();
      await pumpScreen(tester, const SurveysScreen());

      await tester.tap(find.text('I am a mother in the programme'));
      await tester.pumpAndSettle();

      expect(find.text('You need internet for this'), findsOneWidget);
      expect(find.text('Mother sign-in'), findsNothing);
    });

    testWidgets('opens sign-in when the server is reachable', (tester) async {
      sessionWith(MockClient((_) async => ok({'service': 'test'}))).clear();
      await pumpScreen(tester, const SurveysScreen());

      await tester.tap(find.text('I am a guide'));
      await tester.pumpAndSettle();

      expect(find.text('Guide sign-in'), findsOneWidget);
    });

    testWidgets('survey pages use the rounded iOS-style back arrow',
        (tester) async {
      sessionWith(MockClient((_) async => ok({'service': 'test'}))).clear();
      await pumpScreen(tester, const SurveysScreen());
      // The Surveys tab itself has nowhere to go back to.
      expect(find.byIcon(Icons.arrow_back_ios_new_rounded), findsNothing);

      await tester.tap(find.text('I am a mother in the programme'));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.arrow_back_ios_new_rounded), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back), findsNothing);

      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Mother sign-in'), findsNothing);
      expect(find.text('Programme surveys'), findsOneWidget);
    });
  });

  group('Check-in', () {
    testWidgets('sends consent, child and answers', (tester) async {
      Map<String, dynamic>? posted;
      sessionWith(MockClient((r) async {
        if (r.method == 'POST') {
          posted = jsonDecode(r.body) as Map<String, dynamic>;
          return ok({'session_id': 1, 'status': 'completed', 'messages': [], 'next_call_date': '2026-10-30'}, 201);
        }
        return ok(monitoringJson);
      }));
      await pumpScreen(tester, const CheckInScreen(motherId: 7));

      // Questions stay hidden until she agrees.
      expect(find.text('Did your child have diarrhoea?'), findsNothing);
      await tester.tap(find.text('Yes').first);
      await tester.pumpAndSettle();
      expect(find.text('Did your child have diarrhoea?'), findsOneWidget);

      // Sending with an unanswered question is blocked on the phone.
      await tester.scrollUntilVisible(find.text('Send answers'), 300,
          scrollable: find.byType(Scrollable).first);
      await tester.tap(find.text('Send answers'));
      await tester.pumpAndSettle();
      expect(posted, isNull);
      expect(find.textContaining('1 question has no answer yet'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('No').at(1), 300,
          scrollable: find.byType(Scrollable).first);
      await tester.tap(find.text('No').at(1));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.byType(TextField), 300,
          scrollable: find.byType(Scrollable).first);
      await tester.enterText(find.byType(TextField), '72.5');
      await tester.scrollUntilVisible(find.text('Send answers'), 300,
          scrollable: find.byType(Scrollable).first);
      await tester.tap(find.text('Send answers'));
      await tester.pumpAndSettle();

      expect(posted, isNotNull);
      expect(posted!['mother_id'], 7);
      expect(posted!['module'], 'C');
      expect(posted!['child_id'], 31);
      expect(posted!['consent'], 'Yes');
      expect(posted!['answers'], {'C_Q16': 'No', 'C_CHILD_LENGTH_CM': '72.5'});
      expect((posted!['submission_id'] as String).length, greaterThanOrEqualTo(16));
      expect(find.text('Sent'), findsOneWidget);
    });

    testWidgets('shows offline message and keeps the answers', (tester) async {
      sessionWith(MockClient((r) async {
        if (r.method == 'POST') throw http.ClientException('offline');
        return ok(monitoringJson);
      }));
      await pumpScreen(tester, const CheckInScreen(motherId: 7));
      await tester.tap(find.text('No').first); // does not agree today
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Send answers'), 300,
          scrollable: find.byType(Scrollable).first);
      await tester.tap(find.text('Send answers'));
      await tester.pumpAndSettle();

      expect(find.textContaining('No internet connection'), findsOneWidget);
      expect(find.byType(CheckInScreen), findsOneWidget);
    });
  });

  group('Baseline form', () {
    testWidgets('consent "No" ends the interview and sends only Q1', (tester) async {
      Map<String, dynamic>? posted;
      sessionWith(MockClient((r) async {
        if (r.method == 'POST') {
          posted = jsonDecode(r.body) as Map<String, dynamic>;
          return ok({'survey_id': 3, 'status': 'declined', 'notes': []}, 201);
        }
        return ok(baselineJson);
      }));
      await pumpScreen(tester, const BaselineFormScreen(motherId: 7, questionnaire: 'A'));

      await tester.scrollUntilVisible(
          find.text('Does your household have access to a toilet or latrine?'), 300,
          scrollable: find.byType(Scrollable).first);
      await tester.scrollUntilVisible(find.text('No').first, -300,
          scrollable: find.byType(Scrollable).first);
      await tester.tap(find.text('No').first);
      await tester.pumpAndSettle();
      expect(find.text('Does your household have access to a toilet or latrine?'), findsNothing);
      expect(find.textContaining('End the interview'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('Submit questionnaire'), 300,
          scrollable: find.byType(Scrollable).first);
      await tester.tap(find.text('Submit questionnaire'));
      await tester.pumpAndSettle();

      expect(posted!['answers'], {'BA_A_CONSENT': '2'});
      expect(posted!['q'], 'A');
      expect(find.text('Interview ended'), findsOneWidget);
    });

    testWidgets('a mother who is not registered can be added', (tester) async {
      Map<String, dynamic>? posted;
      final requested = <Uri>[];
      sessionWith(MockClient((r) async {
        requested.add(r.url);
        if (r.method == 'POST') {
          posted = jsonDecode(r.body) as Map<String, dynamic>;
          return ok({
            'survey_id': 9,
            'status': 'completed',
            'notes': ['Amongi Rose is now registered with participant ID ZSF-26-0042.'],
            'mother': {'id': 42, 'code': 'ZSF-26-0042', 'name': 'Amongi Rose', 'new': true},
          }, 201);
        }
        return ok({'questionnaire': baselineJson['questionnaire']});
      }));
      await pumpScreen(tester,
          const BaselineFormScreen(motherId: null, questionnaire: 'A'));

      expect(requested.single.queryParameters.containsKey('mother_id'), isFalse);
      expect(find.text('Given when saved'), findsOneWidget);
      await tester.enterText(
          find.widgetWithText(TextFormField, 'Participant name *'), 'Amongi Rose');
      await tester.enterText(
          find.widgetWithText(TextFormField, 'Participant Tel. *'), '0772 555 111');
      await tester.scrollUntilVisible(
          find.text('Does your household have access to a toilet or latrine?'), 300,
          scrollable: find.byType(Scrollable).first);
      await tester.tap(find.text('Yes').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Yes').last);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Submit questionnaire'), 300,
          scrollable: find.byType(Scrollable).first);
      await tester.tap(find.text('Submit questionnaire'));
      await tester.pumpAndSettle();

      expect(posted!['new_mother'], isTrue);
      expect(posted!.containsKey('mother_id'), isFalse);
      expect((posted!['info'] as Map)['participant_name'], 'Amongi Rose');
      expect((posted!['info'] as Map)['participant_tel'], '0772 555 111');
      expect(posted!['answers'], {'BA_A_CONSENT': '1', 'BA_A_LATRINE': '1'});
      expect(find.textContaining('ZSF-26-0042'), findsOneWidget);
    });
  });

  group('Mother sign-in', () {
    testWidgets('asks only for her name', (tester) async {
      sessionWith(MockClient((_) async => ok({}))).clear();
      await pumpScreen(tester, const SignInScreen(kind: SignInKind.participant));
      expect(find.byType(TextFormField), findsOneWidget);
      expect(find.text('Your full name'), findsOneWidget);
      expect(find.textContaining('code'), findsNothing);
      expect(find.textContaining('Phone'), findsNothing);
    });

    testWidgets('picks the right mother when names are shared', (tester) async {
      final bodies = <Map<String, dynamic>>[];
      final session = sessionWith(MockClient((r) async {
        final body = jsonDecode(r.body) as Map<String, dynamic>;
        bodies.add(body);
        if (!body.containsKey('mother_id')) {
          return ok({
            'needs_choice': true,
            'choices': [
              {'id': 7, 'label': 'Kireka · phone ending 221'},
              {'id': 8, 'label': 'Bweyogerere · phone ending 332'},
            ],
          });
        }
        return ok({
          'token': 'c' * 64,
          'participant': {'id': body['mother_id'], 'name': 'Namuli Joy'},
        });
      }));
      session.clear();
      final choices = await session.signInParticipant('namuli joy');
      expect(choices!.map((c) => c.label), contains('Kireka · phone ending 221'));
      expect(session.isSignedIn, isFalse);

      expect(await session.signInParticipant('namuli joy', motherId: 8), isNull);
      expect(session.isParticipant, isTrue);
      expect(session.participantId, 8);
      expect(bodies.last, {'name': 'namuli joy', 'mother_id': 8});
    });
  });
}
