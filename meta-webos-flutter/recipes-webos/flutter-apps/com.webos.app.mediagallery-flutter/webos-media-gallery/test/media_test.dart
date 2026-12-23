import 'package:flutter_test/flutter_test.dart';
import 'package:webos_media_gallery/media.dart';

import 'fake_luna.dart';

void main() {
  late FakeLuna luna;
  late MediaLibrary library;

  Future<void> start(WidgetTester tester) async {
    luna = FakeLuna();
    library = MediaLibrary(luna);
    addTearDown(library.dispose);
    luna.devices([device('storage:///media/multimedia')]);
    await tester.pump();
    await tester.pump();
  }

  testWidgets('groups files by folder and merges pages', (tester) async {
    await start(tester);
    expect(library.loading, isTrue);
    luna.streams['getImageList']!.add({
      'subscribed': true,
      'returnValue': true,
    });
    await tester.pump();
    expect(library.loading, isTrue);

    luna.list('Image', [file('/m/a/1.jpg'), file('/m/b/2.jpg', title: 'Two')]);
    luna.list('Image', [file('/m/a/3.jpg'), file('/m/a/1.jpg')]);
    await tester.pump();
    expect(library.loading, isFalse);
    expect(library.folders, ['/m/a', '/m/b']);
    expect(library.items.map((i) => i.title), ['1', '3']);
    library.selectFolder('/m/b');
    expect(library.items.single.title, 'Two');
  });

  testWidgets('paths are taken as they are', (tester) async {
    await start(tester);
    luna.list('Image', [file('file:///m/a b/100% #2 노래.jpg')]);
    await tester.pump();
    expect(library.items.single.path, '/m/a b/100% #2 노래.jpg');
    expect(library.items.single.title, '100% #2 노래');
  });

  testWidgets('same folder name on two drives stays apart', (tester) async {
    await start(tester);
    luna.list('Image', [file('/usb0/DCIM/1.jpg'), file('/usb1/DCIM/1.jpg')]);
    await tester.pump();
    expect(library.folders.length, 2);
  });

  testWidgets('no device ends loading and clears the files', (tester) async {
    await start(tester);
    luna.list('Image', [file('/m/a/1.jpg')]);
    await tester.pump();
    luna.devices([device('storage:///media/multimedia', available: false)]);
    await tester.pump();
    expect(library.folder, isNull);
    expect(library.loading, isFalse);
    expect(luna.cancelled, ['getImageList']);
  });

  testWidgets('a changed device gives a new list without gone files', (
    tester,
  ) async {
    await start(tester);
    luna.list('Image', [file('/m/a/1.jpg'), file('/m/a/2.jpg')]);
    await tester.pump();
    luna.devices([device('storage:///media/multimedia', images: 1)]);
    await tester.pump(MediaLibrary.settleTime);
    expect(library.items.length, 2, reason: 'kept until the new list is in');
    luna.list('Image', [file('/m/a/2.jpg')]);
    await tester.pump();
    expect(library.items.single.path, '/m/a/2.jpg');
  });

  testWidgets('loading gives up when nothing is found', (tester) async {
    await start(tester);
    await tester.pump(MediaLibrary.loadingTime);
    expect(library.loading, isFalse);
  });

  testWidgets('videos use their thumbnail and open in the player', (
    tester,
  ) async {
    await start(tester);
    library.kind = MediaKind.video;
    luna.list('Video', [
      file('/m/v/1.mp4', thumbnail: '/media/.thumbnail/x/1.jpg'),
      file('/m/v/2.mp4'),
    ]);
    await tester.pump();
    final [first, second] = library.items;
    expect(first.thumbnail(MediaKind.video), '/media/.thumbnail/x/1.jpg');
    expect(second.thumbnail(MediaKind.video), isNull);
    expect(await library.open(first), isTrue);
    final (uri, payload) = luna.calls.single;
    expect(uri, 'luna://com.webos.service.applicationmanager/launch');
    expect(payload['id'], 'com.webos.app.videoplayer');
    expect(payload['params'], {
      'videoList': {
        'results': [
          {'file_path': '/m/v/1.mp4', 'uri': 'storage:///m/v/1.mp4'},
        ],
        'count': 1,
      },
    });
  });

  testWidgets('a song opens in the player with its folder', (tester) async {
    await start(tester);
    library.kind = MediaKind.audio;
    luna.list('Audio', [
      file('/m/a/3.mp3'),
      file('/m/b/2.mp3'),
      file('/m/a/1.mp3'),
    ]);
    await tester.pump();
    expect(await library.open(library.items[1]), isTrue);
    final payload = luna.calls.single.$2;
    expect(payload['id'], 'com.webos.app.audioplayer');
    final params = payload['params'] as Map;
    expect(params['index'], 1);
    expect(
      [for (final r in params['audioList']['results']) r['file_path']],
      ['/m/a/1.mp3', '/m/a/3.mp3'],
    );
  });

  testWidgets('scans local storage once each time it appears', (tester) async {
    await start(tester);
    final local = device('storage:///media/multimedia', images: 1);
    luna.devices([local, device('msc://usb0/a')]);
    await tester.pump();
    expect(luna.scans, ['/media/multimedia']);
    luna.devices([]);
    luna.devices([local]);
    await tester.pump();
    expect(luna.scans.length, 2);
    await tester.pump(MediaLibrary.loadingTime);
  });

  testWidgets('the image viewer gets the chosen picture first', (tester) async {
    await start(tester);
    luna.list('Image', [
      file('/media/multimedia/1.jpg'),
      file('/media/multimedia/2.jpg'),
      file('/elsewhere/3.jpg'),
    ]);
    await tester.pump();
    await library.open(library.items[1]);
    final params = luna.calls.single.$2['params'] as Map;
    expect(params['device_uri'], 'storage:///media/multimedia');
    expect(
      [for (final r in params['imageList']['results']) r['file_path']],
      ['/media/multimedia/2.jpg', '/media/multimedia/1.jpg'],
    );
  });
}
