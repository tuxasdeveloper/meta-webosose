# Copyright (c) 2023-2025 LG Electronics, Inc.

SUMMARY = "GStreamer Rust Plugins for webos"

inherit webos_public_repo webos_enhanced_submissions pkgconfig
require gstreamer1.0-plugins-webosrs.inc

PR = "${INC_PR}.2"

PACKAGECONFIG = "unifiedsinkbin"
PACKAGECONFIG[unifieddecodebin] = ""
PACKAGECONFIG[unifiedsinkbin] = ""

VIDEOSINK ?= "waylandsink"
PACKAGECONFIG:append = " ${VIDEOSINK}"
PACKAGECONFIG[waylandsink] = ""

VIDEOCONVERT ?= "videoconvert"
PACKAGECONFIG:append = " ${VIDEOCONVERT}"
PACKAGECONFIG[videoconvert] = ""

# cargo.bbclass also passes PACKAGECONFIG_CONFARGS to "cargo build", which has
# no --cfg option, so build the rustc options from PACKAGECONFIG instead
def webosrs_cfg_flags(d):
    return ' '.join('--cfg feature=\\"%s\\"' % f for f in (d.getVar('PACKAGECONFIG') or '').split())

RUSTFLAGS:append = " ${@webosrs_cfg_flags(d)}"
