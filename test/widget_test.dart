import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/native.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:focus30/main.dart';
import 'package:focus30/app/controller.dart';
import 'package:focus30/data/database.dart';
import 'package:focus30/domain/models.dart';
import 'package:focus30/ui/theme.dart';
import 'package:focus30/ui/habit_editor.dart';
import 'package:focus30/services/exports.dart';
import 'package:focus30/ui/common.dart';
import 'package:focus30/ui/contribution_calendar.dart';
import 'controller_test.dart' show configureSqlite;

void main() {
  setUpAll(() {
    tz.initializeTimeZones();
    configureSqlite();
  });
  testWidgets(
    'onboarding, navigation and custom report controls work on a phone',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final db = AppDatabase(NativeDatabase.memory());
      final c = AppController(db, clock: () => DateTime.utc(2026, 12, 11, 8));
      await c.load();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [controllerProvider.overrideWithValue(c)],
          child: const Focus30App(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Welcome to FOCUS 360'), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, 'Asha');
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Hai Asha,\nlet’s grow together.'), findsOneWidget);
      expect(find.text('— Amar'), findsOneWidget);
      await tester.runAsync(() => c.saveUserName('Asha'));
      await tester.runAsync(
        () => c.startChallenge(
          'My challenge',
          '2026-12-11',
          'Asia/Kolkata',
          defaultHabits('2026-12-11'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('APP TOUR  1 / 6'), findsOneWidget);
      await tester.tap(find.text('Skip tour'));
      await tester.pumpAndSettle();
      expect(find.text('Stay on time with your habits?'), findsOneWidget);
      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();
      expect(find.text('Track a distraction app?'), findsOneWidget);
      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();
      expect(find.text('Today’s routine'), findsOneWidget);
      expect(tester.takeException(), isNull);
      for (final name in ['Wake up early', 'Book reading', 'No added sugar']) {
        final tick = find.byTooltip('Complete $name');
        await tester.ensureVisible(tick);
        await tester.tap(tick);
        await tester.pumpAndSettle();
        final row = c.data
            .onDay(c.today)
            .firstWhere((o) => o.habit.name == name);
        expect(c.data.complete(row), isTrue);
      }
      final tileNames = tester
          .widgetList<ListTile>(find.byType(ListTile))
          .map((tile) => (tile.title as Text).data)
          .toList();
      expect(
        tileNames.indexOf('Cold or cool shower'),
        lessThan(tileNames.indexOf('Wake up early')),
      );
      expect(
        tileNames.indexOf('Cold or cool shower'),
        lessThan(tileNames.indexOf('Book reading')),
      );
      expect(
        tileNames.indexOf('Cold or cool shower'),
        lessThan(tileNames.indexOf('No added sugar')),
      );
      final uncheck = find.byTooltip('Uncheck Book reading');
      await tester.ensureVisible(uncheck);
      await tester.tap(uncheck);
      await tester.pumpAndSettle();
      expect(
        c.data.complete(
          c.data.onDay(c.today).firstWhere((o) => o.habit.id == 'read'),
        ),
        isFalse,
      );
      await tester.tap(find.text('Progress').last);
      await tester.pumpAndSettle();
      expect(find.text('Share progress'), findsOneWidget);
      expect(find.text('Habits at a glance'), findsOneWidget);
      expect(find.text('Daily momentum'), findsOneWidget);
      expect(find.text('Day by day'), findsOneWidget);
      expect(find.text('Missed'), findsWidgets);
      final habit = find.text('Wake up early').first;
      await tester.ensureVisible(habit);
      await tester.tap(habit);
      await tester.pumpAndSettle();
      expect(find.text('December 2026'), findsWidgets);
      expect(
        find.byKey(const ValueKey('wake-2026-12-11-Completed')),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Custom'));
      await tester.tap(find.text('Custom'));
      await tester.pumpAndSettle();
      expect(find.text('Duration from start (days)'), findsOneWidget);
      final endDate = find.text('To 11 Dec 2026');
      await tester.ensureVisible(endDate);
      await tester.tap(endDate);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Next month'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('28').last);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.text('To 28 Jan 2027'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.text('Share progress'));
      await tester.tap(find.text('Share progress'));
      await tester.pumpAndSettle();
      expect(find.text('PRIVATE NOTES EXCLUDED'), findsOneWidget);
      expect(find.text('Choose where to share'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await db.close();
      c.dispose();
    },
  );
  testWidgets('habit editor remains operable at 200 percent text scale', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: appTheme(Brightness.light),
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(390, 844),
            textScaler: TextScaler.linear(2),
          ),
          child: Scaffold(
            body: HabitEditor(
              habit: defaultHabits('2026-12-11')[0],
              onSave: (_, _) async {},
              today: '2026-12-11',
              existing: true,
              setup: false,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Make it your own'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('calendar dates remain readable on pale tiles in dark mode', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    final c = AppController(db, clock: () => DateTime.utc(2026, 12, 16, 8));
    c.data = AppData()
      ..habits = defaultHabits('2026-12-15')
      ..generate('2026-12-15', '2026-12-17');
    await tester.pumpWidget(
      MaterialApp(
        theme: appTheme(Brightness.dark),
        home: Scaffold(
          body: ContributionCalendar(
            c: c,
            initialDay: '2026-12-16',
            habitId: 'read',
          ),
        ),
      ),
    );
    Color dateColor(String day, String status) => tester
        .widget<Text>(
          find.descendant(
            of: find.byKey(ValueKey('read-$day-$status')),
            matching: find.byType(Text),
          ),
        )
        .style!
        .color!;
    for (final (day, status) in [
      ('2026-12-01', 'No task scheduled'),
      ('2026-12-15', 'Missed'),
      ('2026-12-16', 'Pending'),
      ('2026-12-17', 'Upcoming'),
    ]) {
      expect(dateColor(day, status), const Color(0xFF172B22));
    }
    await tester.pumpWidget(const SizedBox());
    await db.close();
    c.dispose();
  });
  testWidgets('PDF export creates a real document with selected range', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    final c = AppController(db, clock: () => DateTime.utc(2026, 12, 11, 8));
    c.data = AppData()
      ..habits = defaultHabits('2026-11-12')
      ..generate('2026-11-12', '2026-12-11');
    final bytes = await Exports.pdf(c.report('2026-12-11', '2027-01-28'));
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    expect(bytes.length, greaterThan(3000));
    await db.close();
    c.dispose();
  });
  testWidgets('check-in confirmation disappears after two seconds', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => FilledButton(
              onPressed: () => showBriefFeedback(context, 'Check-in saved'),
              child: const Text('Save'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(find.text('Check-in saved'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Check-in saved'), findsNothing);
  });
}
