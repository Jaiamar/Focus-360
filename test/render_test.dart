import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/native.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:focus30/main.dart';
import 'package:focus30/app/controller.dart';
import 'package:focus30/data/database.dart';
import 'package:focus30/domain/models.dart';
import 'controller_test.dart' show configureSqlite;

void main() {
  setUpAll(() {
    tz.initializeTimeZones();
    configureSqlite();
  });
  for (final device in [
    ('desktop', const Size(1440, 1080), 1.0),
    ('phone', const Size(390, 844), 1.0),
    ('large_text', const Size(390, 844), 2.0),
  ]) {
    testWidgets('renders ${device.$1} tracker and progress without overflow', (
      tester,
    ) async {
      tester.view.physicalSize = device.$2;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final c = AppController(
        AppDatabase(NativeDatabase.memory()),
        clock: () => DateTime.utc(2026, 12, 11, 8),
      );
      c.data = AppData()
        ..onboarded = true
        ..tourSeen = true
        ..notificationPrompted = true
        ..usagePrompted = true
        ..userName = 'Asha'
        ..theme = 'light'
        ..habits = defaultHabits('2026-12-11')
        ..challenges = [
          Challenge(
            id: 'fixture',
            name: 'My focus challenge',
            start: '2026-12-11',
          ),
        ]
        ..generate('2026-12-11', '2027-01-10');
      final fonts = FontLoader('Roboto')
        ..addFont(rootBundle.load('assets/fonts/Roboto-Regular.ttf'))
        ..addFont(rootBundle.load('assets/fonts/Roboto-Bold.ttf'));
      await fonts.load();
      final boundary = GlobalKey();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [controllerProvider.overrideWithValue(c)],
          child: MediaQuery(
            data: MediaQueryData(
              size: device.$2,
              textScaler: TextScaler.linear(device.$3),
            ),
            child: RepaintBoundary(key: boundary, child: const Focus30App()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      Future<void> capture(String screen) async {
        await tester.runAsync(() async {
          final image =
              await (boundary.currentContext!.findRenderObject()
                      as RenderRepaintBoundary)
                  .toImage();
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          final file = File('build/screenshots/${device.$1}_$screen.png');
          await file.parent.create(recursive: true);
          await file.writeAsBytes(bytes!.buffer.asUint8List());
          image.dispose();
        });
      }

      await capture('today');
      for (final label in ['Habits', 'Focus', 'Progress', 'More']) {
        await tester.tap(find.text(label).last);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: label);
        if (label == 'Progress') await capture('progress');
      }
      await tester.pumpWidget(const SizedBox());
      await c.db.close();
      c.dispose();
    });
  }
}
