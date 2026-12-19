EXTENDPRAUTO:append:rpi = "webosrpi1"

FILESEXTRAPATHS:prepend := "${THISDIR}/${BPN}:"

SRC_URI:append:rpi = " file://rpi.env"

do_install:append:rpi() {
    cat ${UNPACKDIR}/rpi.env >> ${D}${sysconfdir}/surface-manager.d/product.env
}
