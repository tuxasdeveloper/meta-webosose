SUMMARY = "Play webOS speaker audio on the default Windows device"
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/MIT;md5=0835ade698e0bcf8506ecda2f7b4f302"
COMPATIBLE_MACHINE = "^wsl2$"
SRC_URI = "file://webos-wsl-audio file://webos-wsl-audio.service file://Playback.cs"
S = "${UNPACKDIR}"
inherit systemd
SYSTEMD_SERVICE:${PN} = "webos-wsl-audio.service"
RDEPENDS:${PN} = "pulseaudio-server pulseaudio-misc pulseaudio-module-null-sink pulseaudio-module-palm-policy"

do_install() {
    install -Dm644 ${UNPACKDIR}/Playback.cs ${D}${datadir}/webos-wsl-audio/Playback.cs
    install -Dm755 ${UNPACKDIR}/webos-wsl-audio ${D}${bindir}/webos-wsl-audio
    install -Dm644 ${UNPACKDIR}/webos-wsl-audio.service ${D}${systemd_system_unitdir}/webos-wsl-audio.service
}
