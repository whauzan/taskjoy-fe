import 'package:flutter_test/flutter_test.dart';
import 'package:taskjoy/app.dart';

void main() {
  testWidgets('TaskJoy app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const TaskJoyApp());

    // Verify that the welcome screen is displayed
    expect(find.text('TaskJoy'), findsOneWidget);
    expect(find.text('Get things done with joy!'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
  });
}
