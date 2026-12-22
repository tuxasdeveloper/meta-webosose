# Copyright (c) 2022-2025 LG Electronics, Inc.

AUTHOR = "Sushovan G <sushovan.g@lge.com>"

LIC_FILES_CHKSUM += "${LIC_FILES_CHKSUM_OSS_PKG_INFO}"
# License checksum for pulseaudio and kissfft (oss-pkg-info.yaml comes from pulseaudio-webos)
LIC_FILES_CHKSUM_OSS_PKG_INFO = "file://oss-pkg-info.yaml;md5=aad9c121c4d20efb9738300768a550c5"

# This is blacklisted because of the license
DEPENDS:remove = "libatomic-ops"

DEPENDS += "pmloglib tensorflow-lite flatbuffers webrtc-audio-processing-1 libpbnjson"

# webOS's PulseAudio (pulseaudio-webos) is a fork of PulseAudio 15.0. Build
# upstream 17.0 with the webOS changes on top: the patch carries the changes
# to upstream files, and the files that exist only in pulseaudio-webos are
# copied from a checkout of it (listed in webos-only-files.txt).
# pulseaudio-webos 15.0-60
PULSEAUDIO_WEBOS_REV = "81ec280919531a3a1bd4657b4d474ee826485ec7"
EXTENDPRAUTO:append = "webos2"

FILESEXTRAPATHS:prepend := "${THISDIR}/${BPN}:"
# 0002 patches module-palm-policy.c, one of the files copied in by
# do_unpack:append below; do_patch runs after that.
SRC_URI = "http://www.freedesktop.org/software/pulseaudio/releases/${BP}.tar.xz \
    git://github.com/webosose/pulseaudio-webos.git;protocol=https;branch=master;name=webos;destsuffix=pulseaudio-webos \
    file://webos-only-files.txt \
    file://0001-webOS-changes-for-PulseAudio-17.0.patch \
    file://0002-palm-policy-play-to-IEC958-only-devices-through-ALSA.patch \
"
SRCREV_webos = "${PULSEAUDIO_WEBOS_REV}"
SRCREV_FORMAT = "webos"

python do_unpack:append() {
    import shutil
    unpackdir = d.getVar("UNPACKDIR")
    src = os.path.join(unpackdir, "pulseaudio-webos")
    s = d.getVar("S")
    with open(os.path.join(unpackdir, "webos-only-files.txt")) as f:
        for name in f.read().split():
            dest = os.path.join(s, name)
            if os.path.exists(dest):
                bb.fatal("%s already exists in PulseAudio %s" % (name, d.getVar("PV")))
            bb.utils.mkdirhier(os.path.dirname(dest))
            shutil.copy2(os.path.join(src, name), dest, follow_symlinks=False)
}

inherit webos_systemd
WEBOS_SYSTEMD_SERVICE = "pulseaudio.service"

EXTRA_OECONF += " \
    --with-access-group=root \
    --disable-samplerate \
"

PACKAGECONFIG[palm-resampler] = "-Dpalm-resampler=true,-Dpalm-resampler=false,"
PACKAGECONFIG[rpi] = "-Drpi=true,-Drpi=false,"

# Compared to oe-core default, remove gsettings, add palm-resampler and add ofono even without 3g in DISTRO_FEATURES
PACKAGECONFIG ??= "${@bb.utils.contains('DISTRO_FEATURES', 'bluetooth', 'bluez5', '', d)} \
    ${@bb.utils.contains('DISTRO_FEATURES', 'zeroconf', 'avahi', '', d)} \
    ${@bb.utils.contains('DISTRO_FEATURES', '3g', 'ofono', '', d)} \
    ${@bb.utils.filter('DISTRO_FEATURES', 'ipv6 systemd x11', d)} \
    dbus \
    palm-resampler \
    ofono \
"

PACKAGECONFIG:append:rpi = " rpi"

do_install:prepend() {
    install -v -m 0644 ${S}/volatiles.04_pulse ${UNPACKDIR}/volatiles.04_pulse
}

do_install:append() {
    install -v -m 644 ${S}/src/modules/module-palm-policy-default.h ${D}${includedir}/pulse/module-palm-policy.h
    install -v -m 644 ${S}/src/modules/module-palm-policy-tables-default.h ${D}${includedir}/pulse/module-palm-policy-tables.h
}
do_install:append:webos() {
    install -v -m 644 ${S}/palm/open_system.pa ${D}${sysconfdir}/pulse/system.pa
    install -v -d ${D}${libdir}/pulseaudio/modules/audioeffects/preprocess
    install -v -m 644 ${S}/src/modules/preprocess-source/hann.txt ${D}${libdir}/pulseaudio/modules/audioeffects/preprocess/hann.txt
    install -v -m 644 ${S}/src/modules/preprocess-source/model_ecnr.tflite ${D}${libdir}/pulseaudio/modules/audioeffects/preprocess/model_ecnr.tflite
    install -v -m 644 ${S}/src/modules/drc/sndfilter.txt ${D}${sysconfdir}/pulse/sndfilter.txt
    install -v -m 644 ${S}/src/modules/preprocess-source/config.txt ${D}${sysconfdir}/pulse/preprocessingAudioEffect.json
}
do_install:append:qemuall() {
    install -v -m 644 ${S}/palm/qemux86_system.pa ${D}${sysconfdir}/pulse/system.pa
}

FILES:${PN} += "${libdir}/pulseaudio/modules/audioeffects/preprocess/*"


RDEPENDS:pulseaudio-server:append:webos = "\
    pulseaudio-module-postprocess-sink \
    pulseaudio-module-preprocess-source \
"

RDEPENDS:pulseaudio-server:append = "\
    pulseaudio-module-palm-policy \
    pulseaudio-module-null-source \
    pulseaudio-module-rtp-send \
    pulseaudio-module-rtp-recv \
    pulseaudio-module-loopback \
    pulseaudio-module-combine-sink \
    pulseaudio-module-ladspa-sink \
    ${@bb.utils.contains('PACKAGECONFIG', 'bluez5', '\
        pulseaudio-lib-bluez5-util \
        pulseaudio-module-bluetooth-discover \
        pulseaudio-module-bluetooth-policy \
        pulseaudio-module-bluez5-device \
        pulseaudio-module-bluez5-discover \
    ', '', d)} \
"

# QA Issue: pulseaudio-pa-info rdepends on bash, but it isn't a build dependency, missing bash in DEPENDS or PACKAGECONFIG? [build-deps]
VIRTUAL-RUNTIME_bash ?= "bash"
RDEPENDS:${PN}-pa-info:append:class-target = " ${VIRTUAL-RUNTIME_bash}"
RDEPENDS:${PN}-pa-info:remove:class-target = "${@oe.utils.conditional('WEBOS_PREFERRED_PROVIDER_FOR_BASH', 'busybox', 'bash', '', d)}"
