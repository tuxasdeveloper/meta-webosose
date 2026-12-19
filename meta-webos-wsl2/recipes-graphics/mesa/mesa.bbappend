# Chromium dlopens the unversioned names even in a production root filesystem.
# Package Mesa's existing links with their versioned targets on WSL2.
FILES:libegl-mesa:append:class-target:wsl2 = " ${libdir}/libEGL.so"
FILES:libgles2-mesa:append:class-target:wsl2 = " ${libdir}/libGLESv2.so"

INSANE_SKIP:libegl-mesa:append:class-target:wsl2 = " dev-so"
INSANE_SKIP:libgles2-mesa:append:class-target:wsl2 = " dev-so"
