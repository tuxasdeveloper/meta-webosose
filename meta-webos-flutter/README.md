# meta-webos-flutter

Flutter apps for webOS OSE, built from source with
[meta-flutter](https://github.com/meta-flutter/meta-flutter) (`wrynose`
branch). It works on every webOS OSE machine that meta-flutter's engine
supports: Raspberry Pi 5 (aarch64), QEMU x86-64, and WSL2.

## How a Flutter app gets a window on webOS

luna-surfacemanager, the webOS compositor, offers `wl_shell` and webOS's own
`wl_webos_shell`. It has no xdg-shell, which is the only shell the open-source
Flutter embedders speak. This layer patches the
[flutter-embedded-linux](https://github.com/flutter-elinux/flutter-embedded-linux)
Wayland embedder (`flutter-client`) with a webOS shell backend. It works the
way the webOS Qt platform plugin does:

- The surface gets the `wl_shell` top-level role and a `wl_webos_shell` surface.
- `appId` comes from `WEBOS_APP_ID`, then `APP_ID` (the application manager,
  SAM, sets it for native apps), then `--app-id`.
- `_WEBOS_WINDOW_TYPE` is `_WEBOS_WINDOW_TYPE_CARD` unless `WEBOS_WINDOW_TYPE`
  says otherwise.
- `title` comes from `--title`, and `displayAffinity` from `DISPLAY_ID` (set
  by SAM).
- The window follows the webOS state (full screen, minimized) and close events.

When the compositor has no `wl_webos_shell`, as with WSLg or Weston, the
embedder uses xdg-shell as before. `FLUTTER_WEBOS_SHELL=0` forces xdg-shell.

The patch is
`recipes-graphics/flutter-elinux/flutter-wayland-client/0001-wayland-add-a-webOS-shell-backend.patch`.

## Contents

| Path | What it does |
|---|---|
| `recipes-graphics/flutter-elinux/flutter-wayland-client_%.bbappend` | Applies the webOS shell patch and builds it in. |
| `recipes-graphics/flutter-engine/flutter-engine_%.bbappend` | Builds only the release engine; debug and profile would triple the engine compile. |
| `classes/webos_flutter_app.bbclass` | Packages a meta-flutter app as a webOS native app (`appinfo.json` and a launcher in `/usr/palm/applications/<id>`). |
| `recipes-webos/flutter-apps/com.webos.app.flutter-sample.bb` | A sample app. It shows the app id, display, and window size it got. |
| `recipes-webos/flutter-apps/com.webos.app.mediagallery-flutter.bb` | The media gallery. It takes the place of the QML app with the same app id, unless Flutter is turned off. |
| `recipes-webos/webos-flutter-luna/` | A C library through which Flutter apps call Luna services. |
| `conf/include/flutter-webos-plugins.inc` | The revision of [flutter-webos-plugins](https://github.com/tuxasdeveloper/flutter-webos-plugins), which has the Dart packages for apps. |
| `recipes-core/packagegroups/packagegroup-webos-flutter.bb` | The engine, the embedder, and the sample app. |
| `recipes-core/images/webos-image.bbappend` | Adds the packagegroup to `webos-image`. |

## Turning it off

The layer adds Flutter to `webos-image` by default. To keep the layer but
leave Flutter out of the image, set this in `webos-local.conf`:

    WEBOS_FLUTTER_IN_IMAGE = "0"

## Packaging your own app

    SRC_URI = "git://example.com/my_app.git;protocol=https;branch=main"
    SRCREV = "..."
    PUBSPEC_APPNAME = "my_app"
    FLUTTER_APPLICATION_INSTALL_SUFFIX = "${PN}"

    WEBOS_FLUTTER_APP_ID = "com.example.myapp"
    WEBOS_FLUTTER_APP_TITLE = "My App"
    WEBOS_FLUTTER_APP_ICON = "icon.png"

    inherit flutter-app webos_flutter_app

    do_compile[network] = "1"

## Calling Luna services

List the permission groups the app needs in its recipe:

    WEBOS_FLUTTER_APP_PERMISSIONS = "application.launcher mediaindexer.operation"

and the package in the app's `pubspec.yaml`:

    dependencies:
      webos_luna: any

Then:

    import 'package:webos_luna/webos_luna.dart';

    final luna = LunaBus.instance;
    final reply = await luna?.call('luna://com.webos.service.../method', {});
    luna?.subscribe('luna://com.webos.service.../method', {}).listen(print);

    final parameters = launchParameters();

`LunaBus.instance` is null when the app was not started by the application
manager. Failed calls are replies with `returnValue` false.

The bus knows a native app by its program, so the class gives each app its own
copy of `flutter-client` and Luna role and permission files for it.

## Reading db8

Add `webos_db8: any` to the app's `pubspec.yaml`, and list the kinds that the app
reads in its recipe:

    WEBOS_FLUTTER_DB8_READ = "com.webos.notificationhistory:1"

This writes a db8 permission file, which webOS loads when it starts. The
[package](https://github.com/tuxasdeveloper/flutter-webos-plugins/tree/main/packages/webos_db8)
describes the queries.

## Plugins

A plugin works if it is Dart-only or an FFI plugin, or if it uses the plugin API
of flutter-embedded-linux. A plugin made for the GTK version of Flutter does not.

| Plugin | On webOS |
|---|---|
| `shared_preferences`, `package_info_plus`, `device_info_plus` | Work as they are. |
| `connectivity_plus`, `path_provider`, `sqflite`, `url_launcher` | Have a webOS version in flutter-webos-plugins. List them in the recipe. |

    WEBOS_FLUTTER_PLUGINS = "connectivity_plus path_provider sqflite url_launcher"

List a plugin also when only another package uses it. The app itself needs no
change, and the class adds the Luna permissions.

- `connectivity_plus` asks the webOS connection manager.
- `url_launcher` opens http and https links in the webOS browser, and no others.
- `path_provider` gives each app its own documents folder, because webOS has none
  for the user.
- `sqflite` uses the SQLite library of the system.

Each app has its own data, in `~/.local/share/flutter-apps/<app id>`, and its own
cache, in `flutter-apps/<app id>` of the system's cache folder.

`com.webos.app.flutter-plugin-check` uses all of them and shows the results. It is
not in the image: `bitbake com.webos.app.flutter-plugin-check`.

To work on an app outside the build, write a `pubspec_overrides.yaml` that points
the packages at a clone of flutter-webos-plugins. Remove it before the
build, which writes its own.

LG's Flutter for webOS
([guide](https://webostv.developer.lge.com/develop/guides/flutter-for-webos),
[plugins](https://github.com/lg-flutter-webos/plugins)) is for webOS TV 26 and
later, and its engine is published only for 32-bit ARM, so it is not used here.
Its Luna plugin, `webos_service_bridge`, is proprietary. Many of the other
plugins are under BSD, MIT or Apache licences, but several need native code
that is not in that repository, or TV libraries that webOS OSE does not have.

## Not done yet

- The Back key: the compositor sends it as a key event, and Flutter's default
  handling applies.
- SAM lifecycle version 2 (relaunch and pause through luna); apps use
  version 1, where SAM starts and stops the process.
