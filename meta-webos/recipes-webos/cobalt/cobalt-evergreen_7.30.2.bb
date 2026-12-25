SUMMARY = "Cobalt Evergreen QA core and resources for Starboard 18"
HOMEPAGE = "https://github.com/youtube/cobalt/releases/tag/27.lts.30"
# The binary bundle contains no license inventory, and it is the QA build of the
# core. Images that include it are for development. Review its redistribution
# terms before shipping one.
LICENSE = "CLOSED"

COMPATIBLE_MACHINE = "^(qemux86-64|raspberrypi5)$"
COMPATIBLE_HOST = "^(x86_64|aarch64).*-linux$"

COBALT_EVERGREEN_ARCH = "${@{'x86_64': 'x64', 'aarch64': 'arm64'}.get(d.getVar('TARGET_ARCH'), 'unsupported')}"
COBALT_EVERGREEN_RELEASE_URI ?= "https://github.com/youtube/cobalt/releases/download/27.lts.30"
COBALT_EVERGREEN_CRX = "cobalt_evergreen_${PV}_${COBALT_EVERGREEN_ARCH}_sbversion-18_qa.crx"
SRC_URI = "${COBALT_EVERGREEN_RELEASE_URI}/${COBALT_EVERGREEN_CRX};name=${COBALT_EVERGREEN_ARCH};unpack=0"
SRC_URI[x64.sha256sum] = "a08e5e99d994fe41ba35211ab624d62a127e06f9ce644eaf6d88257112e6371d"
SRC_URI[arm64.sha256sum] = "0bc0e61442b42fa18f10ecb463035c2808cb8ea81a1be6d6dccf60aa763e2dd7"

S = "${UNPACKDIR}"
COBALT_EVERGREEN_DIR = "${prefix}/lib/cobalt/app/cobalt"

# The Evergreen loader maps this binary using its own ELF loader. Keep the
# exact library from the release archive.
INHIBIT_PACKAGE_STRIP = "1"
INHIBIT_PACKAGE_DEBUG_SPLIT = "1"

do_configure[noexec] = "1"
do_compile[noexec] = "1"

python do_install() {
    import json
    import os
    import zipfile

    source = os.path.join(d.getVar("UNPACKDIR"), d.getVar("COBALT_EVERGREEN_CRX"))
    destination = d.getVar("D") + d.getVar("COBALT_EVERGREEN_DIR")

    # CRX has a leading header followed by a ZIP archive. BitBake verifies
    # the checksum of the entire CRX before the payload is extracted.
    with zipfile.ZipFile(source) as archive:
        if json.loads(archive.read("manifest.json"))["version"] != d.getVar("PV"):
            bb.fatal("Cobalt Evergreen manifest does not match the recipe version")
        required = {"lib/libcobalt.so", "content/cobalt_shell.pak", "content/icudtl.dat"}
        if not required.issubset(archive.namelist()):
            bb.fatal("Cobalt Evergreen archive is missing its core or required resources")
        archive.extractall(destination)
}

FILES:${PN} = "${COBALT_EVERGREEN_DIR}"
