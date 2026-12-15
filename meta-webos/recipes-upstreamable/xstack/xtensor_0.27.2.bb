# Copyright (c) 2023-2025 LG Electronics, Inc.

SUMMARY = "xtensor: Multi-dimensional arrays with broadcasting and lazy computing."
DESCRIPTION = "xtensor: Multi-dimensional arrays with broadcasting and lazy computing."
AUTHOR = "Ki-Joong Lee <kijoong.lee@lge.com>"
SECTION = "libs"
LICENSE = "BSD-3-Clause"
LIC_FILES_CHKSUM = "file://LICENSE;md5=5c67ec4d3eb9c5b7eed4c37e69571b93"

SRCREV = "934d6d49ba64593169fbf350e8f54ca2786e6704"

SRC_URI = " \
    git://github.com/xtensor-stack/xtensor.git;branch=0.27.x;protocol=https \
"

PR = "r0"

inherit cmake

DEPENDS = "xtl nlohmann-json"

PACKAGECONFIG ?= "xsimd"

PACKAGECONFIG[xsimd] = " \
    -DXTENSOR_USE_XSIMD:BOOL=TRUE, \
    -DXTENSOR_USE_XSIMD:BOOL=FALSE, \
    xsimd \
"

PACKAGECONFIG[openmp] = " \
    -DXTENSOR_USE_OPENMP:BOOL=TRUE, \
    -DXTENSOR_USE_OPENMP:BOOL=FALSE, \
    openmp \
"

EXTRA_OECMAKE = " \
"

# xtensor is a header only C++ library, so the main package will be empty.
RDEPENDS:${PN}-dev = ""

# CMake 4 rejects the old cmake_minimum_required of these projects
EXTRA_OECMAKE += "-DCMAKE_POLICY_VERSION_MINIMUM=3.5"

BBCLASSEXTEND = "native nativesdk"

# Tag files for the xeus-cpp Jupyter kernel, not needed here
do_install:append() {
    rm -rf ${D}${prefix}/etc/xeus-cpp ${D}${datadir}/xeus-cpp
    rmdir --ignore-fail-on-non-empty ${D}${prefix}/etc
}
