// Renders the real screens with sample data at store sizes.
// Run: flutter test tool/store_screenshots.dart
// Output: build/store-screenshots/<ios-6.9|play-phone>/<name>.png
// This tool runs under flutter test, so the test-only API is safe here.
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:goal_tracker/main.dart';
import 'package:goal_tracker/models/goal.dart';
import 'package:goal_tracker/services/goal_store.dart';

const sizes = {
  'ios-6.9': (Size(1320, 2868), 3.0),
  'play-phone': (Size(1080, 1920), 2.625),
};

Future<void> loadFonts() async {
  final dir =
      '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
  Future<ByteData> read(String name) async =>
      ByteData.sublistView(File('$dir/$name').readAsBytesSync());
  final roboto = FontLoader('Roboto')
    ..addFont(read('Roboto-Regular.ttf'))
    ..addFont(read('Roboto-Medium.ttf'))
    ..addFont(read('Roboto-Bold.ttf'));
  final icons = FontLoader('MaterialIcons')
    ..addFont(read('MaterialIcons-Regular.otf'));
  await roboto.load();
  await icons.load();
}

final _shot = GlobalKey();

Future<void> save(WidgetTester tester, String folder, String name) async {
  await tester.pumpAndSettle();
  final boundary =
      _shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final image =
        await boundary.toImage(pixelRatio: tester.view.devicePixelRatio);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('build/store-screenshots/$folder/$name.png');
    file.parent.createSync(recursive: true);
    file.writeAsBytesSync(png!.buffer.asUint8List());
    image.dispose();
  });
}

void main() {
  setUpAll(loadFonts);

  for (final MapEntry(key: folder, value: (size, ratio)) in sizes.entries) {
    testWidgets('store screenshots $folder', (tester) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = ratio;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      final now = DateTime.now();
      Goal goal(String id, String title, GoalCategory category, int progress, String note, int due) => Goal(
            id: id,
            title: title,
            category: category,
            progress: progress,
            note: note,
            createdAt: now,
            dueDate: DateTime(now.year, now.month, now.day + due),
          );
      final store = MemoryGoalStore();
      await store.save([
        goal('1', 'Run a 10 km race', GoalCategory.health, 65, 'Long run on Sunday', 40),
        goal('2', 'Finish the data course', GoalCategory.learning, 40, 'Module 5 next', 21),
        goal('3', 'Launch the new website', GoalCategory.work, 80, 'Review the copy', 9),
        goal('4', 'Read 12 books', GoalCategory.personal, 100, '', 60),
      ]);
      await tester.pumpWidget(
          RepaintBoundary(key: _shot, child: GoalTrackerApp(store: store)));
      await save(tester, folder, '1-goals');
      for (final (i, name) in [(1, '2-review'), (2, '3-settings')]) {
        await tester.tap(find.byType(NavigationDestination).at(i));
        await save(tester, folder, name);
      }
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
