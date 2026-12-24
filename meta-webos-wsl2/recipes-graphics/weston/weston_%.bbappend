FILESEXTRAPATHS:prepend:wsl2 := "${THISDIR}/${BPN}:"
SRC_URI:append:wsl2 = " file://0001-backend-wayland-fit-the-picture-to-the-window.patch"

# Weston runs as a window on the WSLg desktop.
PACKAGECONFIG:append:wsl2 = " wayland"
