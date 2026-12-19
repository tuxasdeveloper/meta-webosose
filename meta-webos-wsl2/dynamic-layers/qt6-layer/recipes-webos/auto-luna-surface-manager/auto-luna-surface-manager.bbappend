EXTENDPRAUTO:append:wsl2 = "weboswsl2-2"

FILESEXTRAPATHS:prepend:wsl2 := "${THISDIR}/${BPN}:"

SRC_URI:append:wsl2 = " file://wsl2.env"

# Appended after qemu.env (qemuall), so these settings win
do_install:append:wsl2() {
    cat ${UNPACKDIR}/wsl2.env >> ${D}${sysconfdir}/surface-manager.d/product.env

    # Home is an overlay. Paint a background behind it in the WSLg window.
    views="${D}${libdir}/qml/WebOSCompositor/AutoRSE/WebOSCompositor/views/WebOSAutoViewsRoot.qml"
    sed -i '/^    focus: true$/a\    Rectangle { anchors.fill: parent; color: "black"; z: -1 }' "$views"
}

# The Qt Wayland client plugins that wsl2.env points the compositor at
RDEPENDS:${PN}:append:wsl2 = " qtwayland-wsl2-plugins"
