EXTENDPRAUTO:append:raspberrypi5 = "webosrpi1"

FILESEXTRAPATHS:prepend := "${THISDIR}/${BPN}:"

SRC_URI:append:raspberrypi5 = " file://raspberrypi5.env"

do_install:append:raspberrypi5() {
    cat ${UNPACKDIR}/raspberrypi5.env >> ${D}${sysconfdir}/surface-manager.d/product.env
}
