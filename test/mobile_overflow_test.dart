import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liah_app/assessment_setup_page.dart';
import 'package:liah_app/attendance_register_page.dart';
import 'package:liah_app/course_registration_page.dart';
import 'package:liah_app/dashboard_data.dart';
import 'package:liah_app/data/timetable_data.dart';
import 'package:liah_app/features/finance/presentation/screens/finance_screen.dart';
import 'package:liah_app/forgot_password_page.dart';
import 'package:liah_app/grade_entry_page.dart';
import 'package:liah_app/grade_submission_detail_page.dart';
import 'package:liah_app/home_page.dart';
import 'package:liah_app/register_page.dart';
import 'package:liah_app/reset_password_page.dart';
import 'package:liah_app/resit_management_page.dart';
import 'package:liah_app/role_permission_matrix.dart';
import 'package:liah_app/session_store.dart';
import 'package:liah_app/sign_in_page.dart';
import 'package:liah_app/staff_announcements_page.dart';
import 'package:liah_app/staff_class_list_page.dart';
import 'package:liah_app/staff_course_detail_page.dart';
import 'package:liah_app/staff_courses_page.dart';
import 'package:liah_app/staff_dashboard_page.dart';
import 'package:liah_app/staff_profile_page.dart';
import 'package:liah_app/staff_timetable_page.dart';
import 'package:liah_app/student_academics_page.dart';
import 'package:liah_app/student_announcements_page.dart';
import 'package:liah_app/student_attendance_page.dart';
import 'package:liah_app/student_dashboard_page.dart';
import 'package:liah_app/student_documents_page.dart';
import 'package:liah_app/student_fees_page.dart';
import 'package:liah_app/student_notifications_page.dart';
import 'package:liah_app/student_profile_page.dart';
import 'package:liah_app/student_results_page.dart';
import 'package:liah_app/student_settings_page.dart';
import 'package:liah_app/student_timetable_page.dart';
import 'package:liah_app/splash_page.dart';

void main() {
  test('timetable catalog covers every registration program', () {
    const expectedTrackIds = {
      '1.1',
      '1.2',
      '1.3',
      '1.4',
      '2.1',
      '2.2',
      '2.3',
      '2.4',
      '2.5',
      '2.6',
      '2.7',
      '2.8',
      '3.1',
      '3.2',
      '3.3',
      '3.4',
    };

    expect(
      kTimetableTracks.map((track) => track.id),
      unorderedEquals(expectedTrackIds),
    );
    for (final track in kTimetableTracks) {
      expect(
        track.days,
        hasLength(5),
        reason: 'Track ${track.id} must have five weekdays',
      );
      if (track.level == 'HND') {
        expect(track.days.map((day) => day.length), [
          2,
          2,
          1,
          1,
          1,
        ], reason: 'Track ${track.id} must list each syllabus module once');
        expect(
          track.days.expand((day) => day).toSet(),
          hasLength(7),
          reason: 'Track ${track.id} must contain seven curriculum modules',
        );
      } else {
        expect(
          track.days.expand((day) => day),
          hasLength(15),
          reason:
              'Track ${track.id} must have two courses and one practical per day',
        );
      }
    }
  });

  test('HND credit catalog covers every curriculum course', () {
    final hndTracks = kTimetableTracks.where((track) => track.level == 'HND');
    for (final track in hndTracks) {
      for (final title in timetableCourseTitles(track)) {
        expect(
          kTimetableCreditsByTitle.containsKey(title),
          isTrue,
          reason: '${track.name} course "$title" needs a syllabus credit value',
        );
      }
    }
  });

  testWidgets('HND course registration displays syllabus credit values', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final softwareEngineering = kTimetableTracks.firstWhere(
      (track) => track.id == '2.1',
    );
    await tester.pumpWidget(
      MaterialApp(home: CourseRegistrationPage(track: softwareEngineering)),
    );

    expect(find.text('To be assigned • 6 Credits'), findsNWidgets(2));
    expect(find.text('To be assigned • 5 Credits'), findsOneWidget);
    expect(find.text('To be assigned • 4 Credits'), findsNWidgets(2));
    expect(find.text('To be assigned • 3 Credits'), findsOneWidget);
    expect(find.text('To be assigned • 2 Credits'), findsOneWidget);
  });

  testWidgets('ND course registration retains original timetable courses', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final computerEngineering = kTimetableTracks.firstWhere(
      (track) => track.id == '1.1',
    );
    await tester.pumpWidget(
      MaterialApp(home: CourseRegistrationPage(track: computerEngineering)),
    );

    for (final title in timetableCourseTitles(
      computerEngineering,
      includePracticals: false,
    )) {
      expect(find.text(title), findsOneWidget);
    }
  });

  for (final role in [
    DashboardRole.student,
    DashboardRole.teacher,
    DashboardRole.admin,
  ]) {
    testWidgets('HomePage has no overflow on narrow mobile screens for $role', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      for (final size in [
        const Size(280, 640),
        const Size(320, 640),
        const Size(360, 726),
      ]) {
        tester.view.physicalSize = size;
        final width = size.width;
        await tester.pumpWidget(
          MaterialApp(
            home: HomePage(repository: _FixtureDashboardRepository(role)),
          ),
        );
        await tester.pumpAndSettle();

        for (var tabIndex = 0; tabIndex < 4; tabIndex++) {
          final navigation = tester.widget<BottomNavigationBar>(
            find.byType(BottomNavigationBar),
          );
          navigation.onTap!(tabIndex);
          await tester.pumpAndSettle();

          final exceptions = <String>[];
          Object? exception;
          while ((exception = tester.takeException()) != null) {
            exceptions.add(exception.toString());
          }
          final overflows = exceptions
              .where(
                (message) =>
                    message.contains('overflowed by') ||
                    message.contains('RenderFlex overflowed'),
              )
              .toList();
          expect(
            overflows,
            isEmpty,
            reason:
                '$role portal tab $tabIndex overflowed at $width logical pixels wide:\n${overflows.join('\n')}',
          );
        }
      }
    });
  }

  final demoData = DashboardData(
    role: DashboardRole.teacher,
    displayName: 'Mobile Test User',
    userId: 'LIAH-MOBILE-001',
    metrics: const [],
    notifications: const [],
  );
  final screens = <String, Widget Function()>{
    'student dashboard': () => StudentDashboardPage(data: demoData),
    'student academics': () => const StudentAcademicsPage(),
    'student registration': () => const CourseRegistrationPage(),
    'student timetable': () => const StudentTimetablePage(),
    'student attendance': () => const StudentAttendancePage(),
    'student fees': () => const StudentFeesPage(),
    'student results': () => const StudentResultsPage(),
    'student documents': () => const StudentDocumentsPage(),
    'student announcements': () => const StudentAnnouncementsPage(),
    'student notifications': () => const StudentNotificationsPage(),
    'student profile': () => const StudentProfilePage(),
    'student settings': () => const StudentSettingsPage(),
    'staff dashboard': () => StaffDashboardPage(data: demoData),
    'staff courses': () => const StaffCoursesPage(),
    'staff course detail': () => const StaffCourseDetailPage(),
    'staff class list': () => const StaffClassListPage(),
    'staff attendance': () =>
        const AttendanceRegisterPage(initialCourseCode: 'SWE201'),
    'staff assessment setup': () =>
        const AssessmentSetupPage(courseCode: 'SWE201'),
    'staff grade entry': () =>
        const GradeEntryPage(initialCourseCode: 'SWE201'),
    'staff grade submission': () => const GradeSubmissionDetailPage(),
    'staff resit management': () =>
        const ResitManagementPage(initialCourseCode: 'SWE201'),
    'staff timetable': () => const StaffTimetablePage(),
    'staff announcements': () => const StaffAnnouncementsPage(),
    'staff profile': () => const StaffProfilePage(),
    'permission matrix': () => const RolePermissionMatrixPage(),
    'finance': () => const FinanceScreen(),
    'registration': () => const RegisterPage(),
    'sign in': () => SignInPage(sessionStore: _FixtureSessionStore()),
    'splash': () => SplashPage(sessionStore: _FixtureSessionStore()),
    'forgot password': () => const ForgotPasswordPage(),
    'reset password': () => const ResetPasswordPage(initialSessionValid: true),
  };

  for (final screen in screens.entries) {
    testWidgets('${screen.key} has no overflow at mobile widths', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      for (final size in [
        const Size(280, 640),
        const Size(320, 640),
        const Size(360, 726),
      ]) {
        tester.view.physicalSize = size;
        final width = size.width;
        await tester.pumpWidget(MaterialApp(home: screen.value()));
        await tester.pumpAndSettle();

        final exceptions = <String>[];
        Object? exception;
        while ((exception = tester.takeException()) != null) {
          exceptions.add(exception.toString());
        }
        final overflows = exceptions
            .where(
              (message) =>
                  message.contains('overflowed by') ||
                  message.contains('RenderFlex overflowed'),
            )
            .toList();
        expect(
          overflows,
          isEmpty,
          reason:
              '${screen.key} overflowed at $width logical pixels wide:\n${overflows.join('\n')}',
        );
      }
    });
  }
}

class _FixtureDashboardRepository implements DashboardRepository {
  _FixtureDashboardRepository(this.role);

  final DashboardRole role;

  @override
  Future<DashboardData> fetchDashboard({required String authToken}) async {
    return DashboardData(
      role: role,
      displayName: 'Mobile Test User',
      userId: 'LIAH-MOBILE-001',
      metrics: const [],
      notifications: const [],
    );
  }
}

class _FixtureSessionStore extends SessionStore {
  @override
  Future<String?> readToken() async => null;

  @override
  Future<bool> readRememberMe() async => true;
}
