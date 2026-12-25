# Kept in a bbappend so that g-media-pipeline-clang, which only builds the
# player client and requires the .bb, is not affected.
FILESEXTRAPATHS:prepend := "${THISDIR}/g-media-pipeline:"
SRC_URI:append = " file://0002-player-always-give-waylandsink-a-render-rectangle.patch \
    file://0003-player-add-opus-to-the-buffer-player.patch \
    file://0004-player-set-the-vp8-and-vp9-caps-on-the-source.patch \
    file://0005-player-convert-video-on-raspberrypi5.patch \
    file://0006-player-change-the-rate-with-a-segment.patch \
    file://0007-player-decode-vp8-and-vp9-on-qemux86.patch \
    file://0008-player-keep-the-caps-of-a-raw-aac-stream.patch \
"

# Opus streams decode with opusdec (gst-plugins-base, opus option).
RDEPENDS:${PN} += "gstreamer1.0-plugins-base-opus"
# scaletempo keeps the pitch when the play rate changes.
RDEPENDS:${PN} += "gstreamer1.0-plugins-good-audiofx"
