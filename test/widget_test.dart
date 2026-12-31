import 'package:civispeak/app.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('CiviSpeak home screen renders and filters issues', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CiviSpeakApp());

    expect(find.text('CiviSpeak'), findsOneWidget);
    expect(find.text('Report Issue'), findsOneWidget);
    expect(find.text('Streetlight outage near Central Park'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Roads'));
    await tester.pumpAndSettle();

    expect(find.text('Pothole forming on Main Avenue'), findsOneWidget);
    expect(find.text('Streetlight outage near Central Park'), findsNothing);
  });

  testWidgets('Can submit a new civic issue report', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CiviSpeakApp());

    await tester.tap(find.text('Report Issue'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Issue title'),
      'Broken park bench',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Location'),
      'Oakwood Park North',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Description'),
      'One wooden slat is cracked near the playground.',
    );

    await tester.tap(find.text('Submit Report'));
    await tester.pumpAndSettle();

    expect(find.text('Broken park bench'), findsOneWidget);
  });

  testWidgets('Bottom navigation switches between all four tabs', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CiviSpeakApp());

    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    expect(find.text('Topics'), findsOneWidget);

    await tester.tap(find.text('Requests'));
    await tester.pumpAndSettle();
    expect(find.text('New'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Civic Member'), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('Community Pulse'), findsOneWidget);
  });
}
