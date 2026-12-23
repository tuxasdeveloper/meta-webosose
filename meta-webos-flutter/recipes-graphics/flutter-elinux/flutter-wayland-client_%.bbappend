# Give the Wayland embedder a webOS shell backend so that Flutter apps get a
# window under luna-surfacemanager, which offers wl_shell and wl_webos_shell
# but no xdg-shell. Other compositors (WSLg, Weston) still get xdg-shell.

FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

SRC_URI += "file://0001-wayland-add-a-webOS-shell-backend.patch"

DEPENDS += "webos-wayland-extensions"

EXTRA_OECMAKE += "\
    -DENABLE_WEBOS_SHELL=ON \
    -DWEBOS_SHELL_PROTOCOL_XML=${STAGING_DATADIR}/wayland-webos/webos-shell.xml \
"

# webos_flutter_app gives apps that use the Luna bus their own copy.
SYSROOT_DIRS:append = " ${bindir}"
# It keeps its debug symbols here, so that packaging an app strips the copy and
# puts the symbols into the app's own debug package.
INHIBIT_SYSROOT_STRIP = "1"
