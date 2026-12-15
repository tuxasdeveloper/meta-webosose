# Copyright (c) 2016-2025 LG Electronics, Inc.

SUMMARY = "Proxy daemon"
AUTHOR = "Sungmok Shin <sungmok.shin@lge.com>"
SECTION = "console/utils"
LICENSE = "GPL-2.0-only"
LIC_FILES_CHKSUM = "file://COPYING;md5=12f884d2ae1ff87c09e5b7ccc2c4ca7e"

DEPENDS = "dbus glib-2.0"

SRC_URI = "${KERNELORG_MIRROR}/linux/network/connman/${BP}.tar.xz"

inherit webos_systemd
WEBOS_SYSTEMD_SERVICE = "pacrunner.service"

SRC_URI[sha256sum] = "d9778423e7ad20cea14232dfec97bb92213ab7e05c6aef817eb6d97a9437e7c5"

inherit autotools pkgconfig

do_install:append() {
    install -d ${D}${sysconfdir}/init
#    install -v -m 644 ${WORKDIR}/pacrunner.conf ${D}${sysconfdir}/init
}

FILES:${PN} = "${datadir}/dbus-1/system-services/* ${sbindir}/* ${sysconfdir} ${sysconfdir}"
