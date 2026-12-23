// Copyright (c) 2026 Tux Developer
//
// SPDX-License-Identifier: Apache-2.0

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'media.dart';

const _background = Color(0xFF17191D);
const _panel = Color(0xFF24272D);
const _tile = Color(0xFF32363E);
const _accent = Color(0xFFCF0652);
const _columns = 5;

class _Strings {
  const _Strings(
    this.image,
    this.video,
    this.audio,
    this.loading,
    this.empty,
    this.emptyHint,
    this.cannotLoad,
    this.noViewer,
    this.noBus,
  );

  final String image, video, audio, loading, empty, emptyHint;
  final String cannotLoad, noViewer, noBus;

  static const _english = _Strings(
    'Image',
    'Video',
    'Audio',
    'Loading',
    'No files found',
    'Connect a USB drive, or copy files to this device.',
    'Cannot load image',
    'The viewer could not be opened.',
    'The media service is not available.',
  );
  static const _korean = _Strings(
    '이미지',
    '비디오',
    '오디오',
    '로딩 중',
    '파일이 없습니다',
    'USB 드라이브를 연결하거나 이 기기에 파일을 복사하세요.',
    '이미지를 불러올 수 없습니다',
    '뷰어를 열 수 없습니다.',
    '미디어 서비스를 사용할 수 없습니다.',
  );

  static _Strings get current =>
      ui.PlatformDispatcher.instance.locale.languageCode == 'ko'
      ? _korean
      : _english;

  String kind(MediaKind kind) => switch (kind) {
    MediaKind.image => image,
    MediaKind.video => video,
    MediaKind.audio => audio,
  };
}

IconData _icon(MediaKind kind) => switch (kind) {
  MediaKind.image => Icons.image_outlined,
  MediaKind.video => Icons.movie_outlined,
  MediaKind.audio => Icons.music_note_outlined,
};

/// Sizes are designed for a screen 1080 pixels high.
extension on BuildContext {
  double px(double design) => design * MediaQuery.sizeOf(this).height / 1080;
}

class GalleryApp extends StatelessWidget {
  const GalleryApp({super.key, required this.library});

  /// Null if there is no Luna bus.
  final MediaLibrary? library;

  @override
  Widget build(BuildContext context) {
    final library = this.library;
    return MaterialApp(
      title: 'Media Gallery',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _accent,
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: _background,
      ),
      home: Scaffold(
        body: library == null
            ? _Message(icon: Icons.error_outline, title: _Strings.current.noBus)
            : ListenableBuilder(
                listenable: library,
                builder: (context, _) => _Gallery(library: library),
              ),
      ),
    );
  }
}

class _Gallery extends StatefulWidget {
  const _Gallery({required this.library});

  final MediaLibrary library;

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  final _menu = FocusScopeNode(debugLabel: 'menu');
  final _files = FocusScopeNode(debugLabel: 'files');
  final _previewFocus = FocusScopeNode(debugLabel: 'preview');
  MediaItem? _preview;
  FocusNode? _focusBeforePreview;

  MediaLibrary get _library => widget.library;

  void _notify(String message) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(
            message,
            style: TextStyle(fontSize: context.px(26)),
            textAlign: TextAlign.center,
          ),
        ),
      );
  }

  Future<void> _open(MediaItem item) async {
    if (!await _library.open(item) && mounted) {
      _notify(_Strings.current.noViewer);
    }
  }

  void _activate(MediaItem item) {
    if (_library.kind == MediaKind.image) {
      _focusBeforePreview = FocusManager.instance.primaryFocus;
      setState(() => _preview = item);
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _previewFocus.requestFocus(),
      );
    } else {
      _open(item);
    }
  }

  void _closePreview() {
    setState(() => _preview = null);
    _focusBeforePreview?.requestFocus();
  }

  @override
  void dispose() {
    _menu.dispose();
    _files.dispose();
    _previewFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final preview = _preview;
    return Stack(
      children: [
        Row(
          children: [
            _FocusArea(
              node: _menu,
              autofocus: true,
              exit: TraversalDirection.right,
              next: _files,
              child: _KindMenu(library: _library),
            ),
            Expanded(
              child: _FocusArea(
                node: _files,
                exit: TraversalDirection.left,
                next: _menu,
                child: _content(context),
              ),
            ),
          ],
        ),
        if (preview != null)
          _Preview(
            item: preview,
            focus: _previewFocus,
            onOpen: () => _open(preview),
            onClose: _closePreview,
          ),
      ],
    );
  }

  Widget _content(BuildContext context) {
    final strings = _Strings.current;
    final folder = _library.folder;
    if (folder == null) {
      return _library.loading
          ? _Message(title: strings.loading, busy: true)
          : _Message(
              icon: _icon(_library.kind),
              title: strings.empty,
              hint: strings.emptyHint,
            );
    }
    final items = _library.items;
    return Padding(
      padding: EdgeInsets.all(context.px(40)),
      child: Column(
        children: [
          SizedBox(
            height: context.px(230),
            child: ListView.separated(
              key: PageStorageKey('folders ${_library.kind}'),
              scrollDirection: Axis.horizontal,
              itemCount: _library.folders.length,
              separatorBuilder: (context, _) => SizedBox(width: context.px(24)),
              itemBuilder: (context, index) {
                final path = _library.folders[index];
                return _FolderTile(
                  path: path,
                  items: _library.itemsIn(path),
                  kind: _library.kind,
                  selected: path == folder,
                  onTap: () => _library.selectFolder(path),
                );
              },
            ),
          ),
          SizedBox(height: context.px(32)),
          Expanded(
            child: GridView.builder(
              key: PageStorageKey('files ${_library.kind} $folder'),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: _columns,
                mainAxisSpacing: context.px(16),
                crossAxisSpacing: context.px(16),
              ),
              itemCount: items.length,
              itemBuilder: (context, index) => _FileTile(
                key: ValueKey(items[index].path),
                item: items[index],
                kind: _library.kind,
                onTap: () => _activate(items[index]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Keeps the arrow keys inside child, except that they go on to next in the
/// exit direction. Otherwise Down on the last row of files would find the menu.
class _FocusArea extends StatelessWidget {
  const _FocusArea({
    required this.node,
    required this.exit,
    required this.next,
    required this.child,
    this.autofocus = false,
  });

  final FocusScopeNode node;
  final TraversalDirection exit;
  final FocusScopeNode next;
  final Widget child;
  final bool autofocus;

  void _move(DirectionalFocusIntent intent) {
    final focus = FocusManager.instance.primaryFocus;
    final moved = focus?.focusInDirection(intent.direction) ?? false;
    if (moved || intent.direction != exit) return;
    if (next.traversalDescendants.isEmpty) return;
    next.requestFocus();
    if (next.focusedChild == null) next.nextFocus();
  }

  @override
  Widget build(BuildContext context) => Actions(
    actions: {
      DirectionalFocusIntent: CallbackAction<DirectionalFocusIntent>(
        onInvoke: (intent) {
          _move(intent);
          return null;
        },
      ),
    },
    child: FocusScope(node: node, autofocus: autofocus, child: child),
  );
}

/// Something to press, with a border when it has the focus of the remote
/// control's arrow keys.
class _Pressable extends StatefulWidget {
  const _Pressable({
    required this.onTap,
    required this.child,
    this.color = _tile,
    this.autofocus = false,
  });

  final VoidCallback onTap;
  final Widget child;
  final Color color;
  final bool autofocus;

  @override
  State<_Pressable> createState() => _PressableState();
}

class _PressableState extends State<_Pressable> {
  bool _focused = false;

  void _onFocus(bool focused) {
    setState(() => _focused = focused);
    if (focused) {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 150),
        alignment: 0.5,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(context.px(12));
    return Material(
      color: widget.color,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        autofocus: widget.autofocus,
        onTap: widget.onTap,
        onFocusChange: _onFocus,
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: _focused ? Colors.white : Colors.transparent,
              width: context.px(4),
            ),
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

class _KindMenu extends StatelessWidget {
  const _KindMenu({required this.library});

  final MediaLibrary library;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: context.px(280),
      color: _panel,
      padding: EdgeInsets.all(context.px(20)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (final kind in MediaKind.values)
            Padding(
              padding: EdgeInsets.symmetric(vertical: context.px(8)),
              child: _Pressable(
                autofocus: kind == library.kind,
                color: kind == library.kind ? _accent : _tile,
                onTap: () => library.kind = kind,
                child: Padding(
                  padding: EdgeInsets.all(context.px(22)),
                  child: Row(
                    children: [
                      Icon(_icon(kind), size: context.px(36)),
                      SizedBox(width: context.px(16)),
                      Expanded(
                        child: Text(
                          _Strings.current.kind(kind),
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: context.px(28)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _FolderTile extends StatelessWidget {
  const _FolderTile({
    required this.path,
    required this.items,
    required this.kind,
    required this.selected,
    required this.onTap,
  });

  final String path;
  final List<MediaItem> items;
  final MediaKind kind;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final name = path.substring(path.lastIndexOf('/') + 1);
    return SizedBox(
      width: context.px(220),
      child: _Pressable(
        color: selected ? _accent : _tile,
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(context.px(12)),
          child: Column(
            children: [
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  childAspectRatio: 1.2,
                  mainAxisSpacing: context.px(4),
                  crossAxisSpacing: context.px(4),
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    for (final item in items.take(4))
                      _Thumbnail(
                        path: item.thumbnail(kind),
                        kind: kind,
                        fit: BoxFit.cover,
                      ),
                  ],
                ),
              ),
              SizedBox(height: context.px(6)),
              Text(
                '${name.isEmpty ? '/' : name} (${items.length})',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: context.px(22)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FileTile extends StatelessWidget {
  const _FileTile({
    super.key,
    required this.item,
    required this.kind,
    required this.onTap,
  });

  final MediaItem item;
  final MediaKind kind;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _Pressable(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _Thumbnail(
              path: item.thumbnail(kind),
              kind: kind,
              fit: BoxFit.contain,
            ),
          ),
          Padding(
            padding: EdgeInsets.all(context.px(10)),
            child: Text(
              item.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: context.px(22)),
            ),
          ),
        ],
      ),
    );
  }
}

/// A picture decoded at the size it is shown at, or an icon.
class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.path, required this.kind, required this.fit});

  final String? path;
  final MediaKind kind;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final path = this.path;
    return LayoutBuilder(
      builder: (context, constraints) {
        final icon = Center(
          child: Icon(
            _icon(kind),
            size: constraints.biggest.shortestSide * 0.45,
            color: Colors.white38,
          ),
        );
        if (path == null) return icon;
        final pixels =
            constraints.maxWidth * MediaQuery.devicePixelRatioOf(context);
        return Image(
          image: ResizeImage(
            FileImage(File(path)),
            width: pixels.ceil(),
            height: pixels.ceil(),
            policy: ResizeImagePolicy.fit,
          ),
          fit: fit,
          gaplessPlayback: true,
          errorBuilder: (_, _, _) => icon,
        );
      },
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.title,
    this.hint,
    this.icon,
    this.busy = false,
  });

  final String title;
  final String? hint;
  final IconData? icon;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final hint = this.hint;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (busy) const CircularProgressIndicator(color: _accent),
          if (icon != null)
            Icon(icon, size: context.px(120), color: Colors.white38),
          SizedBox(height: context.px(24)),
          Text(title, style: TextStyle(fontSize: context.px(36))),
          if (hint != null)
            Padding(
              padding: EdgeInsets.only(top: context.px(12)),
              child: Text(
                hint,
                style: TextStyle(
                  fontSize: context.px(24),
                  color: Colors.white70,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A picture over the dimmed gallery. A press on it, or OK, opens the viewer; a
/// press beside it, or Back, closes it.
class _Preview extends StatelessWidget {
  const _Preview({
    required this.item,
    required this.focus,
    required this.onOpen,
    required this.onClose,
  });

  final MediaItem item;
  final FocusScopeNode focus;
  final VoidCallback onOpen;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return CallbackShortcuts(
      bindings: {
        for (final key in [
          LogicalKeyboardKey.escape,
          LogicalKeyboardKey.goBack,
          LogicalKeyboardKey.browserBack,
        ])
          SingleActivator(key): onClose,
        for (final key in [LogicalKeyboardKey.enter, LogicalKeyboardKey.select])
          SingleActivator(key): onOpen,
      },
      child: FocusScope(
        node: focus,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onClose,
          child: ColoredBox(
            color: const Color(0xCC000000),
            child: Center(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.6, end: 1),
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                builder: (context, scale, child) =>
                    Transform.scale(scale: scale, child: child),
                child: GestureDetector(
                  onTap: onOpen,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: size.width * 0.8,
                      maxHeight: size.height * 0.85,
                    ),
                    child: Image(
                      image: ResizeImage(
                        FileImage(File(item.path)),
                        width: size.width.ceil(),
                        height: size.height.ceil(),
                        policy: ResizeImagePolicy.fit,
                      ),
                      errorBuilder: (context, _, _) => _Message(
                        icon: Icons.broken_image_outlined,
                        title: _Strings.current.cannotLoad,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
