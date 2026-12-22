# Slim build: leave out what only comes in through dependencies and that no
# webOS OSE feature needs, and use lighter parts. conf/distro/webos.conf
# includes it, with "gtk" and "lvglhome" on. To choose other options set
# WEBOS_SLIM in webos-local.conf; only the options listed there are on, and
# WEBOS_SLIM = "" turns all of it off.
#
#   WEBOS_SLIM = "gtk lvglhome ptest"
#
# gtk    GTK is not used by the webOS UI. gtk+3, librsvg and the GTK icon themes
#        drop out of the build. OpenCV loses its highgui windows. Cheap to
#        switch: only a few recipes, such as opencv, are rebuilt.
# ptest  No package tests. Their run-time dependencies (cmake, gcc, make, ...)
#        are otherwise built for the target although no image installs them.
#        It changes DISTRO_FEATURES, so switching it rebuilds most recipes once,
#        including Chromium.
# lvglhome  The home screen drawn with LVGL takes the place of the Enact web
#        app com.webos.app.home, under the same app ID and db8 kind.
WEBOS_SLIM ??= "gtk lvglhome"

VIRTUAL-RUNTIME_com.webos.app.home = "${@bb.utils.contains('WEBOS_SLIM', 'lvglhome', 'com.webos.app.home-lvgl', 'com.webos.app.home', d)}"

DISTRO_FEATURES:remove = "${@bb.utils.contains('WEBOS_SLIM', 'ptest', 'ptest', '', d)}"

PACKAGECONFIG:remove:pn-opencv = "${@bb.utils.contains('WEBOS_SLIM', 'gtk', 'gtk', '', d)}"
# flutter-sdk needs GTK only for Linux desktop apps, not for flutter-client. The
# removal is matched before the -native suffix is added, so list both spellings.
RDEPENDS:flutter-sdk-native:remove = "${@bb.utils.contains('WEBOS_SLIM', 'gtk', 'atk gtk+3 pango atk-native gtk+3-native pango-native', '', d)}"
