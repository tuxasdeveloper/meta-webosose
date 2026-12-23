# Copyright (c) 2026 Tux Developer
#
# SPDX-License-Identifier: Apache-2.0
#
# The Dart packages for Flutter apps on webOS, with their native library.

FLUTTER_WEBOS_PLUGINS_DIR = "${UNPACKDIR}/flutter-webos-plugins"
FLUTTER_WEBOS_PLUGINS_URI ?= "git://github.com/tuxasdeveloper/flutter-webos-plugins.git;protocol=https;branch=main"
SRCREV_flutter-webos-plugins ?= "beb6a2756772c80e0a4082f1d7f5e0d981c56ec9"
SRCREV_FORMAT ?= "flutter-webos-plugins"

SRC_URI:append = " ${FLUTTER_WEBOS_PLUGINS_URI};name=flutter-webos-plugins;destsuffix=flutter-webos-plugins"
