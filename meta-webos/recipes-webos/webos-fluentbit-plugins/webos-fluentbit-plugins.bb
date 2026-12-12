# Copyright (c) 2021-2025 LG Electronics, Inc.

SUMMARY = "webOS fluentbit plugins"
AUTHOR = "Sangwoo Kang <sangwoo82.kang@lge.com>"

LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = " \
    file://LICENSE;md5=89aea4e17d99a7cacdbeed46a0096b10 \
    file://oss-pkg-info.yaml;md5=2bdfe040dcf81b4038370ae96036c519 \
"

VIRTUAL-RUNTIME_nyx-utils ?= "nyx-utils"

DEPENDS = "glib-2.0 luna-service2 libpbnjson fluentbit msgpack-c"
RDEPENDS:${PN} = "fluentbit python3-core python3-requests python3-atlassian-python-api ${VIRTUAL-RUNTIME_nyx-utils}"

WEBOS_VERSION = "1.0.0-59_24c5cf8b78893c951fd452988b752b8e141e57fb"
PR = "r17"

inherit webos_component
inherit webos_enhanced_submissions
inherit webos_pkgconfig
inherit webos_cmake
inherit webos_system_bus
inherit webos_public_repo
inherit webos_machine_dep
inherit webos_distro_variant_dep

SRC_URI = "${WEBOSOSE_GIT_REPO_COMPLETE}"


SRC_URI += "file://0001-Port-to-fluent-bit-5.patch"

# headers of libraries that fluent-bit's plugin headers include
DEPENDS += "nghttp2 c-ares xxhash"

# fluent-bit's plugin headers are written for C17 and are not strict C++
CFLAGS += "-std=gnu17 -I=${includedir}/monkey"
CXXFLAGS += "-fpermissive -I=${includedir}/monkey"
