import 'dart:async';

import 'package:webos_luna/webos_luna.dart';

/// Replies with what the media indexer sent on a device.
class FakeLuna implements Luna {
  final calls = <(String, Json)>[];
  final scans = <Object?>[];
  final streams = <String, StreamController<Json>>{};
  final cancelled = <String>[];
  Json launchReply = {'returnValue': true};

  @override
  Future<Json> call(String uri, Json payload) async {
    if (uri.endsWith('/requestMediaScan')) {
      scans.add(payload['path']);
      return {'returnValue': true};
    }
    calls.add((uri, payload));
    return launchReply;
  }

  @override
  Stream<Json> subscribe(String uri, Json payload) {
    final method = uri.split('/').last;
    final controller = StreamController<Json>(
      onCancel: () => cancelled.add(method),
    );
    streams[method] = controller;
    return controller.stream;
  }

  void devices(List<Json> devices) => streams['getDeviceList']!.add({
    'returnValue': true,
    'pluginList': [
      {'uri': 'msc', 'deviceList': devices, 'active': true},
      {'uri': 'upnp', 'deviceList': <Json>[], 'active': false},
    ],
  });

  void list(String kind, List<Json> results) => streams['get${kind}List']!.add({
    'returnValue': true,
    '${kind.toLowerCase()}List': {'results': results, 'count': results.length},
  });
}

Json device(String uri, {bool available = true, int images = 0}) => {
  'uri': uri,
  'available': available,
  'state': 'idle',
  'imageCount': images,
  'videoCount': 0,
  'audioCount': 0,
};

Json file(String path, {String? title, String? thumbnail}) => {
  'uri': 'storage://$path',
  'file_path': path,
  'title': ?title,
  'thumbnail': ?thumbnail,
};
