SUMMARY = "On-screen keyboard for webOS, drawn with LVGL"
DESCRIPTION = "Takes the place of maliit-framework-webos and imemanager, without Qt"
HOMEPAGE = "https://github.com/tuxasdeveloper/webos-keyboard"
SECTION = "webos/base"
LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = " \
    file://LICENSE;md5=3b83ef96387f14655fc854ddc3c6bd57 \
    file://NOTICE;md5=d67cff9ec7491b572971874e5c578c90 \
"

DEPENDS = " \
    fontconfig \
    freetype \
    glib-2.0 \
    harfbuzz \
    libpbnjson \
    libxkbcommon \
    luna-service2 \
    lvgl \
    wayland \
    webos-wayland-extensions \
"

PV = "0.1.0+git"
SRCREV = "2976584aa137fb2b65b8ca740e7c8d22e5c5d2ab"

SRC_URI = "git://github.com/tuxasdeveloper/webos-keyboard.git;protocol=https;branch=main"

inherit cmake pkgconfig
inherit webos_filesystem_paths
inherit systemd

# lsm-ready.service starts the units, when the compositor is ready.
SYSTEMD_SERVICE:${PN} = "maliit-server.service maliit-server@.service"
SYSTEMD_AUTO_ENABLE = "disable"

FILES:${PN} += " \
    ${datadir}/luna-service2 \
    ${systemd_system_unitdir} \
"

RDEPENDS:${PN} += "xkeyboard-config"

# Both own the Luna name com.webos.service.ime and the same units
RCONFLICTS:${PN} = "imemanager maliit-framework-webos"
