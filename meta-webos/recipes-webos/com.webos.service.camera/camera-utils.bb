# Copyright (c) 2024-2025 LG Electronics, Inc.

SUMMARY = "Utility library for camera service"
AUTHOR = "Sungho Lee <shl.lee@lge.com>"
SECTION = "webos/libs"

require com.webos.service.camera.inc

WEBOS_REPO_NAME = "com.webos.service.camera"

S = "${UNPACKDIR}/${BP}/src/libs"

PR = "${INC_PR}.4"

DEPENDS = "glib-2.0 luna-service2 pmloglib nlohmann-json"

SRC_URI += "file://0001-camera_shared_memory-keep-the-size-of-an-opened-buffer.patch"
