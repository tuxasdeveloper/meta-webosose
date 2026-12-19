# Copyright (c) 2026 Tux Developer
#
# SPDX-License-Identifier: Apache-2.0

SUMMARY = "Flutter runtime and apps for webOS"
LICENSE = "Apache-2.0"

inherit packagegroup

RDEPENDS:${PN} = "\
    flutter-engine \
    flutter-wayland-client \
    com.webos.app.flutter-sample \
"
