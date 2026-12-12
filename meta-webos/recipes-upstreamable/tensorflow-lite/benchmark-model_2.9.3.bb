# Copyright (c) 2022-2025 LG Electronics, Inc.

require tensorflow-lite_2.9.3.inc

inherit pkgconfig

PR = "r6"

DEPENDS += " \
    tensorflow-lite \
"

SRC_URI += " \
    file://0001-add-auto-delegation-option.patch \
    file://0002-Enable-NNAPI-Options-in-benchmark_model-test.patch \
    file://0003-add-nnapi-auto-delegation-option.patch \
    file://0004-profile_summary_formatter-include-cstdint-and-map.patch \
"

PACKAGECONFIG += "${@bb.utils.contains('COMBINED_FEATURES', 'webos-auto-acceleration', 'ads', '', d)}"

PACKAGECONFIG[ads] = "-DENABLE_AUTO_DELEGATE=ON,-DENABLE_AUTO_DELEGATE=OFF,tflite-auto-delegation"

# The bundled flatbuffers asks for a CMake older than 3.5
EXTRA_OECMAKE += "-DCMAKE_POLICY_VERSION_MINIMUM=3.5"

OECMAKE_TARGET_COMPILE = "benchmark_model"

do_install() {
    install -d ${D}${bindir}
    install -m 755 ${B}/tools/benchmark/benchmark_model ${D}${bindir}
}

FILES:${PN} += "${bindir}"
