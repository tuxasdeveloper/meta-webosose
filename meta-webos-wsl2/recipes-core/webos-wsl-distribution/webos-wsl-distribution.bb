SUMMARY = "WSL distribution settings for webOS OSE: name, Start menu icon and Windows Terminal profile"
DESCRIPTION = "Installs /etc/wsl-distribution.conf, which wsl --install --from-file \
reads to name the distribution webOS, create a Start menu shortcut with the \
webOS OSE icon and add a Windows Terminal profile."
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/MIT;md5=0835ade698e0bcf8506ecda2f7b4f302"

COMPATIBLE_MACHINE = "^wsl2$"

SRC_URI = " \
    file://wsl-distribution.conf \
    file://webosose.ico \
    file://terminal-profile.json \
    file://setup-webos-wsl.ps1 \
"
S = "${UNPACKDIR}"

inherit deploy

# The settings are for the wsl2 machine only.
PACKAGE_ARCH = "${MACHINE_ARCH}"

# WSL mounts its GPU libraries under /usr/lib/wsl/lib and /usr/lib/wsl/drivers
# only; files next to them stay visible.
WSL_DIR = "${prefix}/lib/wsl"

do_install() {
    install -d ${D}${sysconfdir} ${D}${WSL_DIR}
    install -m 0644 ${S}/wsl-distribution.conf ${D}${sysconfdir}/wsl-distribution.conf
    install -m 0644 ${S}/webosose.ico ${D}${WSL_DIR}/webosose.ico
    install -m 0644 ${S}/terminal-profile.json ${D}${WSL_DIR}/terminal-profile.json
}

# The Windows setup script goes next to the image tarball.
do_deploy() {
    install -m 0644 ${S}/setup-webos-wsl.ps1 ${DEPLOYDIR}/setup-webos-wsl.ps1
}
addtask deploy after do_install before do_build

FILES:${PN} = "${sysconfdir}/wsl-distribution.conf ${WSL_DIR}"
