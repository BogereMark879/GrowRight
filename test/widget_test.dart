// Smoke tests for the GrowRight user flow.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:growright/main.dart';
import 'package:growright/models/screening_result.dart';
import 'package:growright/screens/about_screen.dart';
import 'package:growright/screens/charts_screen.dart';
import 'package:growright/screens/check_screen.dart';
import 'package:growright/screens/compare_tab.dart';
import 'package:growright/screens/learn_screen.dart';
import 'package:growright/screens/result_screen.dart';
import 'package:growright/theme/app_theme.dart';
import 'package:growright/screens/welcome_screen.dart';
import 'package:growright/widgets/brand.dart';
import 'package:growright/widgets/child_figure.dart';

void main() {
  Future<void> openApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const GrowRightApp());
  }

  testWidgets('Welcome screen shows name and disclaimer', (tester) async {
    tester.view.physicalSize = const Size(1650, 3000);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: WelcomeScreen()));
    expect(find.text('GrowRight'), findsOneWidget);
    expect(
        find.textContaining('does not provide medical diagnosis or treatment'),
        findsOneWidget);
    expect(find.textContaining('identify possible stunting early'),
        findsOneWidget);
  });

  testWidgets('No personal data is requested', (tester) async {
    await openApp(tester);
    await tester.tap(find.text('I understand — start'));
    await tester.pumpAndSettle();

    expect(find.text('Check growth'), findsOneWidget);
    expect(find.textContaining('name'), findsNothing);
    expect(find.textContaining('phone'), findsNothing);
    // Only one free-text field: the measurement.
    expect(find.byType(TextFormField), findsOneWidget);
  });

  testWidgets('Missing sex shows an error', (tester) async {
    await openApp(tester);
    await tester.tap(find.text('I understand — start'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Calculate Z-score'), 300,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Calculate Z-score'));
    await tester.pumpAndSettle();
    expect(find.text("Please select the child's sex."), findsOneWidget);
  });

  testWidgets('Tabs show charts, learn and about', (tester) async {
    await openApp(tester);
    await tester.tap(find.text('I understand — start'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Charts'));
    await tester.pumpAndSettle();
    expect(find.text('WHO growth charts'), findsOneWidget);

    await tester.tap(find.byTooltip('Show table'));
    await tester.pumpAndSettle();
    expect(find.text('Median'), findsOneWidget);

    await tester.tap(find.text('Learn'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('What is a Z-score?'), 300,
        scrollable: find.byType(Scrollable).first);
    expect(find.text('What is a Z-score?'), findsOneWidget);

    await tester.tap(find.text('About'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Your privacy'), 300,
        scrollable: find.byType(Scrollable).first);
    expect(find.text('Your privacy'), findsOneWidget);
  });

  testWidgets('Growth chart guidance matches sex and age range',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: ChartsScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Girls: 0–2 years'), findsOneWidget);
    expect(find.text('WHO Length-for-Age Chart'), findsOneWidget);
    expect(find.text('Children under 2 years are measured lying down.'),
        findsOneWidget);
    expect(find.textContaining('Children below 2 years'), findsNothing);
    expect(find.text('Severe stunting line'), findsOneWidget);
    expect(find.text('Stunting line (−2)'), findsOneWidget);
    expect(find.text('+2 / +3 SD'), findsNothing);
    await tester.scrollUntilVisible(
      find.textContaining('GREEN – Normal'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.textContaining('GREEN – Normal'), findsWidgets);
    expect(find.textContaining('ORANGE – Stunted'), findsWidgets);
    expect(find.textContaining('RED – Severely stunted'), findsWidgets);
    expect(find.textContaining('Standing up gives about 0.7 cm less'),
        findsNothing);

    final chartScroll = find.byType(Scrollable).last;
    tester.state<ScrollableState>(chartScroll).position.jumpTo(0);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Boys'));
    await tester.pumpAndSettle();
    expect(find.text('Boys: 0–2 years'), findsOneWidget);
    expect(find.text('WHO Length-for-Age Chart'), findsOneWidget);
    expect(find.text('Children under 2 years are measured lying down.'),
        findsOneWidget);

    tester.state<ScrollableState>(chartScroll).position.jumpTo(0);
    await tester.pumpAndSettle();
    await tester.tap(find.text('2–5 yrs'));
    await tester.pumpAndSettle();
    expect(find.text('Boys: 2–5 years'), findsOneWidget);
    expect(find.text('WHO Height-for-Age Chart'), findsOneWidget);
    expect(
        find.text('Children aged 2 years and above are measured standing up.'),
        findsOneWidget);

    tester.state<ScrollableState>(chartScroll).position.jumpTo(0);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Girls'));
    await tester.pumpAndSettle();
    expect(find.text('Girls: 2–5 years'), findsOneWidget);
  });

  testWidgets('Normal vs Stunted tab omits weight and removed sections',
      (tester) async {
    tester.view.physicalSize = const Size(1650, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: CompareTab())),
    );
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView), const Offset(0, -1000));
    await tester.pumpAndSettle();
    expect(find.text('Height'), findsWidgets);
    expect(find.text('Weight'), findsNothing);

    await tester.drag(find.byType(ListView), const Offset(0, -5000));
    await tester.pumpAndSettle();
    expect(find.text('Stunting is checked by HEIGHT.'), findsNothing);
    expect(find.text('You cannot always see stunting.'), findsNothing);
    expect(find.text('How to see the difference'), findsNothing);
    expect(find.text('Why stunting matters'), findsNothing);
    expect(find.text('How to prevent stunting'), findsNothing);
  });

  testWidgets('Brand footer emphasizes GrowRight and slogan', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: BrandFooter()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('GrowRight'), findsOneWidget);
    expect(find.text('A growth screening app'), findsOneWidget);
    expect(find.text('Give your child'), findsOneWidget);
    expect(find.text('The best start in life'), findsOneWidget);
    expect(tester.widget<Text>(find.text('GrowRight')).style?.fontWeight,
        FontWeight.w800);
    for (final text in ['Give your child', 'The best start in life']) {
      final style = tester.widget<Text>(find.text(text)).style;
      expect(style?.fontFamily, 'serif');
      expect(style?.fontWeight, FontWeight.w800);
      expect(style?.fontStyle, FontStyle.italic);
    }
  });

  testWidgets('Normal result headline omits exclamation and child figure',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    const result = ScreeningResult(
      sex: Sex.female,
      zScore: 0,
      classification: GrowthClassification.normal,
      ageInDays: 365,
      ageInMonths: 12,
      usedLengthStandard: true,
      measurementWasAdjusted: false,
      enteredValueCm: 75,
      adjustedValueCm: 75,
      median: 75,
      s: 0.05,
    );
    await tester.pumpWidget(
      const MaterialApp(home: ResultScreen(result: result)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Your child is growing well'), findsOneWidget);
    expect(find.text('Your child is growing well!'), findsNothing);
    expect(find.byType(ChildFigure), findsNothing);

    await tester.scrollUntilVisible(
      find.text('Your child next to a healthy child'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Normal child\n(average)'), findsOneWidget);
    expect(find.text('Healthy child\n(average)'), findsNothing);
    expect(find.textContaining('cm shorter than an average'), findsNothing);
    expect(find.textContaining('cm taller than an average'), findsNothing);
    expect(find.textContaining('about the same height as an average'),
        findsNothing);

    await tester.scrollUntilVisible(
      find.text('For health workers'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -120));
    await tester.pumpAndSettle();
    await tester.tap(find.text('For health workers'));
    await tester.pumpAndSettle();
    expect(find.textContaining('WHO categories:'), findsNothing);
    expect(find.text('−2 SD (stunted)'), findsOneWidget);
    expect(find.text('−3 SD (severely stunted)'), findsOneWidget);
    expect(find.textContaining('M and S come from the WHO'), findsNothing);
    expect(
      GrowthClassification.severelyStunted.simpleMessage,
      contains('Requires immediate assessment'),
    );

    tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position
        .jumpTo(0);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Growth chart · Girls · birth to 2 years'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Severe stunting line'), findsOneWidget);
    expect(find.text('Stunting line'), findsOneWidget);
    expect(find.text('Stunting line (−2)'), findsNothing);
  });

  testWidgets('Learn page uses updated stunting and measuring guidance',
      (tester) async {
    tester.view.physicalSize = const Size(1650, 4000);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: LearnScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Stunting in simple words'), findsOneWidget);
    expect(find.textContaining('poor-quality diets and repeated infections'),
        findsOneWidget);
    expect(find.text('Measure your child from 0 to 2 years (lying down)'),
        findsOneWidget);
    expect(
        find.textContaining('• A flat floor or firm surface.'), findsOneWidget);
    expect(
        find.textContaining('• Two people to help.\n\nSteps:'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.semanticLabel ==
                'A child lying down while being measured from head to feet.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('Two books or other straight, flat objects'),
        findsOneWidget);
    expect(find.textContaining('household method gives an estimate'),
        findsOneWidget);
    await tester.tap(
      find.text('Measure your child from 2 to 5 years (standing up)'),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('• A flat wall.'), findsOneWidget);
    expect(find.textContaining('• A pencil.\n\nSteps:'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.semanticLabel ==
                'A child standing against a wall while being measured.',
      ),
      findsOneWidget,
    );

    TextSpan? findLabel(TextSpan span, String label) {
      if (span.text == label) return span;
      for (final child in span.children ?? const <InlineSpan>[]) {
        if (child is TextSpan) {
          final match = findLabel(child, label);
          if (match != null) return match;
        }
      }
      return null;
    }

    final instructionBodies = tester.widgetList<RichText>(
      find.byWidgetPredicate(
        (widget) =>
            widget is RichText &&
            widget.text.toPlainText().startsWith('What you need:'),
      ),
    );
    expect(instructionBodies.length, 2);
    for (final body in instructionBodies) {
      final span = body.text as TextSpan;
      for (final label in ['What you need:', 'Steps:']) {
        expect(findLabel(span, label)?.style?.fontWeight, FontWeight.w800);
      }
    }
  });

  testWidgets('Learn color labels and prevention order are updated',
      (tester) async {
    tester.view.physicalSize = const Size(1650, 4000);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: LearnScreen()));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('What do the colours mean?'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -120));
    await tester.pumpAndSettle();
    await tester.tap(find.text('What do the colours mean?'));
    await tester.pumpAndSettle();

    TextSpan? findSpan(InlineSpan span, String text) {
      if (span is! TextSpan) return null;
      if (span.text == text) return span;
      for (final child in span.children ?? const <InlineSpan>[]) {
        final match = findSpan(child, text);
        if (match != null) return match;
      }
      return null;
    }

    for (final entry in {
      'GREEN': AppColors.normal,
      'ORANGE': AppColors.stunted,
      'RED': AppColors.severelyStunted,
    }.entries) {
      final pointFinder = find.byWidgetPredicate(
        (widget) =>
            widget is RichText &&
            widget.text.toPlainText().startsWith('${entry.key} —'),
      );
      expect(pointFinder, findsOneWidget);
      final point = tester.widget<RichText>(pointFinder);
      expect(findSpan(point.text, entry.key)?.style?.color, entry.value);
    }

    tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position
        .jumpTo(0);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('How to prevent stunting'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -120));
    await tester.pumpAndSettle();
    await tester.tap(find.text('How to prevent stunting'));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('Healthy pregnancy')).dy,
      lessThan(tester.getTopLeft(find.text('Proper breastfeeding')).dy),
    );
  });

  testWidgets('Check child date labels appear above their fields',
      (tester) async {
    tester.view.physicalSize = const Size(1650, 3000);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: CheckScreen())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Is the child a boy or a girl'), findsOneWidget);
    expect(find.text('Girls and boys grow differently'), findsOneWidget);
    expect(find.text('Date of birth'), findsOneWidget);
    expect(find.text('Date of measurement'), findsOneWidget);

    final dateFields = find.byType(InputDecorator);
    expect(
      tester.getBottomLeft(find.text('Date of birth')).dy,
      lessThan(tester.getTopLeft(dateFields.at(0)).dy),
    );
    expect(
      tester.getBottomLeft(find.text('Date of measurement')).dy,
      lessThan(tester.getTopLeft(dateFields.at(1)).dy),
    );

    await tester.tap(find.text('Date of birth'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    final ageText = find.textContaining('Your child\'s age:');
    expect(ageText, findsOneWidget);
    final ageValue = tester.widget<Text>(ageText).data!;
    expect(
      RegExp(r"^Your child's age: \d+\.\d{2} months$").hasMatch(ageValue),
      isTrue,
    );
  });

  testWidgets('About contact includes the organization website',
      (tester) async {
    tester.view.physicalSize = const Size(1650, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: AboutScreen()));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('https://zerostuntingfoundation.com'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('https://zerostuntingfoundation.com'), findsOneWidget);
  });
}
