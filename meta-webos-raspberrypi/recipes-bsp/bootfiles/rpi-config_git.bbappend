# Copyright (c) 2017-2025 LG Electronics, Inc.

EXTENDPRAUTO:append:rpi = "webosrpi14"

do_deploy:append:rpi() {
    echo "dtparam=audio=on" >> ${CONFIG}
    echo >> ${CONFIG}
    echo "[pi4]" >> ${CONFIG}
    echo "max_framebuffers=2" >> ${CONFIG}
    if [ "${USE_MIC_ARRAY}" = "1" ]; then
        echo "# dtoverlay=seeed-4mic-voicecard" >> ${CONFIG}
        echo "# dtoverlay=seeed-8mic-voicecard" >> ${CONFIG}
        echo "dtparam=i2s=on" >> ${CONFIG}
    fi
}

# Display settings Raspberry Pi OS uses on the Pi 5; the [pi4] block above
# does not apply to it
do_deploy:append:raspberrypi5() {
    echo >> ${CONFIG}
    echo "[pi5]" >> ${CONFIG}
    echo "max_framebuffers=2" >> ${CONFIG}
    echo "disable_fw_kms_setup=1" >> ${CONFIG}
    echo "[all]" >> ${CONFIG}
}
