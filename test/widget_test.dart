import 'package:flutter/services.dart';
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
    expect(find.text('Developed by Hussein Hraibi & Layal Abdul Khalek'),
        findsOneWidget);
    final courseCredit =
        find.text('CSCI410 | Lebanese International University');
    await tester.scrollUntilVisible(courseCredit, 80,
        scrollable: find.byType(Scrollable).first);
    expect(courseCredit, findsOneWidget);
    expect(find.text('Start Planning'), findsOneWidget);

    await _tap(tester, 'Start Planning');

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
    expect(find.text('\$12,000.50'), findsNWidgets(2));
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Sara'), findsOneWidget);
    expect(find.text('101'), findsOneWidget);
    expect(find.text('12000.50'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final viewport in [const Size(320, 640), const Size(1280, 800)]) {
    testWidgets('live estimates and reset work at ${viewport.width.toInt()} px',
        (WidgetTester tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = viewport;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const WeddingPlannerApp());
      await _startPlan(tester, '351');

      expect(find.text('Budget Planner'), findsOneWidget);
      expect(find.text('Select package'), findsNWidgets(12));
      expect(find.text(r'$0'), findsOneWidget);
      expect(find.text(r'$15,000'), findsNWidgets(2));
      await _tap(tester, 'View Summary');
      expect(find.text('No services selected.'), findsOneWidget);
      expect(find.text('Select services to estimate affordable guests.'),
          findsOneWidget);
      await _tap(tester, 'Edit selections');

      await _openPackages(tester, 'Venue');
      final unavailableHall = find
          .text('Wedding hall · \$3,500\n'
              'Up to 300 seated guests\nUnavailable for 351 guests')
          .last;
      expect(unavailableHall, findsOneWidget);
      final hallBounds = tester.getRect(unavailableHall);
      expect(hallBounds.left, greaterThanOrEqualTo(0));
      expect(hallBounds.right, lessThanOrEqualTo(viewport.width));
      await tester.tap(unavailableHall, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.text(r'$0'), findsOneWidget);
      await _choosePackage(
          tester, 'Beach resort · \$7,500\nUp to 500 seated guests');
      expect(find.text(r'$7,500'), findsNWidgets(3));

      await _openPackages(tester, 'Catering');
      await _choosePackage(
          tester, r'Traditional Lebanese buffet · $35 / guest');
      expect(find.text(r'351 guests × $35 per guest'), findsOneWidget);
      expect(find.text(r'$19,785'), findsOneWidget);
      await _openPackages(tester, 'Drinks');
      await _choosePackage(tester, r'Open bar · $20 / guest');
      expect(find.text(r'$26,805'), findsOneWidget);
      await _openPackages(tester, 'Drinks');
      await _choosePackage(tester, r'None · $0');
      await _openPackages(tester, 'Hair and makeup');
      await _choosePackage(tester, r'On-site bridal hair and makeup · $1,100');
      expect(find.text(r'$20,885'), findsOneWidget);
      expect(find.text(r'$5,885'), findsOneWidget);
      await _tap(tester, 'View Summary');
      expect(find.text('Sara & Omar'), findsOneWidget);
      expect(find.text(r'$20,885'), findsOneWidget);
      expect(find.text(r'$5,885'), findsOneWidget);
      expect(find.text('Potential savings'), findsOneWidget);
      expect(find.text(r'Save $900'), findsOneWidget);
      expect(find.textContaining('Up to 182 guests'), findsOneWidget);
      expect(find.text(r'Beach resort · $7,500'), findsOneWidget);
      expect(find.text('Drinks'), findsNothing);
      expect(find.text(r'On-site bridal hair and makeup · $1,100'),
          findsOneWidget);
      await _tap(tester, 'Edit selections');
      expect(find.text('On-site bridal hair and makeup'), findsOneWidget);

      await _tap(tester, 'Venue');
      expect(find.text(r'$13,385'), findsOneWidget);
      expect(find.text('Beach resort'), findsOneWidget);
      await _tap(tester, 'View Summary');
      expect(find.text('Not selected'), findsOneWidget);
      await _tap(tester, 'Start a new plan');
      await _tap(tester, 'Cancel');
      expect(find.text('Sara & Omar'), findsOneWidget);
      await _tap(tester, 'Start a new plan');
      await _tap(tester, 'Reset plan');

      await _startPlan(tester, '101');
      expect(find.text('Select package'), findsNWidgets(12));
      expect(find.text(r'$0'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('editing the guest count excludes an undersized saved venue',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const WeddingPlannerApp());
    await _startPlan(tester, '300');
    await _openPackages(tester, 'Venue');
    await _choosePackage(
        tester, 'Wedding hall · \$3,500\nUp to 300 seated guests');
    expect(find.text(r'$11,500'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.enterText(find.bySubtype<FormField<String>>().at(3), '601');
    await _tap(tester, 'Next');
    expect(find.text('Select package'), findsNWidgets(12));
    expect(find.text(r'$0'), findsOneWidget);
    expect(find.text('Wedding hall cannot seat 601 guests and is excluded.'),
        findsOneWidget);
    expect(
        find.text(
            'No listed venue fits. Reduce the guest count or arrange a venue separately.'),
        findsOneWidget);
    await _openPackages(tester, 'Venue');
    expect(find.textContaining('Unavailable for 601 guests'),
        findsAtLeastNWidgets(4));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    await _tap(tester, 'View Summary');
    expect(
        find.text(
            'The previous venue cannot seat this guest count and is excluded.'),
        findsOneWidget);
    expect(find.text('No services selected.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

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
  await _tapTarget(tester, find.text(text));
}

Future<void> _openPackages(WidgetTester tester, String category) async {
  await _tapTarget(tester, find.byKey(ValueKey(category)));
}

Future<void> _choosePackage(WidgetTester tester, String label) async {
  // DropdownMenu also builds hidden labels to measure its width.
  final item = find.text(label).hitTestable();
  expect(item, findsOneWidget);
  await tester.tap(item);
  await tester.pumpAndSettle();
}

Future<void> _tapTarget(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _startPlan(WidgetTester tester, String guests) async {
  await _tap(tester, 'Start Planning');
  final details = find.bySubtype<FormField<String>>();
  await tester.enterText(details.at(0), 'Sara');
  await tester.enterText(details.at(1), 'Omar');
  await _tapTarget(tester, details.at(2));
  await _tap(tester, 'OK');
  await tester.enterText(details.at(3), guests);
  await tester.enterText(details.at(4), '15000');
  await _tap(tester, 'Next');
}
