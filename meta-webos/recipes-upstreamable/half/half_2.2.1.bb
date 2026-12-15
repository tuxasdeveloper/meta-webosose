SUMMARY = "C++ library for half precision floating point arithmetics"
DESCRIPTION = "half is a C++ header-only library to provide an IEEE-754 conformant \
half-precision floating point type along with corresponding arithmetic operators, \
type conversions and common mathematical functions."

LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://LICENSE.txt;md5=a753987548173dc4468b7b6c26858ce4"

SRC_URI = "https://sourceforge.net/projects/half/files/half/${PV}/${BP}.zip"
SRC_URI[sha256sum] = "76ddbf406e9d9b772ec73af2bf925b38b290b4390cc4064720a08d4b4bca0aa9"

S = "${UNPACKDIR}"

do_install () {
    install -d ${D}${includedir}
    cp -r ${S}/include/* ${D}${includedir}
}

ALLOW_EMPTY:${PN} = "1"

