# Copyright (c) 2026 Tux Developer
#
# SPDX-License-Identifier: Apache-2.0

SUMMARY = "Luna service bus calls for Flutter apps"
DESCRIPTION = "A small C library that Flutter apps call with dart:ffi to reach \
luna-service2. It runs the bus in a thread of its own."
SECTION = "webos/libs"
LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/Apache-2.0;md5=89aea4e17d99a7cacdbeed46a0096b10"

DEPENDS = "glib-2.0 luna-service2"

require conf/include/flutter-webos-plugins.inc

S = "${FLUTTER_WEBOS_PLUGINS_DIR}/native/webos-flutter-luna"

inherit cmake pkgconfig
