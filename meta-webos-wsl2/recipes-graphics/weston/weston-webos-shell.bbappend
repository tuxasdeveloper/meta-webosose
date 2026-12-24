FILESEXTRAPATHS:prepend:wsl2 := "${THISDIR}/${BPN}:"
SRC_URI:append:wsl2 = " file://weston.env"

do_install:append:wsl2() {
    install -d ${D}${sysconfdir}/surface-manager.d
    install -m 0644 ${UNPACKDIR}/weston.env ${D}${sysconfdir}/surface-manager.d/
}
