# Copyright (c) 2026 Tux Developer
#
# SPDX-License-Identifier: Apache-2.0

SUMMARY = "Media Gallery app written with Flutter"
DESCRIPTION = "Shows the images, videos and audio files that the media indexer \
finds, by folder, and opens them in the viewer apps. It has the app id of the \
QML app com.webos.app.mediagallery and takes its place without Qt."
SECTION = "webos/apps"
LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/Apache-2.0;md5=89aea4e17d99a7cacdbeed46a0096b10"
PV = "2.0.0"

SRC_URI = "\
    file://webos-media-gallery \
    file://icon.png \
"
S = "${UNPACKDIR}/webos-media-gallery"

PUBSPEC_APPNAME = "webos_media_gallery"
PUBSPEC_IGNORE_LOCKFILE = "1"
FLUTTER_APPLICATION_INSTALL_SUFFIX = "${PN}"

WEBOS_FLUTTER_APP_ID = "com.webos.app.mediagallery"
WEBOS_FLUTTER_APP_TITLE = "Media Gallery"
WEBOS_FLUTTER_APP_ICON = "icon.png"
WEBOS_FLUTTER_APP_PERMISSIONS = "application.launcher mediaindexer.operation"

inherit flutter-app webos_flutter_app

# The media indexer and the viewers it opens.
RRECOMMENDS:${PN} += "com.webos.service.mediaindexer com.webos.app.imageviewer com.webos.app.videoplayer com.webos.app.audioplayer"

RPROVIDES:${PN} = "com.webos.app.mediagallery"
RREPLACES:${PN} = "com.webos.app.mediagallery"
RCONFLICTS:${PN} = "com.webos.app.mediagallery"

do_compile[network] = "1"
