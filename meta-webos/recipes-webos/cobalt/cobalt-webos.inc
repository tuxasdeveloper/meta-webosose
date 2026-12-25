# The webOS port of Cobalt: platform code, build registration and app files
HOMEPAGE = "https://github.com/tuxasdeveloper/cobalt-webos"
COBALT_WEBOS_DIR = "${UNPACKDIR}/cobalt-webos"
SRCREV_cobalt-webos = "c02dbdbc998392dd1a52320901059472b79d2e6b"
SRCREV_FORMAT = "cobalt-webos"
SRC_URI += "git://github.com/tuxasdeveloper/cobalt-webos.git;protocol=https;branch=main;name=cobalt-webos;destsuffix=cobalt-webos"
LIC_FILES_CHKSUM += "file://${COBALT_WEBOS_DIR}/LICENSE;md5=3b83ef96387f14655fc854ddc3c6bd57"
