# Kept in a bbappend so that g-media-pipeline-clang, which only builds the
# player client and requires the .bb, is not affected.
FILESEXTRAPATHS:prepend := "${THISDIR}/g-media-pipeline:"
SRC_URI:append = " file://0002-player-always-give-waylandsink-a-render-rectangle.patch"
