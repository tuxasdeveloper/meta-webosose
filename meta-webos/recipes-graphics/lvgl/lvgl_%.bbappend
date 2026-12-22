# LVGL as a shared library for webOS apps: the OpenGL ES renderer, which
# lvgl-webos puts on its own window for luna-surfacemanager, PNG app icons read
# from the file system, and the C library allocator.

FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

# After the fragments of meta-oe, so that these settings win.
SRC_URI += "file://webos.cfg"

PACKAGECONFIG = ""

# The demos, examples and ThorVG are built by default and no app needs them.
EXTRA_OECMAKE += " \
    -DCONFIG_LV_BUILD_DEMOS=OFF \
    -DCONFIG_LV_BUILD_EXAMPLES=OFF \
    -DCONFIG_LV_USE_THORVG_INTERNAL=OFF \
"
