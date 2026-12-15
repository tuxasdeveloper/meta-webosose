# Copyright (c) 2022-2026 LG Electronics, Inc.

require tensorflow-lite_${PV}.inc

inherit pkgconfig

DEPENDS += " \
    tensorflow-lite \
"

SRC_URI += " \
    file://0001-Enable-NNAPI-options-in-benchmark_model.patch \
    file://0002-benchmark_model-add-auto-delegation-option.patch \
    file://0003-benchmark_model-add-nnapi-auto-delegation-options.patch \
"

PACKAGECONFIG += "${@bb.utils.contains('COMBINED_FEATURES', 'webos-auto-acceleration', 'ads', '', d)}"

PACKAGECONFIG[ads] = "-DENABLE_AUTO_DELEGATE=ON,-DENABLE_AUTO_DELEGATE=OFF,tflite-auto-delegation"

# Some bundled dependencies ask for a CMake older than 3.5
EXTRA_OECMAKE += "-DCMAKE_POLICY_VERSION_MINIMUM=3.5"

OECMAKE_TARGET_COMPILE = "benchmark_model"

do_install() {
    install -d ${D}${bindir}
    install -m 755 ${B}/tools/benchmark/benchmark_model ${D}${bindir}
}

FILES:${PN} += "${bindir}"
