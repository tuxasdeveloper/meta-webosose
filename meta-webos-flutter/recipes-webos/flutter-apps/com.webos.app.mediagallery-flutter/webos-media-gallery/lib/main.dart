// Copyright (c) 2026 Tux Developer
//
// SPDX-License-Identifier: Apache-2.0

import 'package:flutter/material.dart';
import 'package:webos_luna/webos_luna.dart';

import 'gallery.dart';
import 'media.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // The grid can show many pictures; the default keeps up to 100 MB of them.
  PaintingBinding.instance.imageCache.maximumSizeBytes = 48 << 20;

  final luna = LunaBus.instance;
  final params = launchParameters();
  runApp(
    GalleryApp(
      library: luna == null
          ? null
          : MediaLibrary(
              luna,
              kind: MediaKind.byId(params['appMode']) ?? MediaKind.image,
              folder: params['folder'] as String?,
            ),
    ),
  );
}
