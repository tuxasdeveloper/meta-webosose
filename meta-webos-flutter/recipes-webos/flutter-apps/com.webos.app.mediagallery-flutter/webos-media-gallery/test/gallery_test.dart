import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:webos_media_gallery/gallery.dart';
import 'package:webos_media_gallery/media.dart';

import 'fake_luna.dart';

void main() {
  late FakeLuna luna;

  /// Also waits for files to be read, which the test clock does not.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> show(
    WidgetTester tester,
    String kind,
    List<Map<String, dynamic>> files,
  ) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    luna = FakeLuna();
    final library = MediaLibrary(luna, kind: MediaKind.byId(kind)!);
    addTearDown(library.dispose);
    await tester.pumpWidget(GalleryApp(library: library));
    luna.devices([device('storage:///')]);
    await tester.pump();
    await tester.pump();
    if (files.isNotEmpty) luna.list(kind, files);
    await tester.pump();
    await tester.pump();
  }

  Future<void> key(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await settle(tester);
  }

  testWidgets('arrow keys reach a file, OK previews and opens, Back closes', (
    tester,
  ) async {
    await show(tester, 'Image', [
      for (var i = 0; i < 12; i++) file('/m/${i.isEven ? 'a' : 'b'}/$i.jpg'),
    ]);
    await tester.pumpAndSettle();
    await key(tester, LogicalKeyboardKey.arrowRight);
    for (var i = 0; i < 2; i++) {
      await key(tester, LogicalKeyboardKey.arrowDown);
    }
    await key(tester, LogicalKeyboardKey.enter);
    expect(find.text('Cannot load image'), findsOneWidget, reason: 'preview');
    await key(tester, LogicalKeyboardKey.enter);
    expect(luna.calls.single.$2['id'], 'com.webos.app.imageviewer');
    await key(tester, LogicalKeyboardKey.escape);
    expect(find.text('Cannot load image'), findsNothing);
    // The focus is back on the file.
    await key(tester, LogicalKeyboardKey.enter);
    expect(find.text('Cannot load image'), findsOneWidget);
  });

  testWidgets('a press on the preview opens it, a press beside it closes it', (
    tester,
  ) async {
    await show(tester, 'Image', [file('/m/a/one.jpg')]);
    await tester.pumpAndSettle();
    await tester.tap(find.text('one'));
    await settle(tester);
    await tester.tap(find.text('Cannot load image'));
    expect(luna.calls.length, 1);
    await tester.tapAt(const Offset(20, 20));
    await settle(tester);
    expect(find.text('Cannot load image'), findsNothing);
  });

  testWidgets('says so when the app for a file does not start', (tester) async {
    await show(tester, 'Audio', [file('/m/a/song.mp3')]);
    luna.launchReply = {'returnValue': false};
    await tester.tap(find.text('song'));
    await tester.pump();
    await tester.pump();
    expect(find.text('The viewer could not be opened.'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('empty and without a bus', (tester) async {
    await show(tester, 'Image', []);
    expect(find.text('Loading'), findsOneWidget);
    await tester.pump(MediaLibrary.loadingTime);
    await tester.pump();
    expect(find.text('No files found'), findsOneWidget);
    await tester.pumpWidget(const GalleryApp(library: null));
    expect(find.textContaining('not available'), findsOneWidget);
  });

  testWidgets('arrow keys stay in the files until Left leaves them', (
    tester,
  ) async {
    await show(tester, 'Image', [
      for (var i = 0; i < 3; i++) file('/m/a/$i.jpg'),
    ]);
    await key(tester, LogicalKeyboardKey.arrowRight);
    for (var i = 0; i < 4; i++) {
      await key(tester, LogicalKeyboardKey.arrowDown);
    }
    await key(tester, LogicalKeyboardKey.enter);
    expect(find.text('Cannot load image'), findsOneWidget);
    await key(tester, LogicalKeyboardKey.arrowDown);
    await key(tester, LogicalKeyboardKey.escape);
    expect(find.text('Cannot load image'), findsNothing);
    await key(tester, LogicalKeyboardKey.arrowLeft);
    await key(tester, LogicalKeyboardKey.arrowDown);
    await key(tester, LogicalKeyboardKey.enter);
    expect(luna.streams.keys, contains('getVideoList'));
  });

  // Renders pictures into $SHOTS to look at.
  final shots = Platform.environment['SHOTS'];
  testWidgets('screenshots', skip: shots == null, (tester) async {
    await tester.runAsync(() async {
      final font = File(Platform.environment['FONT']!).readAsBytesSync();
      final icons = File(Platform.environment['ICONS']!).readAsBytesSync();
      for (final (name, data) in [('Roboto', font), ('MaterialIcons', icons)]) {
        await (FontLoader(
          name,
        )..addFont(Future.value(ByteData.sublistView(data)))).load();
      }
    });
    final pictures =
        Directory('$shots/pictures')
            .listSync(recursive: true)
            .whereType<File>()
            .map((f) => f.path)
            .toList()
          ..sort();
    await show(tester, 'Image', [for (final p in pictures) file(p)]);
    await settle(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await settle(tester);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('$shots/grid.png'),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    for (var i = 0; i < 5; i++) {
      await settle(tester);
    }
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('$shots/preview.png'),
    );
  });
}
