# YouTube TV is in the image of the supported machines. To leave it out, set
# WEBOS_YOUTUBE_COBALT = "0".
WEBOS_YOUTUBE_COBALT ?= "1"
WEBOS_YOUTUBE_COBALT_APP = ""
WEBOS_YOUTUBE_COBALT_APP:qemux86-64 = "com.webos.app.youtube.cobalt"
WEBOS_YOUTUBE_COBALT_APP:raspberrypi5 = "com.webos.app.youtube.cobalt"

WEBOS_YOUTUBE_COBALT_DEPENDENCY = "${@bb.utils.contains('WEBOS_YOUTUBE_COBALT', '1', d.getVar('WEBOS_YOUTUBE_COBALT_APP'), '', d)}"

PACKAGE_ARCH = "${@d.getVar('MACHINE_ARCH') if d.getVar('WEBOS_YOUTUBE_COBALT_DEPENDENCY') else 'all'}"
# Refresh the value captured by packagegroup before this append was parsed.
PACKAGE_ARCH_EXPANDED = "${PACKAGE_ARCH}"
RDEPENDS:${PN}:append = "${@' ' + d.getVar('WEBOS_YOUTUBE_COBALT_DEPENDENCY') if d.getVar('WEBOS_YOUTUBE_COBALT_DEPENDENCY') else ''}"
