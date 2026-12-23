# Copyright (c) 2026 Tux Developer
#
# SPDX-License-Identifier: Apache-2.0

SUMMARY = "Audio Player application"
DESCRIPTION = "Lists the audio files on each storage device and plays them. It \
is the counterpart of com.webos.app.videoplayer, with the same framework and \
the same kind of launch parameters."
SECTION = "webos/apps"
LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://LICENSE;md5=86d3f3a95c324c9479bd8986968f4327"
PV = "1.0.0"

inherit npm
inherit webos_enactjs_app

SRC_URI = "file://audioplayer"
S = "${UNPACKDIR}/audioplayer"

# npm dependencies pinned with checksums from npm-shrinkwrap.json (npm/npmsw fetchers are disabled)
require ${THISDIR}/${BPN}/npm-srcuri.inc

WEBOS_ENACTJS_APP_ID = "com.webos.app.audioplayer"

EXTRA_OENPM = "${WEBOS_NPM_INSTALL_FLAGS} --only=production"

do_configure[prefuncs] += "npm_do_configure"
do_compile[prefuncs] += "npm_do_compile"
do_npm_install_postprocess:prepend() {
    cp -rf ${NPM_BUILD}/lib/node_modules/com.webos.app.audioplayer/node_modules ${S}
}
do_npm_install[noexec] = "1"

RRECOMMENDS:${PN} += "com.webos.service.mediaindexer"
