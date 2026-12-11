# Copyright (c) 2023-2025 LG Electronics, Inc.

EXTENDPRAUTO:append:rpi = "webosrpi2"

# gst omx is used only for raspberrypi builds
# gstreamer1.0-omx was removed from meta-raspberrypi/oe-core (VideoCore OMX is obsolete)
VIRTUAL-RUNTIME_media:rpi = ""

RDEPENDS:${PN}:append:rpi = " \
    ${VIRTUAL-RUNTIME_media} \
"
