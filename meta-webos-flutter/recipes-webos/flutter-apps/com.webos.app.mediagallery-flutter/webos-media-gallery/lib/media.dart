// Copyright (c) 2026 Tux Developer
//
// SPDX-License-Identifier: Apache-2.0

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:webos_luna/webos_luna.dart';

const _indexer = 'luna://com.webos.service.mediaindexer';
const _file = 'file://';

enum MediaKind {
  image('Image'),
  video('Video'),
  audio('Audio');

  const MediaKind(this.id);

  /// The name in the media indexer's methods and in the app's launch
  /// parameter `appMode`.
  final String id;

  String get _method => '$_indexer/get${id}List';
  String get _replyKey => '${id.toLowerCase()}List';

  static MediaKind? byId(Object? id) =>
      values.where((kind) => kind.id == id).firstOrNull;
}

/// A file the media indexer found.
class MediaItem {
  MediaItem._(this.record, this.path);

  /// Returns null for a record without a file.
  static MediaItem? fromRecord(Json record) {
    final path = record['file_path'];
    if (path is! String || path.isEmpty) return null;
    // Not a real URI: the indexer does not encode characters such as % or #.
    return MediaItem._(
      record,
      path.startsWith(_file) ? path.substring(_file.length) : path,
    );
  }

  /// The indexer's own record, which the viewer apps take as a parameter.
  final Json record;
  final String path;

  String get uri => record['uri'] as String? ?? '';

  /// The folder's full path tells folders with the same name apart.
  String get folder {
    final slash = path.lastIndexOf('/');
    return slash > 0 ? path.substring(0, slash) : '/';
  }

  String get title {
    final title = record['title'];
    if (title is String && title.isNotEmpty) return title;
    final file = path.substring(path.lastIndexOf('/') + 1);
    final dot = file.lastIndexOf('.');
    return dot > 0 ? file.substring(0, dot) : file;
  }

  /// The picture that stands for the file, or null if there is none.
  String? thumbnail(MediaKind kind) {
    final thumbnail = record['thumbnail'];
    if (thumbnail is String && thumbnail.isNotEmpty) return thumbnail;
    return kind == MediaKind.image ? path : null;
  }
}

/// The media files of one kind on all connected storage, by folder.
class MediaLibrary extends ChangeNotifier {
  MediaLibrary(this._luna, {MediaKind kind = MediaKind.image, String? folder})
    : _kind = kind {
    if (folder != null) _selected[kind] = folder;
    _devices = _luna
        .subscribe('$_indexer/getDeviceList', {})
        .listen(_onDevices);
  }

  /// How long the indexer is left to work after a change before it is asked
  /// again.
  static const settleTime = Duration(seconds: 1);

  /// How long "Loading" may show if the indexer finds nothing.
  static const loadingTime = Duration(seconds: 8);

  final Luna _luna;
  late final StreamSubscription<Json> _devices;
  StreamSubscription<Json>? _list;
  Timer? _settle, _giveUp;

  MediaKind _kind;
  bool _loading = true;
  String? _deviceState;
  final _scanned = <String>{};
  List<String> _deviceUris = [];

  /// The files by path, which keeps one entry if a file is reported again.
  Map<String, MediaItem> _items = {};
  Map<String, List<MediaItem>> _folders = {};
  final _selected = <MediaKind, String>{};

  MediaKind get kind => _kind;
  bool get loading => _loading;
  List<String> get folders => _folders.keys.toList();
  List<MediaItem> itemsIn(String folder) => _folders[folder] ?? const [];

  /// The chosen folder, or the first one.
  String? get folder {
    final folder = _selected[_kind];
    return _folders.containsKey(folder) ? folder : _folders.keys.firstOrNull;
  }

  List<MediaItem> get items {
    final folder = this.folder;
    return folder == null ? const [] : itemsIn(folder);
  }

  set kind(MediaKind kind) {
    if (kind == _kind) return;
    _kind = kind;
    _items = {};
    _folders = {};
    _load();
  }

  void selectFolder(String folder) {
    _selected[_kind] = folder;
    notifyListeners();
  }

  void _onDevices(Json reply) {
    final plugins = reply['pluginList'];
    if (plugins is! List) {
      _setLoading(false);
      return;
    }
    final devices = [
      for (final plugin in plugins.whereType<Json>())
        if (plugin['deviceList'] case final List list)
          for (final device in list.whereType<Json>())
            if (device['available'] == true) device,
    ];
    // The indexer also reports while it only counts; that needs no new list.
    final state = [
      for (final d in devices)
        '${d['uri']} ${d['state']} '
            '${d['imageCount']} ${d['videoCount']} ${d['audioCount']}',
    ].join('\n');
    if (state == _deviceState) return;
    _deviceState = state;
    _deviceUris = [for (final d in devices) d['uri'] as String? ?? ''];
    _scanned.retainAll(_deviceUris);
    _deviceUris.where(_scanned.add).forEach(_scan);

    _settle?.cancel();
    if (devices.isEmpty) {
      _list?.cancel();
      _list = null;
      _items = {};
      _folders = {};
      _setLoading(false);
    } else if (_list == null) {
      _load();
    } else {
      _settle = Timer(settleTime, _load);
    }
  }

  /// The indexer does not watch its folders. It scans them when it starts, so
  /// files copied later need a scan. It reports what it finds as a change of
  /// the device.
  void _scan(String uri) {
    const storage = 'storage://';
    if (!uri.startsWith(storage)) return;
    _luna.call('$_indexer/requestMediaScan', {
      'path': uri.substring(storage.length),
    });
  }

  void _load() {
    _settle?.cancel();
    _list?.cancel();
    _setLoading(_items.isEmpty);

    // Files that are gone are not reported, so the new list replaces the old
    // one. It comes in pages, each a reply of its own.
    var first = true;
    final kind = _kind;
    _list = _luna.subscribe(kind._method, {}).listen((reply) {
      final list = reply[kind._replyKey];
      final results = list is Json ? list['results'] : null;
      if (results is! List) {
        // The first reply only confirms the subscription.
        if (reply['returnValue'] == false) _setLoading(false);
        return;
      }
      if (first) _items = {};
      first = false;
      for (final record in results.whereType<Json>()) {
        final item = MediaItem.fromRecord(record);
        if (item != null) _items[item.path] = item;
      }
      _folders = {};
      for (final item in _items.values) {
        (_folders[item.folder] ??= []).add(item);
      }
      if (kind == MediaKind.audio) {
        // The indexer has no order, but the songs of an album do.
        for (final songs in _folders.values) {
          songs.sort((a, b) => a.path.compareTo(b.path));
        }
      }
      _setLoading(false);
    });
  }

  void _setLoading(bool loading) {
    _giveUp?.cancel();
    if (loading) _giveUp = Timer(loadingTime, () => _setLoading(false));
    _loading = loading;
    notifyListeners();
  }

  /// Opens a file in the app for its kind. Returns false if that fails.
  Future<bool> open(MediaItem item) async {
    switch (_kind) {
      case MediaKind.image:
        // The viewer shows the first picture and steps through the others.
        final device = _deviceUris
            .where((uri) => uri.isNotEmpty && item.uri.startsWith(uri))
            .firstOrNull;
        final results = [
          item.record,
          for (final other in _items.values)
            if (other.path != item.path &&
                (device == null || other.uri.startsWith(device)))
              other.record,
        ];
        return _launch('com.webos.app.imageviewer', {
          'imageList': {'results': results, 'count': results.length},
          'device_uri': device ?? '',
          'images_uri': item.uri,
          'count': results.length,
        });
      case MediaKind.video:
        return _launch('com.webos.app.videoplayer', {
          'videoList': {
            'results': [
              {'file_path': item.path, 'uri': item.uri},
            ],
            'count': 1,
          },
        });
      case MediaKind.audio:
        // The player goes on with the other songs in the folder.
        final songs = itemsIn(item.folder);
        return _launch('com.webos.app.audioplayer', {
          'audioList': {
            'results': [for (final song in songs) song.record],
            'count': songs.length,
          },
          'index': songs.indexWhere((song) => song.path == item.path),
        });
    }
  }

  Future<bool> _launch(String id, Json params) async {
    final reply = await _luna.call(
      'luna://com.webos.service.applicationmanager/launch',
      {'id': id, 'params': params},
    );
    return reply['returnValue'] == true;
  }

  @override
  void dispose() {
    _settle?.cancel();
    _giveUp?.cancel();
    _list?.cancel();
    _devices.cancel();
    super.dispose();
  }
}
