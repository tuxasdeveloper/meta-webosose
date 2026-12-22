# Copyright (c) 2026 Tux Developer

SUMMARY = "LVGL application support for webOS"
DESCRIPTION = "Window and webOS shell setup, lifecycle, Luna calls, the list \
of launch points and widgets for native LVGL apps."
SECTION = "webos/libs"
LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/Apache-2.0;md5=89aea4e17d99a7cacdbeed46a0096b10"

DEPENDS = "lvgl glib-2.0 luna-service2 libpbnjson wayland wayland-native webos-wayland-extensions wayland-protocols libxkbcommon"

SRC_URI = " \
    file://CMakeLists.txt \
    file://default-icon.png \
    file://lvgl-webos.pc.in \
    file://include \
    file://src \
"

S = "${UNPACKDIR}"

inherit cmake pkgconfig

EXTRA_OECMAKE += " \
    -DWEBOS_SHELL_PROTOCOL_XML=${STAGING_DATADIR}/wayland-webos/webos-shell.xml \
    -DXDG_SHELL_PROTOCOL_XML=${STAGING_DATADIR}/wayland-protocols/stable/xdg-shell/xdg-shell.xml \
"
