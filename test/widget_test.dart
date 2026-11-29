import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:wedding_planner/main.dart';
import 'package:wedding_planner/models/wedding_estimate.dart';
import 'package:wedding_planner/widgets/common.dart';

void main() {
  testWidgets('home screen renders and Start Planning opens details',
      (WidgetTester tester) async {
    await tester.pumpWidget(const WeddingPlannerApp());

    expect(find.text('Welcome to Wedding Planner'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    expect(find.text('Start Planning'), findsOneWidget);

    await tester.tap(find.text('Start Planning'));
    await tester.pumpAndSettle();

    expect(find.text('Wedding Details'), findsOneWidget);
    expect(find.text("Bride's name"), findsOneWidget);
    expect(find.text("Groom's name"), findsOneWidget);
  });

  testWidgets('details validate and preserve the budget at mobile width',
      (WidgetTester tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 640);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const WeddingPlannerApp());
    await tester.tap(find.text('Start Planning'));
    await tester.pumpAndSettle();

    final fields = find.bySubtype<FormField<String>>();
    final next = find.text('Next');
    await tester.enterText(fields.at(3), '1001');
    await tester.enterText(fields.at(4), 'NaN');
    await tester.ensureVisible(next);
    await tester.tap(next);
    await tester.pumpAndSettle();

    expect(find.text('Choose the wedding date'), findsOneWidget);
    expect(find.text('Enter a whole number from 1 to 1,000'), findsOneWidget);
    expect(find.text('Enter a budget greater than zero'), findsOneWidget);
    expect(find.text('Budget Planner'), findsNothing);

    await tester.ensureVisible(fields.at(0));
    await tester.enterText(fields.at(0), 'Sara');
    await tester.enterText(fields.at(1), 'Omar');
    await tester.ensureVisible(fields.at(2));
    await tester.tap(fields.at(2));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.enterText(fields.at(3), '101');
    await tester.enterText(fields.at(4), '12000.50');
    await tester.ensureVisible(next);
    await tester.tap(next);
    await tester.pumpAndSettle();

    expect(find.text('Budget Planner'), findsOneWidget);
    expect(find.text('\$12,000.50'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Sara'), findsOneWidget);
    expect(find.text('101'), findsOneWidget);
    expect(find.text('12000.50'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final viewport in [const Size(360, 640), const Size(1280, 800)]) {
    testWidgets('live estimates and reset work at ${viewport.width.toInt()} px',
        (WidgetTester tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = viewport;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const WeddingPlannerApp());
      await _tap(tester, 'Start Planning');
      final details = find.bySubtype<FormField<String>>();
      await tester.enterText(details.at(0), 'Sara');
      await tester.enterText(details.at(1), 'Omar');
      await tester.ensureVisible(details.at(2));
      await tester.tap(details.at(2));
      await tester.pumpAndSettle();
      await _tap(tester, 'OK');
      await tester.enterText(details.at(3), '351');
      await tester.enterText(details.at(4), '15000');
      await _tap(tester, 'Next');

      expect(find.text('Budget Planner'), findsOneWidget);
      expect(find.text(r'$21,188'), findsOneWidget);
      expect(find.text('Invitations'), findsNothing);
      expect(find.text(r'351 guests × $35 per guest'), findsOneWidget);
      expect(find.text(r'351 servings × $3 per serving'), findsOneWidget);
      expect(
          find.text(r'$300 setup + 36 tables × $50 per table'), findsOneWidget);
      await _tap(tester, 'Wedding hall');
      await _tap(tester, r'Beach resort · $7,500');
      expect(find.text(r'$25,188'), findsOneWidget);
      await _tap(tester, 'Soft drinks and juices');
      await _tap(tester, r'Open bar · $20 / guest');
      expect(find.text(r'$32,208'), findsOneWidget);
      await _tap(tester, 'Open bar');
      await _tap(tester, r'None · $0');
      await _tap(tester, 'Bridal makeup at the salon');
      await _tap(tester, r'On-site bridal hair and makeup · $1,100');
      expect(find.text(r'$26,088'), findsOneWidget);
      expect(find.text(r'$11,088'), findsOneWidget);
      await _tap(tester, 'View Summary');
      expect(find.text('Sara & Omar'), findsOneWidget);
      expect(find.text(r'$26,088'), findsOneWidget);
      expect(find.text(r'$11,088'), findsOneWidget);
      expect(find.text('Potential savings'), findsOneWidget);
      expect(find.text(r'Save $900'), findsOneWidget);
      expect(find.textContaining('Up to 93 guests'), findsOneWidget);
      expect(find.text(r'Beach resort · $7,500'), findsOneWidget);
      expect(find.text('Drinks'), findsNothing);
      expect(find.text(r'On-site bridal hair and makeup · $1,100'),
          findsOneWidget);
      expect(
        find.text('Your guest count exceeds this example venue capacity.'),
        findsOneWidget,
      );
      await _tap(tester, 'Edit selections');
      expect(find.text('On-site bridal hair and makeup'), findsOneWidget);
      expect(find.text('Beach resort'), findsOneWidget);

      await _tap(tester, 'Venue');
      expect(find.text(r'$18,588'), findsOneWidget);
      await _tap(tester, 'View Summary');
      expect(find.text('Your guest count exceeds this example venue capacity.'),
          findsNothing);
      await _tap(tester, 'Start a new plan');
      await _tap(tester, 'Cancel');
      expect(find.text('Sara & Omar'), findsOneWidget);
      await _tap(tester, 'Start a new plan');
      await _tap(tester, 'Reset plan');

      await _tap(tester, 'Start Planning');
      expect(find.text('Sara'), findsNothing);
      expect(find.text('351'), findsNothing);
      expect(find.text('15000'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('home content stays narrow in a desktop browser', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1280, 800);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const WeddingPlannerApp());
    expect(tester.getSize(find.text('Start Planning')).width, lessThan(680));
    expect(tester.getSize(find.byType(ListView)).width, 680);
  });

  testWidgets('the budget result labels remaining, exact and exceeded amounts',
      (tester) async {
    for (final scenario in {
      1500.50: [r'$500.50', 'Remaining budget'],
      1000.0: [r'$0', 'Exactly on budget'],
      750.0: [r'$250', 'Over budget by'],
    }.entries) {
      await tester.pumpWidget(WidgetsApp(
        color: const Color(0xFFFFFFFF),
        builder: (context, child) => Align(
          alignment: Alignment.topCenter,
          child: BudgetTotals(
            budget: scenario.key,
            estimate: WeddingEstimate(
              lineCosts: const [1000],
              total: 1000,
              remaining: scenario.key - 1000,
              affordableGuests: null,
              suggestions: const [],
            ),
            prominent: true,
          ),
        ),
      ));
      expect(find.text(scenario.value[0]), findsOneWidget);
      expect(find.text(scenario.value[1]), findsOneWidget);
      expect(find.text('Estimate pending'), findsNothing);
    }
  });
}

Future<void> _tap(WidgetTester tester, String text) async {
  final target = find.text(text);
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}
