DESCRIPTION = "Node-RED"
HOMEPAGE = "http://nodered.org"
LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://LICENSE;md5=014f1a23c3da49aa929b21a96808ab22"

inherit npm

SRC_URI = "\
    https://github.com/${BPN}/${BPN}/releases/download/${PV}/${BPN}-${PV}.zip;name=nodered \
    file://${BPN}.service \
    file://npm-shrinkwrap.json;subdir=${BPN} \
"

# npm dependencies pinned with checksums from npm-shrinkwrap.json (npm/npmsw fetchers are disabled)
require ${THISDIR}/${BPN}/npm-srcuri.inc

SRC_URI[nodered.sha256sum] = "01ab511a3dab9ece64b36cc9545b00a90486c534be252c480d76d8ea3ea629d3"

S = "${UNPACKDIR}/${BPN}"

# @node-red/registry depends on npm, whose tarball bundles its own
# dependencies. The local registry npm.bbclass builds (oe/npm_registry.py)
# leaves "bundleDependencies" out of the package metadata, so npm would try
# to download every bundled package. They already come inside the npm
# tarball, so drop them from npm's dependency lists before configuring.
python do_configure:prepend() {
    import json, os
    s = d.getVar("S")
    pkg_file = os.path.join(s, "node_modules/npm/package.json")
    with open(pkg_file) as f:
        pkg = json.load(f)
    bundled = set(pkg.get("bundleDependencies", pkg.get("bundledDependencies", [])))
    pkg["dependencies"] = {k: v for k, v in pkg.get("dependencies", {}).items() if k not in bundled}
    with open(pkg_file, "w") as f:
        json.dump(pkg, f, indent=2)

    sw_file = os.path.join(s, "npm-shrinkwrap.json")
    with open(sw_file) as f:
        sw = json.load(f)
    entry = sw["packages"]["node_modules/npm"]
    entry["dependencies"] = {k: v for k, v in entry.get("dependencies", {}).items() if k not in bundled}
    with open(sw_file, "w") as f:
        json.dump(sw, f, indent=2)
}

do_install:append() {
    # Service
    install -d ${D}${systemd_system_unitdir}/
    install -m 0644 ${UNPACKDIR}/${BPN}.service ${D}${systemd_system_unitdir}/

    # Remove hardware specific files
    rm -v ${D}/${bindir}/${BPN}-pi
    rm -rvf ${D}${nonarch_libdir}/node_modules/${BPN}/bin

    # bash completion for the bundled npm (needs bash, unused here)
    rm -v ${D}${nonarch_libdir}/node_modules/${BPN}/node_modules/npm/lib/utils/completion.sh

    # Remove tmp files
    rm -rvf ${D}${nonarch_libdir}/node_modules/${BPN}/node_modules/bcrypt/build-tmp-napi-v3
    rm -rvf ${D}${nonarch_libdir}/node_modules/${BPN}/node_modules/bcrypt/node-addon-api
}

inherit systemd

SYSTEMD_AUTO_ENABLE = "enable"
SYSTEMD_SERVICE:${PN} = "${BPN}.service"

FILES:${PN} += "\
    ${systemd_unitdir} \
"

INHIBIT_PACKAGE_DEBUG_SPLIT = "1"

# fails only with 32bit MACHINEs it seems
# http://gecko.lge.com:8000/Errors/Details/911532
# ERROR: QA Issue: node-red: ELF binary /usr/lib/node_modules/node-red/node_modules/bcrypt/lib/binding/napi-v3/bcrypt_lib.node has relocations in .text [textrel]
INSANE_SKIP:${PN} += "textrel"
