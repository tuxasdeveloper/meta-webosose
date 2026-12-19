EXTENDPRAUTO:append:rpi = "webosrpi1"

FILESEXTRAPATHS:prepend := "${THISDIR}/${BPN}:"

# audiod finds sound cards by their ALSA name. The stock list only knows
# the names the firmware audio driver uses (b1, b2, Headphones). With the
# full KMS driver (vc4-kms-v3d, used on raspberrypi5) HDMI audio comes from
# vc4 instead and its cards are named vc4hdmi0 and vc4hdmi1 (vc4hdmi on
# boards with one HDMI port), so map those to the same outputs.
SRC_URI:append:rpi = " file://audiod_internal_device_loading.json"

do_install:append:rpi() {
    install -m 0644 ${UNPACKDIR}/audiod_internal_device_loading.json \
        ${D}${webos_sysconfdir}/audiod/audiod_internal_device_loading.json
}

# webOS drives a single display on raspberrypi5, but the stock routing puts
# pcm_output1 (the HDMI1 port) on display2, so a monitor on HDMI1 got no
# sound. Route it to display1 as well, one step below HDMI0, so the sound
# follows whichever port the monitor is plugged into.
do_install:append:raspberrypi5() {
    sed -i '/"soundOutput":"pcm_output1"/,/"priority"/{
        s/"display":"display2"/"display":"display1"/
        s/"priority":4/"priority":5/
    }' ${D}${webos_sysconfdir}/audiod/audiod_device_routing_config.json
    grep -A8 '"soundOutput":"pcm_output1"' ${D}${webos_sysconfdir}/audiod/audiod_device_routing_config.json \
        | grep -q '"display":"display1"' || bbfatal "pcm_output1 routing not changed"
}
