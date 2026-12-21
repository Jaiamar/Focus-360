import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:focus30/app/controller.dart';
import 'package:focus30/data/database.dart';
import 'package:focus30/domain/models.dart';
import 'package:focus30/ui/more.dart';
import 'controller_test.dart' show configureSqlite;

void main() {
  testWidgets('More remains usable after saving and reopening a reflection', (
    tester,
  ) async {
    tz.initializeTimeZones();
    configureSqlite();
    final db = AppDatabase(NativeDatabase.memory());
    final c = AppController(db, clock: () => DateTime.utc(2026, 12, 21, 8));
    await tester.runAsync(() async {
      await c.load();
      await c.saveReflection(
        Reflection(day: c.today)
          ..text = 'A good day'
          ..saved = true,
      );
    });
    final bucket = PageStorageBucket();
    Widget page(bool showMore) => MaterialApp(
      home: Scaffold(
        body: PageStorage(
          bucket: bucket,
          child: showMore
              ? SingleChildScrollView(
                  key: const PageStorageKey('more'),
                  child: MorePage(c: c),
                )
              : const Text('Today'),
        ),
      ),
    );
    await tester.pumpWidget(page(true));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();
    await tester.pumpWidget(page(false));
    await tester.pumpAndSettle();
    await tester.pumpWidget(page(true));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Reflection history'));
    await tester.pumpAndSettle();
    expect(find.text('Saved reflection'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(db.close);
  });
}
