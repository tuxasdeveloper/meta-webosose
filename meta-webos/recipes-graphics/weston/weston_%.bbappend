# Weston is only the base for the webOS shell (weston-webos-shell) here: no
# desktop shells, no example clients, no nested or X11 backends.
PACKAGECONFIG = "kms egl image-jpeg"
EXTRA_OEMESON += "-Dtools=debug"

# PAM is for the login session that weston-init opens. On webOS,
# surface-manager-daemon.service starts Weston directly as root.
REQUIRED_DISTRO_FEATURES:remove = "pam"
RRECOMMENDS:${PN}:remove = "weston-init liberation-fonts"
