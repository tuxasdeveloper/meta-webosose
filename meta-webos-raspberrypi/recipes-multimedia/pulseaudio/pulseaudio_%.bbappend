EXTENDPRAUTO:append:rpi = "webosrpi1"

# Keep the output at one sample rate. When a stream at another rate arrives
# while the sink is idle, PulseAudio switches the sink to the alternate rate
# (48000). With HDMI audio from vc4 (vc4-kms-v3d) the sink then cannot be
# reopened ("Failed to set hardware parameters: Operation not permitted"),
# and video playback stalls because its audio never starts.
do_install:append:rpi() {
    sed -i 's/^; alternate-sample-rate = 48000$/alternate-sample-rate = 44100/' ${D}${sysconfdir}/pulse/daemon.conf
    grep -q '^alternate-sample-rate = 44100$' ${D}${sysconfdir}/pulse/daemon.conf || bbfatal "alternate-sample-rate not set in daemon.conf"
}
