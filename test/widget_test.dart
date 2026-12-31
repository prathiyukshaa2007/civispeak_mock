import 'package:civispeak/app.dart';
import 'package:civispeak/core/utils/app_error_handler.dart';
import 'package:civispeak/firebase_options.dart';
import 'package:civispeak/screens/admin_dashboard_screen.dart';
import 'package:civispeak/services/auth_service.dart';
import 'package:civispeak/services/connection_service.dart';
import 'package:civispeak/services/firebase_bootstrap.dart';
import 'package:civispeak/services/firestore_service.dart';
import 'package:civispeak/services/notification_service.dart';
import 'package:civispeak/widgets/error_state_view.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

AuthService _signedInAuth() => AuthService(
  initialUser: const AuthUser(
    name: 'Civic Member',
    email: 'citizen@civispeak.org',
    district: 'Downtown District',
  ),
);

void main() {
  testWidgets('Splash screen displays logo, tagline, and fades to login', (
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

    expect(find.text('Sign In'), findsOneWidget);
  });

  testWidgets('Can sign in with demo email and password', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CiviSpeakApp(showSplash: false));

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'citizen@civispeak.org',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'password123',
    );
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    expect(find.text('Community Pulse'), findsOneWidget);
  });

  testWidgets('Can register a new account and sign out from Profile', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CiviSpeakApp(showSplash: false));

    await tester.ensureVisible(find.text('Create Account'));
    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full Name'),
      'Alex Morgan',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'alex@civispeak.org',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'District / Neighborhood'),
      'Westside',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'secure123',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Confirm Password'),
      'secure123',
    );

    final submitButton = find.widgetWithText(FilledButton, 'Create Account');
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    expect(find.text('Community Pulse'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Alex Morgan'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Log Out'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Log Out'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Log Out'));
    await tester.pumpAndSettle();

    expect(find.text('Sign In'), findsOneWidget);
  });

  testWidgets('Password recovery sends reset confirmation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CiviSpeakApp(showSplash: false));

    await tester.tap(find.text('Forgot Password?'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'citizen@civispeak.org',
    );
    await tester.tap(find.text('Send Reset Link'));
    await tester.pumpAndSettle();

    expect(find.text('Recovery Email Sent'), findsOneWidget);
  });

  testWidgets('CiviSpeak home screen renders and filters issues', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      CiviSpeakApp(showSplash: false, authService: _signedInAuth()),
    );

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
    await tester.pumpWidget(
      CiviSpeakApp(showSplash: false, authService: _signedInAuth()),
    );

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
    await tester.pumpWidget(
      CiviSpeakApp(showSplash: false, authService: _signedInAuth()),
    );

    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    expect(find.text('Language Practice Opportunities'), findsOneWidget);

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
    await tester.pumpWidget(
      CiviSpeakApp(showSplash: false, authService: _signedInAuth()),
    );

    final targetService = find.text('Smart Road & Pothole Repair Program');
    await tester.scrollUntilVisible(
      targetService,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(targetService);
    await tester.pumpAndSettle();
    await tester.tap(targetService);
    await tester.pumpAndSettle();

    expect(find.text('Project Details'), findsOneWidget);
    expect(find.text('Domain'), findsOneWidget);
    expect(find.text('Description'), findsOneWidget);
    expect(find.text('Outcome'), findsOneWidget);
    expect(find.text('Urban Infrastructure'), findsOneWidget);
  });

  testWidgets('Can edit user profile details from Profile screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      CiviSpeakApp(showSplash: false, authService: _signedInAuth()),
    );

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    expect(find.text('Civic Member'), findsOneWidget);
    expect(find.text('citizen@civispeak.org'), findsOneWidget);

    await tester.tap(find.text('Edit Account Details'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full Name'),
      'Jordan Lee',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'jordan@civispeak.org',
    );

    await tester.scrollUntilVisible(
      find.text('Save Changes'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();

    expect(find.text('Jordan Lee'), findsOneWidget);
    expect(find.text('jordan@civispeak.org'), findsOneWidget);
  });

  testWidgets('Explore filters language practice opportunities by category', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      CiviSpeakApp(showSplash: false, authService: _signedInAuth()),
    );

    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();

    expect(find.text('Language Practice Opportunities'), findsOneWidget);
    expect(find.text('Town Hall Speaking Circle'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Writing'));
    await tester.pumpAndSettle();

    expect(find.text('Public Form & Letter Workshop'), findsOneWidget);
    expect(find.text('Town Hall Speaking Circle'), findsNothing);
  });

  testWidgets('Can post and save a new opportunity in Explore', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      CiviSpeakApp(showSplash: false, authService: _signedInAuth()),
    );

    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Post'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Title'),
      'Evening Civic Debate Group',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Location'),
      'Central Library Room 2',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Description'),
      'Friendly practice session for discussing local city updates.',
    );

    await tester.scrollUntilVisible(
      find.text('Save Opportunity'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Save Opportunity'));
    await tester.pumpAndSettle();

    expect(find.text('Evening Civic Debate Group'), findsOneWidget);
    expect(find.text('Central Library Room 2'), findsOneWidget);
  });

  testWidgets('Opportunity details displays requirements, availability, and connect', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      CiviSpeakApp(showSplash: false, authService: _signedInAuth()),
    );

    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Town Hall Speaking Circle'));
    await tester.pumpAndSettle();

    expect(find.text('Opportunity Details'), findsOneWidget);
    expect(find.text('Requirements'), findsOneWidget);
    expect(find.text('Availability'), findsOneWidget);
    expect(find.text('12 joined'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Connect with Participants'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Connect with Participants'));
    await tester.pumpAndSettle();

    expect(find.text('Connected'), findsOneWidget);
    expect(find.text('13 joined'), findsOneWidget);
  });

  testWidgets('Can accept and reject incoming participant connection requests', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      CiviSpeakApp(showSplash: false, authService: _signedInAuth()),
    );

    await tester.tap(find.text('Requests'));
    await tester.pumpAndSettle();

    expect(find.text('Participant Connections'), findsOneWidget);
    expect(find.text('Maya Patel'), findsOneWidget);
    expect(find.text('David Kim'), findsOneWidget);
    expect(find.text('2 pending'), findsOneWidget);

    await tester.tap(find.text('Accept').first);
    await tester.pumpAndSettle();
    expect(find.text('Accepted'), findsWidgets);
    expect(find.textContaining('Accepted by you'), findsOneWidget);
    expect(find.text('1 pending'), findsOneWidget);

    await tester.tap(find.text('Reject').first);
    await tester.pumpAndSettle();
    expect(find.text('Rejected'), findsWidgets);
    expect(find.textContaining('Declined by you'), findsOneWidget);
    expect(find.text('0 pending'), findsOneWidget);

    expect(find.textContaining('Requested:'), findsWidgets);
    expect(find.textContaining('Updated:'), findsWidgets);
  });

  testWidgets('App-wide search filters opportunities by title and language', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      CiviSpeakApp(showSplash: false, authService: _signedInAuth()),
    );

    await tester.tap(find.byTooltip('Search').first);
    await tester.pumpAndSettle();

    expect(find.text('Search CiviSpeak'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('Location'), findsOneWidget);

    await tester.enterText(
      find.byType(TextField),
      'Town Hall',
    );
    await tester.pumpAndSettle();

    expect(find.text('Town Hall Speaking Circle'), findsOneWidget);
    expect(find.text('Public Form & Letter Workshop'), findsNothing);

    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ChoiceChip, 'Multilingual'));
    await tester.pumpAndSettle();

    expect(find.text('Civic Vocabulary & Rights Club'), findsOneWidget);
    expect(find.text('Town Hall Speaking Circle'), findsNothing);
  });

  testWidgets('In-app notifications display read/unread and mark as read', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      CiviSpeakApp(showSplash: false, authService: _signedInAuth()),
    );

    await tester.tap(find.byTooltip('Notifications'));
    await tester.pumpAndSettle();

    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('Unread (2)'), findsOneWidget);
    expect(find.text('Read (1)'), findsOneWidget);

    await tester.tap(find.text('New request from Maya Patel'));
    await tester.pumpAndSettle();

    expect(find.text('Unread (1)'), findsOneWidget);
    expect(find.text('Read (2)'), findsOneWidget);

    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();

    expect(find.text('Unread (0)'), findsOneWidget);
    expect(find.text('Read (3)'), findsOneWidget);
  });

  test('Firebase bootstrap skips gracefully with placeholder options', () async {
    expect(DefaultFirebaseOptions.isConfigured, isFalse);
    final initialized = await FirebaseBootstrap.initialize();
    expect(initialized, isFalse);
  });

  test('FirestoreService defines collections and handles offline CRUD safely', () async {
    expect(FirestoreService.usersCollection, 'users');
    expect(FirestoreService.opportunitiesCollection, 'opportunities');
    expect(
      FirestoreService.participantRequestsCollection,
      'participant_requests',
    );

    final firestore = FirestoreService();
    expect(await firestore.getUser('citizen@civispeak.org'), isNull);
    expect(await firestore.getOpportunities(), isEmpty);
    expect(await firestore.getParticipantRequests(), isEmpty);
  });

  testWidgets('Admin dashboard restricts non-admin users', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      AuthScope(
        authService: _signedInAuth(),
        child: ConnectionScope(
          connectionService: ConnectionService(),
          child: NotificationScope(
            notificationService: NotificationService(),
            child: MaterialApp(
              home: AdminDashboardScreen(
                opportunities: const [],
                issues: const [],
                onRemoveOpportunity: (_) {},
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Access Restricted'), findsOneWidget);
    expect(find.text('Activity Statistics'), findsNothing);
  });

  testWidgets('Admin user can open dashboard and view users and moderation', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final adminAuth = AuthService(
      initialUser: const AuthUser(
        name: 'System Admin',
        email: 'admin@civispeak.org',
        district: 'City Hall',
        isAdmin: true,
      ),
    );

    await tester.pumpWidget(
      CiviSpeakApp(showSplash: false, authService: adminAuth),
    );

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    expect(find.text('Admin Dashboard'), findsOneWidget);
    await tester.tap(find.text('Admin Dashboard'));
    await tester.pumpAndSettle();

    expect(find.text('Activity Statistics'), findsOneWidget);
    expect(find.textContaining('Opportunities Moderation'), findsOneWidget);
    expect(find.text('Civic Member'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Approve').first,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Approve').first);
    await tester.pumpAndSettle();
    expect(find.text('Approved'), findsOneWidget);
  });

  test('AppErrorHandler maps network, auth, and database failures', () {
    expect(
      AppErrorHandler.friendlyMessage(Exception('SocketException: failed host lookup')),
      AppErrorHandler.networkMessage,
    );
    expect(
      AppErrorHandler.friendlyMessage(
        fb_auth.FirebaseAuthException(code: 'network-request-failed'),
      ),
      AppErrorHandler.networkMessage,
    );
    expect(
      AppErrorHandler.friendlyMessage(
        fb_auth.FirebaseException(
          plugin: 'cloud_firestore',
          code: 'permission-denied',
        ),
      ),
      AppErrorHandler.permissionDeniedMessage,
    );
    expect(
      AppErrorHandler.friendlyMessage(
        fb_auth.FirebaseException(
          plugin: 'cloud_firestore',
          code: 'unavailable',
        ),
      ),
      AppErrorHandler.databaseUnavailableMessage,
    );
  });

  testWidgets('ErrorStateView displays friendly message and triggers retry', (
    WidgetTester tester,
  ) async {
    var retried = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ErrorStateView(
            title: 'Connection Issue',
            message: AppErrorHandler.networkMessage,
            onRetry: () => retried = true,
          ),
        ),
      ),
    );

    expect(find.text('Connection Issue'), findsOneWidget);
    expect(find.text(AppErrorHandler.networkMessage), findsOneWidget);

    await tester.tap(find.text('Try Again'));
    await tester.pump();
    expect(retried, isTrue);
  });
}
