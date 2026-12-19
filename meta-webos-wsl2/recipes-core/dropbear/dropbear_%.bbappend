FILESEXTRAPATHS:prepend:wsl2 := "${THISDIR}/${BPN}:"

SRC_URI:append:wsl2 = " file://60-wsl-ssh.conf"

install_units:append:wsl2() {
    install -d ${D}${systemd_system_unitdir}/dropbear.service.d
    install -m 0644 ${UNPACKDIR}/60-wsl-ssh.conf ${D}${systemd_system_unitdir}/dropbear.service.d/
}
