FILESEXTRAPATHS:prepend:wsl2 := "${THISDIR}/${BPN}:"
SRC_URI:append:wsl2 = " file://0001-Fit-webOS-to-the-WSLg-window.patch"
