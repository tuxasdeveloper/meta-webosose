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

## Plugins

Plugins work if they use the standard Flutter Linux plugin API that
flutter-embedded-linux implements, or if they are Dart-only or FFI plugins.
meta-flutter packages several. LG's Flutter-for-webOS plugins are proprietary
and are built against LG's own closed embedder, so they are not used here.
Plugins that call webOS services (luna-service2) still need to be written.

## Not done yet

- A plugin for luna-service2 calls.
- The Back key: the compositor sends it as a key event, and Flutter's default
  handling applies.
- SAM lifecycle version 2 (relaunch and pause through luna); apps use
  version 1, where SAM starts and stops the process.
