# Copyright (c) 2017-2025 LG Electronics, Inc.

SUMMARY = "General Settings application"
AUTHOR = "VINH VAN LE <vinh5.le@lge.com>"
SECTION = "webos/apps"
LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = " \
    file://LICENSE;md5=86d3f3a95c324c9479bd8986968f4327 \
    file://oss-pkg-info.yaml;md5=82c76ba3ea1ed22d2b1b41add2fbdc19 \
"

WEBOS_VERSION = "1.1.0-40_d920fabdeef2ee9c4b262315fee93548c4e14692"
PR = "r8"

inherit npm
inherit webos_component
inherit webos_enhanced_submissions
inherit webos_enactjs_app
inherit webos_public_repo

# Taken from a fork that adds Sound and System tabs and the package.json fix
# on top of upstream 1.1.0-37
WEBOSOSE_GIT_REPO = "git://github.com/tuxasdeveloper"
SRC_URI = "${WEBOSOSE_GIT_REPO_COMPLETE}"

# npm dependencies pinned with checksums from npm-shrinkwrap.json (npm/npmsw fetchers are disabled)
require ${THISDIR}/${BPN}/npm-srcuri.inc

WEBOS_ENACTJS_APP_ID = "com.palm.app.settings"

EXTRA_OENPM = "${WEBOS_NPM_INSTALL_FLAGS} ${@oe.utils.conditional('WEBOS_ENACTJS_PACK_OVERRIDE', '', '--only=production', '', d)}"

do_configure[prefuncs] += "npm_do_configure"
do_compile[prefuncs] += "npm_do_compile"
do_npm_install_postprocess:prepend() {
    cp -rf ${NPM_BUILD}/lib/node_modules/com.palm.app.settings/node_modules ${S}
}
do_npm_install[noexec] = "1"
