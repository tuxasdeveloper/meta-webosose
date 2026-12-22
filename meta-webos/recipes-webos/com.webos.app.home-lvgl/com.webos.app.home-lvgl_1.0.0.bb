# Copyright (c) 2026 Tux Developer

SUMMARY = "Home screen written with LVGL"
HOMEPAGE = "https://github.com/tuxasdeveloper/com.webos.app.home-lvgl"
SECTION = "webos/apps"
LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://LICENSE;md5=86d3f3a95c324c9479bd8986968f4327"

SRC_URI = "git://github.com/tuxasdeveloper/com.webos.app.home-lvgl.git;protocol=https;branch=main"
SRCREV = "c285e4220634e59d5e8d7c8ec34a0026e83b8b5b"

inherit cmake pkgconfig python3native webos_lvgl_app

# With the slim profile's "lvglhome" this is the system's home screen: it takes
# the web app's ID, which the compositor, the application manager and the boot
# manager refer to, and its window type. Otherwise it is an ordinary app that can
# be installed next to the web app.
HOME_IS_SYSTEM = "${@bb.utils.contains('WEBOS_SLIM', 'lvglhome', '1', '0', d)}"

WEBOS_LVGL_APP_ID = "${@'com.webos.app.home' if d.getVar('HOME_IS_SYSTEM') == '1' else 'com.webos.app.home.lvgl'}"
WEBOS_LVGL_APP_TITLE = "${@'Home' if d.getVar('HOME_IS_SYSTEM') == '1' else 'Home (LVGL)'}"
# The system home is not an entry of its own launch pad.
WEBOS_LVGL_APP_VISIBLE = "${@'0' if d.getVar('HOME_IS_SYSTEM') == '1' else '1'}"
WEBOS_LVGL_APP_DEFAULT_WINDOW_TYPE = "${@'system_ui' if d.getVar('HOME_IS_SYSTEM') == '1' else ''}"
HOME_WINDOW_TYPE = "${@'_WEBOS_WINDOW_TYPE_SYSTEM_UI' if d.getVar('HOME_IS_SYSTEM') == '1' else '_WEBOS_WINDOW_TYPE_CARD'}"
WEBOS_LVGL_APP_BINARY = "home-lvgl"
WEBOS_LVGL_APP_ICON = "icon.png"
WEBOS_LVGL_APP_PERMISSIONS = "application.launcher application.operation applicationinstall.management database.operation"

# Both home screens install the same files then.
RCONFLICTS:${PN} = "${@'com.webos.app.home' if d.getVar('HOME_IS_SYSTEM') == '1' else ''}"

EXTRA_OECMAKE += " \
    -DAPP_DIR=${WEBOS_LVGL_APP_DIR} \
    -DHOME_APP_ID=${WEBOS_LVGL_APP_ID} \
    -DHOME_WINDOW_TYPE=${HOME_WINDOW_TYPE} \
"
