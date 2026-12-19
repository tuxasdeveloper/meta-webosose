FILESEXTRAPATHS:prepend:wsl2 := "${THISDIR}/${BPN}:"

SRC_URI:append:wsl2 = " file://0001-Allow-webOS-shell-surfaces-to-submit-the-first-frame.patch"
