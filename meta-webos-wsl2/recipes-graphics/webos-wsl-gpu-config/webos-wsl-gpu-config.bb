SUMMARY = "Native Mesa D3D12 configuration for webOS on WSL2"
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/MIT;md5=0835ade698e0bcf8506ecda2f7b4f302"

COMPATIBLE_MACHINE = "^wsl2$"

SRC_URI = "file://d3d12.env file://50-wsl-d3d12.conf"
S = "${UNPACKDIR}"

CONFFILES:${PN} = "${sysconfdir}/webos-wsl-d3d12.env"

RDEPENDS:${PN} = "libedit"

do_install() {
    install -d ${D}${sysconfdir} ${D}${libdir}/webos-wsl-gpu
    sed 's|@LIBDIR@|${libdir}|g' ${UNPACKDIR}/d3d12.env \
        > ${D}${sysconfdir}/webos-wsl-d3d12.env

    # Intel's WSL shader compiler uses the libedit.so.2 name. Expose the
    # Yocto libedit only on the two graphics services' library search path.
    ln -s ../libedit.so.0 ${D}${libdir}/webos-wsl-gpu/libedit.so.2

    for service in surface-manager-daemon webapp-mgr; do
        directory=${D}${systemd_system_unitdir}/$service.service.d
        install -d "$directory"
        sed 's|@SYSCONFDIR@|${sysconfdir}|g' ${UNPACKDIR}/50-wsl-d3d12.conf \
            > "$directory/50-wsl-d3d12.conf"
    done
}

FILES:${PN} += " ${libdir}/webos-wsl-gpu ${systemd_system_unitdir}/*.service.d/50-wsl-d3d12.conf"
