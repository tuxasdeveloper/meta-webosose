EXTENDPRAUTO:append:class-target:wsl2 = "weboswsl2-1"

# WSL2: the webOS compositor runs as a window on the WSLg desktop, so it needs
# the stock Qt Wayland client plugins. meta-webos deletes them, because the
# webOS platform plugin uses the same "wayland"/"wayland-egl" keys. Keep them
# in a separate folder that only the compositor uses (QT_PLUGIN_PATH and
# QT_QPA_PLATFORM_PLUGIN_PATH in its product.env). WSLg needs xdg-shell.
PACKAGECONFIG:append:class-target:wsl2 = " client-xdg-shell"

do_install:append:class-target:wsl2() {
    rm -rf ${WORKDIR}/wsl2-install
    DESTDIR=${WORKDIR}/wsl2-install cmake --install ${B}
    install -d ${D}${libdir}/plugins-wsl2
    for dir in platforms wayland-decoration-client wayland-graphics-integration-client wayland-shell-integration; do
        cp -R --no-dereference --preserve=mode,links \
            ${WORKDIR}/wsl2-install${QT6_INSTALL_PLUGINSDIR}/$dir ${D}${libdir}/plugins-wsl2/
    done
    rm -rf ${WORKDIR}/wsl2-install
}

PACKAGES:prepend:class-target:wsl2 = "${PN}-wsl2-plugins "
FILES:${PN}-wsl2-plugins = "${libdir}/plugins-wsl2"
