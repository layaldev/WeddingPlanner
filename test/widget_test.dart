import 'package:flutter_test/flutter_test.dart';

import 'package:wedding_planner/main.dart';

void main() {
  testWidgets('home screen renders and Start Planning opens details',
      (WidgetTester tester) async {
    await tester.pumpWidget(const WeddingPlannerApp());

    expect(find.text('Welcome to Wedding Planner'), findsOneWidget);
    expect(find.text('Start Planning'), findsOneWidget);
    expect(find.text('View Wedding Summary'), findsOneWidget);

    await tester.tap(find.text('Start Planning'));
    await tester.pumpAndSettle();

    expect(find.text('Wedding Details'), findsOneWidget);
    expect(find.text("Bride's name"), findsOneWidget);
    expect(find.text("Groom's name"), findsOneWidget);
  });
}
