# WSL2 inherits the qemux86-64 override, and with it the emulator patch that
# reports two displays unless /sys/class/drm/card0-Virtual-2 says
# "disconnected". WSL2 has no DRM device, so bootd would start a second Home
# and bareapp on a display 1 that the WSLg compositor never creates. Both stay
# in "launching", and the Application Manager then holds back every /running
# update, so Home never sees apps open or close. Without the patch, bootd
# counts connected HDMI outputs and falls back to one display.
SRC_URI:remove:wsl2 = "file://0001-display-count-check-for-emulator.patch"
