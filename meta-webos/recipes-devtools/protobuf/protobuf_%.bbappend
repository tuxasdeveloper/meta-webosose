# Copyright (c) 2018-2025 LG Electronics, Inc.

EXTENDPRAUTO:append = "webos3"

# jsoncpp is only used by the conformance tests (protobuf_BUILD_CONFORMANCE,
# off by default), which are not built. Depending on it puts the system jsoncpp
# into the sysroot of everything that depends on protobuf, which conflicts with
# jsoncpp-clang in wam-clang (through tensorflow-lite, pulseaudio and
# webruntime-clang).
DEPENDS:remove = "jsoncpp"

VIRTUAL-RUNTIME_bash ?= "bash"
RDEPENDS:${PN}-ptest:append:class-target = " ${VIRTUAL-RUNTIME_bash}"
RDEPENDS:${PN}-ptest:remove:class-target = "${@oe.utils.conditional('WEBOS_PREFERRED_PROVIDER_FOR_BASH', 'busybox', 'bash', '', d)}"
