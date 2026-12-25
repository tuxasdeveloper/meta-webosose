SUMMARY = "webOS shell for Weston"
DESCRIPTION = "Lets Weston take the place of luna-surfacemanager, the Qt compositor of webOS OSE"
HOMEPAGE = "https://github.com/tuxasdeveloper/weston-webos-shell"
SECTION = "webos/base"
LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = " \
    file://LICENSE;md5=3b83ef96387f14655fc854ddc3c6bd57 \
    file://NOTICE;md5=3c60dc3d838a5260cbecce1ee4acf7bd \
"

DEPENDS = " \
    glib-2.0 \
    jpeg \
    libdrm \
    libpbnjson \
    libpng \
    luna-service2 \
    wayland \
    wayland-native \
    webos-wayland-extensions \
    weston \
"

PV = "0.1.0+git"
SRCREV_FORMAT = "shell"
SRCREV_shell = "652a76b3203c331c8bea512896e6368540ec1e53"
# The commit of the tag that luna-surfacemanager.bb builds
SRCREV_lsm = "b2fef6f73232244f6f13102aa66d2d3f5942835e"

# luna-surfacemanager is only here for its cursor theme, which is Apache-2.0 too.
SRC_URI = " \
    git://github.com/tuxasdeveloper/weston-webos-shell.git;protocol=https;branch=main;name=shell \
    git://github.com/webosose/luna-surfacemanager.git;protocol=https;nobranch=1;name=lsm;subpath=base/cursors/webos/xcursor/xcursor_outputs;destsuffix=cursors \
    file://com.webos.surfacemanager.api.json \
    file://com.webos.surfacemanager.groups.json \
    file://com.webos.surfacemanager.perm.json \
    file://weston-webos-shell.manifest.json \
"

inherit meson pkgconfig features_check
inherit webos_filesystem_paths
inherit webos_systemd

REQUIRED_DISTRO_FEATURES = "wayland opengl"

# The units keep the names that the rest of webOS starts and waits for. Apart
# from surface-manager-daemon.service they are those of luna-surfacemanager.
# The folder of this recipe has to come first, as both have that file.
FILESEXTRAPATHS:prepend := "${THISDIR}/${BPN}:${META_WEBOS_LAYER}/dynamic-layers/qt6-layer/recipes-webos/luna-surfacemanager/luna-surfacemanager:"
WEBOS_SYSTEMD_SERVICE = "lsm-ready.path lsm-ready.service lsm-ready.target surface-manager.service surface-manager-daemon.service"

# Warnings of a newer compiler must not break the image build
EXTRA_OEMESON = "-Dluna=enabled -Dwerror=false"

do_install:append() {
    install -d ${D}${webos_sysbus_apipermissionsdir} ${D}${webos_sysbus_groupsdir} \
        ${D}${webos_sysbus_permissionsdir} ${D}${webos_sysbus_manifestsdir}
    install -m 0644 ${UNPACKDIR}/com.webos.surfacemanager.api.json ${D}${webos_sysbus_apipermissionsdir}
    install -m 0644 ${UNPACKDIR}/com.webos.surfacemanager.groups.json ${D}${webos_sysbus_groupsdir}
    install -m 0644 ${UNPACKDIR}/com.webos.surfacemanager.perm.json ${D}${webos_sysbus_permissionsdir}
    install -m 0644 ${UNPACKDIR}/weston-webos-shell.manifest.json ${D}${webos_sysbus_manifestsdir}

    install -d ${D}${datadir}/icons/webos/cursors
    install -m 0644 ${UNPACKDIR}/cursors/* ${D}${datadir}/icons/webos/cursors
}

FILES:${PN} += " \
    ${datadir}/icons/webos \
    ${datadir}/luna-service2 \
    ${libdir}/weston/webos-shell.so \
"

RDEPENDS:${PN} += "weston"

# Both own the Luna name com.webos.surfacemanager and the same units
RCONFLICTS:${PN} = "auto-luna-surface-manager luna-surfacemanager luna-surfacemanager-base luna-surfacemanager-conf"
