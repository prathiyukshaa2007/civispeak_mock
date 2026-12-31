import 'package:civispeak/app.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Splash screen displays logo, tagline, and loading animation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CiviSpeakApp());
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('CiviSpeak'), findsOneWidget);
    expect(find.text('Your voice for a better community'), findsOneWidget);
    expect(find.text('Loading your community...'), findsOneWidget);
    expect(find.byIcon(Icons.record_voice_over_rounded), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.text('Community Pulse'), findsOneWidget);
  });

  testWidgets('CiviSpeak home screen renders and filters issues', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CiviSpeakApp(showSplash: false));

    final homeScrollable = find.byType(Scrollable).first;
    expect(find.text('CiviSpeak'), findsOneWidget);
    expect(find.text('Welcome back, Civic Member'), findsOneWidget);
    expect(find.text('Quick Access'), findsOneWidget);
    expect(find.text('Explore Services'), findsOneWidget);
    expect(find.text('Report Issue'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Government Service Opportunities'),
      200,
      scrollable: homeScrollable,
    );
    expect(find.text('Government Service Opportunities'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Service Categories'),
      200,
      scrollable: homeScrollable,
    );
    expect(find.text('Service Categories'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Streetlight outage near Central Park'),
      250,
      scrollable: homeScrollable,
    );
    expect(find.text('Streetlight outage near Central Park'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.widgetWithText(ChoiceChip, 'Roads'),
      -250,
      scrollable: homeScrollable,
    );
    await tester.tap(find.widgetWithText(ChoiceChip, 'Roads'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Pothole forming on Main Avenue'),
      250,
      scrollable: homeScrollable,
    );
    expect(find.text('Pothole forming on Main Avenue'), findsOneWidget);
    expect(find.text('Streetlight outage near Central Park'), findsNothing);
  });

  testWidgets('Can submit a new civic issue report', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CiviSpeakApp(showSplash: false));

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

    await tester.scrollUntilVisible(
      find.text('Broken park bench'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Broken park bench'), findsOneWidget);
  });

  testWidgets('Bottom navigation switches between all four tabs', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CiviSpeakApp(showSplash: false));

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

  testWidgets('Tapping a service opportunity opens Project Details screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CiviSpeakApp(showSplash: false));

    await tester.scrollUntilVisible(
      find.text('Smart Road & Pothole Repair Program'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Smart Road & Pothole Repair Program'));
    await tester.pumpAndSettle();

    expect(find.text('Project Details'), findsOneWidget);
    expect(find.text('Domain'), findsOneWidget);
    expect(find.text('Description'), findsOneWidget);
    expect(find.text('Outcome'), findsOneWidget);
    expect(find.text('Urban Infrastructure'), findsOneWidget);
  });
}
