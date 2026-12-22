# Which home screen the image has:
#
#   WEBOS_SLIM = "true"   com.webos.app.home-lvgl, a small native app drawn with
#                         LVGL. This is the default.
#   WEBOS_SLIM = "false"  com.webos.app.home, the Enact web app.
#
# Both have the same app ID and keep their settings in the same db8 kind. Set it
# in webos-local.conf.
WEBOS_SLIM ??= "true"

# What native LVGL apps, such as com.webos.app.home-lvgl, draw with:
#
#   WEBOS_LVGL_RENDERER = "opengles"  the GPU, or software where EGL fails.
#   WEBOS_LVGL_RENDERER = "software"  the CPU; takes less memory.
#
# /etc/lvgl-webos.conf changes it on the device, also for one app.
WEBOS_LVGL_RENDERER ??= "opengles"

VIRTUAL-RUNTIME_com.webos.app.home = "${@'com.webos.app.home-lvgl' if bb.utils.to_boolean(d.getVar('WEBOS_SLIM'), False) else 'com.webos.app.home'}"

# No GTK: the webOS UI does not use it. gtk+3, librsvg and the GTK icon themes
# drop out of the build. OpenCV loses its highgui windows.
PACKAGECONFIG:remove:pn-opencv = "gtk"
# flutter-sdk needs GTK only for Linux desktop apps, not for flutter-client. The
# removal is matched before the -native suffix is added, so list both spellings.
RDEPENDS:flutter-sdk-native:remove = "atk gtk+3 pango atk-native gtk+3-native pango-native"
