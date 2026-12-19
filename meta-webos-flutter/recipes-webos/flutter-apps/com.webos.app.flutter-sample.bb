# Copyright (c) 2026 Tux Developer
#
# SPDX-License-Identifier: Apache-2.0

SUMMARY = "Flutter sample app for webOS"
DESCRIPTION = "A small Flutter app packaged as a webOS native app. It shows \
the app id and display that the application manager passed to it, and the \
window size the compositor gave it."
SECTION = "webos/apps"
LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/Apache-2.0;md5=89aea4e17d99a7cacdbeed46a0096b10"

PV = "1.0.0"

SRC_URI = "\
    file://webos-flutter-sample \
    file://icon.png \
"
S = "${UNPACKDIR}/webos-flutter-sample"

PUBSPEC_APPNAME = "webos_flutter_sample"
PUBSPEC_IGNORE_LOCKFILE = "1"
FLUTTER_APPLICATION_INSTALL_SUFFIX = "${PN}"

WEBOS_FLUTTER_APP_ID = "com.webos.app.flutter-sample"
WEBOS_FLUTTER_APP_TITLE = "Flutter Sample"
WEBOS_FLUTTER_APP_ICON = "icon.png"

inherit flutter-app webos_flutter_app

do_compile[network] = "1"
