# Copyright (c) 2026 Tux Developer

SUMMARY = "Light and Versatile Graphics Library"
DESCRIPTION = "LVGL is an OSS graphics library to create embedded GUIs."
HOMEPAGE = "https://lvgl.io/"

# meta-oe has 9.4.0. 9.6 brings the OpenGL ES renderer that lvgl-webos draws
# with, on an EGL context of its own window.
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://LICENCE.txt;md5=4570b6241b4fced1d1d18eb691a0e083"

SRC_URI = "git://github.com/lvgl/lvgl;protocol=https;branch=release/v9.6;tag=v9.6.1"
SRCREV = "a57f5f6880774798fed780267f0c7f7ed28e4973"

# The Wayland driver that webos.cfg turns on for LVGL's EGL code.
DEPENDS = "wayland wayland-native wayland-protocols libxkbcommon"

inherit cmake pkgconfig

EXTRA_OECMAKE += "-DBUILD_SHARED_LIBS=ON"

# The Kconfig setup of meta-oe; its defconfig is in lvgl/ next to webos.cfg.
require recipes-graphics/lvgl/lv-conf.inc

# The Wayland driver finds xdg-shell.xml under $SYSROOT/usr/share/wayland-protocols.
do_configure:prepend() {
    export SYSROOT="${STAGING_DIR_HOST}"
}
