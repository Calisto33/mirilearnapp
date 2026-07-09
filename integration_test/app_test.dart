// Drives the real app on a real device/emulator against the real Phase 1
// Laravel API (a `php artisan serve` dev instance on the host machine,
// reached via the Android emulator's 10.0.2.2 host-loopback alias).
//
// The school-lookup step (MCP) is bypassed here by seeding SchoolStorage
// directly rather than typing a code into SchoolCodeScreen — that endpoint
// was already proven live via curl in Phase 1, and the MCP doesn't have a
// real public domain yet (see the plan's Open Item #1), so there's nothing
// meaningful for this device test to add there. Everything downstream
// (login, token handling, all four data screens, logout) runs for real.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mirilearn_parent/app.dart';
import 'package:mirilearn_parent/models/school.dart';
import 'package:mirilearn_parent/storage/school_storage.dart';

const testSchool = School(
  slug: 'devtest',
  name: 'Dev Test School',
  domain: '10.0.2.2:8899',
  apiBase: 'http://10.0.2.2:8899',
);

const testEmail = 'flutter-e2e-test@example.test';
const testPassword = 'FlutterTest123!';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('login, browse a child\'s fees/attendance/notices, and log out',
      (tester) async {
    await SchoolStorage().write(testSchool);

    await tester.pumpWidget(const ProviderScope(child: MirilearnParentApp()));
    await tester.pumpAndSettle(const Duration(seconds: 5));

    // Boots straight to LoginScreen since a school is already known but no
    // token is stored yet.
    expect(find.text('Log in'), findsWidgets);

    final textFields = find.byType(TextField);
    expect(textFields, findsNWidgets(2));
    await tester.enterText(textFields.at(0), testEmail);
    await tester.enterText(textFields.at(1), testPassword);
    await tester.tap(find.widgetWithText(FilledButton, 'Log in'));
    await tester.pumpAndSettle(const Duration(seconds: 5));

    // Real login succeeded -> Home tab, real child from the live API.
    expect(find.text('julaji mugoti'), findsOneWidget);

    // Fees screen for that child.
    await tester.tap(find.widgetWithText(OutlinedButton, 'Fees').first);
    await tester.pumpAndSettle(const Duration(seconds: 5));
    expect(find.text('Outstanding balance'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Attendance screen for that child — either real records loaded (shows
    // the "This term" summary card) or the empty state (this test student
    // has no attendance rows yet), both prove the endpoint round-tripped.
    await tester.tap(find.widgetWithText(OutlinedButton, 'Attendance').first);
    await tester.pumpAndSettle(const Duration(seconds: 5));
    final sawSummary = find.text('This term').evaluate().isNotEmpty;
    final sawEmptyAttendance = find.text('No attendance records yet.').evaluate().isNotEmpty;
    expect(sawSummary || sawEmptyAttendance, isTrue);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Notices tab.
    await tester.tap(find.text('Notices'));
    await tester.pumpAndSettle(const Duration(seconds: 5));
    // Either real notices loaded, or the empty state — both prove the
    // paginated notices endpoint round-tripped successfully.
    final sawNotices = find.byType(Card).evaluate().isNotEmpty;
    final sawEmpty = find.text('No notices yet.').evaluate().isNotEmpty;
    expect(sawNotices || sawEmpty, isTrue);

    // Logout -> back to LoginScreen (school stays remembered).
    await tester.tap(find.byIcon(Icons.logout));
    await tester.pumpAndSettle(const Duration(seconds: 5));
    expect(find.text('Log in'), findsWidgets);
  });
}
