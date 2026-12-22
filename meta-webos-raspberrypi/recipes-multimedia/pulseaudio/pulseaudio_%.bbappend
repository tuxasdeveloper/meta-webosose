# webosrpi1 pinned alternate-sample-rate to 44100 to avoid "Failed to set
# hardware parameters" on vc4 HDMI. The cause was the sink opening the
# IEC958-only device as hw:, fixed in meta-webos by
# 0002-palm-policy-play-to-IEC958-only-devices-through-ALSA.patch, so the
# stock daemon.conf is used again. The suffix stays, bumped, so the packages
# upgrade over the webosrpi1 ones.
EXTENDPRAUTO:append:rpi = "webosrpi2"
