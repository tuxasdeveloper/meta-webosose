# Copyright (c) 2026 Tux Developer
#
# SPDX-License-Identifier: Apache-2.0
#
# Packages a meta-flutter app as a webOS native app: an appinfo.json and a
# launcher in ${webos_applicationsdir}/<app id>, so that the application
# manager (SAM) lists and launches it. The launcher runs flutter-client, whose
# webOS shell backend gives the window the webOS app id and card type.
#
# Use it after flutter-app:
#
#   inherit flutter-app webos_flutter_app
#   WEBOS_FLUTTER_APP_ID = "com.example.app"
#   WEBOS_FLUTTER_APP_TITLE = "Example"
#   WEBOS_FLUTTER_APP_ICON = "icon.png"   (a file in SRC_URI; optional)

inherit webos_filesystem_paths

WEBOS_FLUTTER_APP_ID ??= ""
WEBOS_FLUTTER_APP_TITLE ??= "${SUMMARY}"
WEBOS_FLUTTER_APP_VERSION ??= "${PV}"
WEBOS_FLUTTER_APP_VENDOR ??= "webOS OSE"
WEBOS_FLUTTER_APP_ICON ??= ""
WEBOS_FLUTTER_RUNTIME_MODE ??= "release"
# Extra flutter-client options, e.g. "--force-scale-factor=1.5".
WEBOS_FLUTTER_CLIENT_ARGS ??= ""

python () {
    if not d.getVar('WEBOS_FLUTTER_APP_ID'):
        bb.fatal('webos_flutter_app: set WEBOS_FLUTTER_APP_ID')
}

do_install:append() {
    appdir=${D}${webos_applicationsdir}/${WEBOS_FLUTTER_APP_ID}
    install -d ${appdir}

    icon_entry=""
    if [ -n "${WEBOS_FLUTTER_APP_ICON}" ]; then
        install -m 0644 ${UNPACKDIR}/${WEBOS_FLUTTER_APP_ICON} ${appdir}/icon.png
        icon_entry='    "icon": "icon.png",\n'
    fi

    # Written with printf: a heredoc line starting with a brace would end the
    # function for the bitbake parser.
    printf '{\n' > ${appdir}/appinfo.json
    printf '    "id": "%s",\n' "${WEBOS_FLUTTER_APP_ID}" >> ${appdir}/appinfo.json
    printf '    "version": "%s",\n' "${WEBOS_FLUTTER_APP_VERSION}" >> ${appdir}/appinfo.json
    printf '    "vendor": "%s",\n' "${WEBOS_FLUTTER_APP_VENDOR}" >> ${appdir}/appinfo.json
    printf '    "type": "native",\n' >> ${appdir}/appinfo.json
    printf '    "main": "run-flutter",\n' >> ${appdir}/appinfo.json
    printf '    "title": "%s",\n' "${WEBOS_FLUTTER_APP_TITLE}" >> ${appdir}/appinfo.json
    printf "${icon_entry}" >> ${appdir}/appinfo.json
    printf '    "visible": true,\n' >> ${appdir}/appinfo.json
    printf '    "nativeLifeCycleInterfaceVersion": 1\n' >> ${appdir}/appinfo.json
    printf '}\n' >> ${appdir}/appinfo.json

    # SAM runs main with the launch parameters as one JSON argument and puts
    # the app id in APP_ID and the display in DISPLAY_ID; the embedder reads
    # both, and flutter-client does not need the JSON argument.
    #
    # flutter-client links against libflutter_engine.so, which meta-flutter
    # installs in the bundle's lib directory rather than in ${libdir}, so the
    # dynamic loader has to be told where it is.
    bundle=${FLUTTER_INSTALL_DIR}/${FLUTTER_SDK_VERSION}/${WEBOS_FLUTTER_RUNTIME_MODE}
    launcher=${appdir}/run-flutter
    printf '#!/bin/sh\n' > ${launcher}
    printf 'export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/tmp/xdg}"\n' >> ${launcher}
    printf 'export LD_LIBRARY_PATH="%s/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"\n' "$bundle" >> ${launcher}
    printf 'exec %s/flutter-client \\\n' "${bindir}" >> ${launcher}
    printf '    --bundle=%s \\\n' "$bundle" >> ${launcher}
    printf '    --app-id=%s \\\n' "${WEBOS_FLUTTER_APP_ID}" >> ${launcher}
    printf '    --title="%s" \\\n' "${WEBOS_FLUTTER_APP_TITLE}" >> ${launcher}
    printf '    --fullscreen %s\n' "${WEBOS_FLUTTER_CLIENT_ARGS}" >> ${launcher}
    chmod 0755 ${launcher}
}

FILES:${PN} += "${webos_applicationsdir}/${WEBOS_FLUTTER_APP_ID}"
RDEPENDS:${PN} += "flutter-wayland-client"
