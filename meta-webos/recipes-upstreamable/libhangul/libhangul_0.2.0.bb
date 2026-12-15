# Copyright (c) 2016-2025 LG Electronics, Inc.

SUMMARY = "Hangul input method library"
AUTHOR = "Pugalendhi Ganesan <pugalendhi.ganesan@lge.com>"
HOMEPAGE = "https://github.com/libhangul/libhangul"
SECTION = "libs"
LICENSE = "LGPL-2.1-only"
LIC_FILES_CHKSUM = "file://COPYING;md5=a6f89e2100d9b6cdffcea4f398e37343"

inherit gettext
inherit autotools
inherit pkgconfig

SRCREV = "41c702f5d3581325b646ef6249f1f641b0427ae0"
PV = "0.2.0"

EXTRA_OECONF += "--libdir=${libdir}/maliit/plugins"

SRC_URI = "git://github.com/libhangul/libhangul.git;branch=main;protocol=https \
    file://0001-Fix-build-error-required-file-ABOUT-NLS-not-found.patch \
"

FILES:${PN} += "${libdir}/maliit/plugins/*"
FILES:${PN}-staticdev += "${libdir}/maliit/plugins/*.a"

# imemanager loads libhangul.so file dynamically
# from maliit/plugins path, since it is using unversioned symlinks
# any change in libhangul will not affect imemanager
INSANE_SKIP:${PN} = "dev-so"
