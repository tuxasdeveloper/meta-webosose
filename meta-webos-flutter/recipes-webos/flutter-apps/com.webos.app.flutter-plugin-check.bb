# Copyright (c) 2026 Tux Developer
#
# SPDX-License-Identifier: Apache-2.0

SUMMARY = "Check of the Flutter plugins on webOS"
DESCRIPTION = "Uses each Flutter plugin that works on webOS, as any app would, \
and shows and logs the results. It is not in webos-image."
SECTION = "webos/apps"
LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/Apache-2.0;md5=89aea4e17d99a7cacdbeed46a0096b10"
PV = "1.0.0"

S = "${FLUTTER_WEBOS_PLUGINS_DIR}/examples/plugin_check"

PUBSPEC_APPNAME = "webos_flutter_plugin_check"
PUBSPEC_IGNORE_LOCKFILE = "1"
FLUTTER_APPLICATION_INSTALL_SUFFIX = "${PN}"

WEBOS_FLUTTER_APP_ID = "com.webos.app.flutter-plugin-check"
WEBOS_FLUTTER_APP_TITLE = "Flutter Plugin Check"
WEBOS_FLUTTER_PLUGINS = "connectivity_plus path_provider sqflite url_launcher"
WEBOS_FLUTTER_DB8_READ = "com.webos.notificationhistory:1"

inherit flutter-app webos_flutter_app

do_compile[network] = "1"
