# Copyright (c) 2026 Tux Developer

SUMMARY = "LVGL application support for webOS"
DESCRIPTION = "Window and webOS shell setup, lifecycle, Luna calls, the list \
of launch points and widgets for native LVGL apps."
HOMEPAGE = "https://github.com/tuxasdeveloper/lvgl-webos"
SECTION = "webos/libs"
LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://LICENSE;md5=86d3f3a95c324c9479bd8986968f4327"

DEPENDS = "lvgl glib-2.0 luna-service2 libpbnjson wayland wayland-native webos-wayland-extensions wayland-protocols libxkbcommon"

SRC_URI = "git://github.com/tuxasdeveloper/lvgl-webos.git;protocol=https;branch=main"
SRCREV = "bae4e58f6cf16f2f1b982cb8a4d223b26aa830c6"

inherit cmake pkgconfig

EXTRA_OECMAKE += " \
    -DWEBOS_SHELL_PROTOCOL_XML=${STAGING_DATADIR}/wayland-webos/webos-shell.xml \
    -DXDG_SHELL_PROTOCOL_XML=${STAGING_DATADIR}/wayland-protocols/stable/xdg-shell/xdg-shell.xml \
"
