import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hobiverse/core/constants/enums.dart';
import 'package:hobiverse/core/theme/app_theme.dart';
import 'package:hobiverse/features/community/data/models/community_exception.dart';
import 'package:hobiverse/features/community/data/models/report.dart';
import 'package:hobiverse/features/community/data/repositories/mock_reports_repository.dart';
import 'package:hobiverse/features/community/presentation/providers/community_repository_providers.dart';
import 'package:hobiverse/features/community/presentation/providers/community_session_provider.dart';
import 'package:hobiverse/features/community/presentation/screens/community_member_screen.dart';
import 'package:hobiverse/features/community/presentation/screens/post_details_screen.dart';
import 'package:hobiverse/features/community/presentation/widgets/comment_tile.dart';
import 'package:hobiverse/features/community/presentation/widgets/report_dialog.dart';
import 'package:hobiverse/features/events/presentation/screens/event_details_screen.dart';
import 'package:hobiverse/features/marketplace/data/repositories/mock_marketplace_data.dart';
import 'package:hobiverse/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hobiverse/core/config/app_delegates.dart';

/// The app showing [home] as Farida. [reports] lets a test look at what
/// was filed.
Widget app(
  Widget home,
  MockReportsRepository reports, {
  Locale? locale,
  ThemeMode themeMode = ThemeMode.light,
}) {
  return ProviderScope(
    overrides: [
      communityCurrentUserProvider.overrideWithValue(mockFarida),
      reportsRepositoryProvider.overrideWithValue(reports),
    ],
    child: MaterialApp(
      locale: locale,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      localizationsDelegates: appDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    ),
  );
}

/// The actions menu in the app bar.
Finder get appBarMenu => find.descendant(
      of: find.byType(AppBar),
      matching: find.byTooltip('More actions'),
    );

/// Opens the menu, taps Report, picks [reason] and sends.
Future<void> report(WidgetTester tester, Finder menu, String reason) async {
  await tester.tap(menu);
  await tester.pumpAndSettle();
  await tester.tap(find.text('Report'));
  await tester.pumpAndSettle();
  await tester.tap(find.byType(DropdownButtonFormField<ReportReason>));
  await tester.pumpAndSettle();
  await tester.tap(find.text(reason).last);
  await tester.pumpAndSettle();
  await tester.tap(find.text('Send report'));
  await tester.pumpAndSettle();
}

void main() {
  late String me;
  late MockReportsRepository reports;

  setUp(() {
    me = mockFarida;
    reports = MockReportsRepository(() => me);
  });

  test('report survives toMap and fromMap', () {
    final report = Report(
      id: 'r1',
      reporterId: mockFarida,
      targetType: ReportTarget.comment,
      targetId: 'comment-1',
      reason: ReportReason.harassment,
      details: 'Rude',
      status: ReportStatus.open,
      createdAt: DateTime(2026, 12, 17),
    );
    expect(Report.fromMap(report.toMap()).toMap(), report.toMap());
  });

  test('one report per person per target', () async {
    await reports.report(
      targetType: ReportTarget.post,
      targetId: 'post-4',
      reason: ReportReason.spam,
      details: '  ',
    );
    expect(reports.reports.single.status, ReportStatus.open);
    expect(reports.reports.single.details, isNull); // blank is saved as null
    await expectLater(
      reports.report(
        targetType: ReportTarget.post,
        targetId: 'post-4',
        reason: ReportReason.other,
      ),
      throwsA(isA<CommunityException>()
          .having((e) => e.error, 'error', CommunityError.alreadyReported)),
    );
    // Another target, or another person, is fine.
    await reports.report(
      targetType: ReportTarget.comment,
      targetId: 'post-4',
      reason: ReportReason.spam,
    );
    me = mockOmar;
    await reports.report(
      targetType: ReportTarget.post,
      targetId: 'post-4',
      reason: ReportReason.spam,
    );
    expect(reports.reports, hasLength(3));
  });

  test('details over 1000 characters and signed-out users fail', () async {
    await expectLater(
      reports.report(
        targetType: ReportTarget.event,
        targetId: 'event-1',
        reason: ReportReason.other,
        details: 'x' * (Report.maxDetails + 1),
      ),
      throwsA(isA<CommunityException>()),
    );
    me = '';
    await expectLater(
      reports.report(
        targetType: ReportTarget.event,
        targetId: 'event-1',
        reason: ReportReason.scam,
      ),
      throwsA(isA<CommunityException>()
          .having((e) => e.error, 'error', CommunityError.notSignedIn)),
    );
  });

  testWidgets('report a post, then a second time', (tester) async {
    await tester.pumpWidget(
      app(const PostDetailsScreen(postId: 'post-4'), reports),
    );
    await tester.pumpAndSettle();

    // Sending without a reason shows the validator.
    await tester.tap(appBarMenu);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Report'));
    await tester.pumpAndSettle();
    expect(find.text('Report this post'), findsOneWidget);
    await tester.tap(find.text('Send report'));
    await tester.pumpAndSettle();
    expect(find.text('Choose one'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(reports.reports, isEmpty);

    await report(tester, appBarMenu, 'Spam');
    expect(
      find.text('Thanks. Your report was sent to the moderators.'),
      findsOneWidget,
    );
    expect(reports.reports.single.targetType, ReportTarget.post);
    expect(reports.reports.single.targetId, 'post-4');

    await report(tester, appBarMenu, 'Scam or fraud');
    expect(find.text('You already reported this.'), findsOneWidget);
    expect(reports.reports, hasLength(1));
  });

  testWidgets('report someone else\'s comment', (tester) async {
    await tester.pumpWidget(
      app(const PostDetailsScreen(postId: 'post-4'), reports),
    );
    await tester.pumpAndSettle();
    final menu = find.descendant(
      of: find.byType(CommentTile),
      matching: find.byTooltip('More actions'),
    );
    await report(tester, menu, 'Harassment or bullying');
    expect(reports.reports.single.targetType, ReportTarget.comment);
    expect(reports.reports.single.reason, ReportReason.harassment);
  });

  testWidgets('report a member, but not yourself', (tester) async {
    await tester.pumpWidget(
      app(const CommunityMemberScreen(userId: mockOmar), reports),
    );
    await tester.pumpAndSettle();
    await report(tester, appBarMenu, 'Something else');
    expect(reports.reports.single.targetType, ReportTarget.profile);
    expect(reports.reports.single.targetId, mockOmar);

    await tester.pumpWidget(
      app(const CommunityMemberScreen(userId: mockFarida), reports),
    );
    await tester.pumpAndSettle();
    expect(appBarMenu, findsNothing);
  });

  testWidgets('report an event', (tester) async {
    await tester.pumpWidget(
      app(const EventDetailsScreen(eventId: 'event-1'), reports),
    );
    await tester.pumpAndSettle();
    await report(tester, appBarMenu, 'Inappropriate content');
    expect(reports.reports.single.targetType, ReportTarget.event);
    expect(reports.reports.single.targetId, 'event-1');
  });

  for (final locale in ['en', 'ar']) {
    testWidgets('the report dialog fits a small dark phone in $locale',
        (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(app(
        const Scaffold(
          body: ReportDialog(
            targetType: ReportTarget.post,
            targetId: 'post-4',
            title: 'Report',
          ),
        ),
        reports,
        locale: Locale(locale),
        themeMode: ThemeMode.dark,
      ));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
