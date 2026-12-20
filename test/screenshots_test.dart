// Renders the real screens to PNG so they can be looked at without a phone.
// Run: flutter test --update-goldens --dart-define=SCREENSHOTS=true test/screenshots_test.dart
// The notes below are SAMPLE text, only to fill the list. Skipped unless SCREENSHOTS is set.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:note_app_project/Note_class.dart';
import 'package:note_app_project/create_edit_note.dart';
import 'package:note_app_project/homepage.dart';
import 'package:note_app_project/main.dart';

const _enabled = bool.fromEnvironment('SCREENSHOTS');

Future<void> _loadFonts() async {
  final loader = FontLoader('Roboto');
  for (final p in [
    '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',
    '/usr/share/fonts/truetype/liberation/LiberationSans-Regular.ttf',
  ]) {
    if (File(p).existsSync()) {
      loader.addFont(Future.value(ByteData.sublistView(File(p).readAsBytesSync())));
      break;
    }
  }
  await loader.load();
  final icons = FontLoader('MaterialIcons')..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
  await icons.load();
}

Future<void> _shot(WidgetTester tester, Widget home, String name) async {
  tester.view
    ..physicalSize = const Size(1080, 2160)
    ..devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(debugShowCheckedModeBanner: false, home: home));
  await tester.pumpAndSettle();
  await expectLater(find.byType(MaterialApp), matchesGoldenFile('screenshots/$name.png'));
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('welcome', skip: !_enabled, (tester) async {
    await _shot(tester, const GetStartedPage(), '1-welcome');
  });

  testWidgets('empty list', skip: !_enabled, (tester) async {
    NoteClass.notes.clear();
    await _shot(tester, const HomePage(), '2-empty');
  });

  testWidgets('list and edit', skip: !_enabled, (tester) async {
    NoteClass.notes.clear();
    NoteClass.fill(1, 'Sample: shopping', 'Milk, bread, eggs', 0xfff7bd02, 'Mon Jun 06 10:15:00');
    NoteClass.fill(2, 'Sample: lecture', 'Widgets and state', 0xffcdff90, 'Tue Jun 07 09:00:00');
    NoteClass.fill(3, 'Sample: ideas', 'Dark mode, search', 0xffafcbfa, 'Wed Jun 08 18:30:00');
    await _shot(tester, const HomePage(), '3-list');
    await _shot(tester, CreateEditNote(2), '4-edit');
  });
}
