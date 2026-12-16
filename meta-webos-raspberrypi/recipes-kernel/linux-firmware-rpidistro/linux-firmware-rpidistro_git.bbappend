# Copyright (c) 2024-2025 LG Electronics, Inc.

EXTENDPRAUTO:append:rpi = "webosrpi2"

# The do_install:append that pointed the brcmfmac43455-sdio.raspberrypi,*.bin
# links at brcmfmac43455-sdio.bin is gone: that file no longer exists, so the
# links were broken and Wi-Fi failed (error -2). meta-raspberrypi's
# 0002-Default-all-RPi-43455-boards-to-standard-variant.patch now points them
# at ../cypress/cyfmac43455-sdio.bin, which does.
