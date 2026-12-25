SUMMARY = "YouTube TV development app for Cobalt on webOS"
LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/Apache-2.0;md5=89aea4e17d99a7cacdbeed46a0096b10 "

inherit webos_filesystem_paths

COMPATIBLE_MACHINE = "^(qemux86-64|raspberrypi5)$"

require cobalt-webos.inc
# YouTube's own icon, as Google serves it. It is a trademark of Google, so it is
# downloaded when building and not kept in this layer or in cobalt-webos.
YOUTUBE_ICON_URI ?= "https://www.gstatic.com/youtube/img/branding/favicon/favicon_192x192.png"
SRC_URI += "${YOUTUBE_ICON_URI};downloadfilename=youtube-icon-192.png;name=icon"
SRC_URI[icon.sha256sum] = "b490a530aa7fe473868ca661fec89a10e2a8a763deff8f845e603b6ce8c0e8ba"
S = "${COBALT_WEBOS_DIR}"

YOUTUBE_COBALT_APP_DIR = "${webos_applicationsdir}/${BPN}"
COBALT_LOADER = "${prefix}/lib/cobalt/loader_app"

do_configure[noexec] = "1"
do_compile[noexec] = "1"

do_install() {
    install -d ${D}${YOUTUBE_COBALT_APP_DIR}
    install -m 0644 ${S}/app/youtube-cobalt-appinfo.json ${D}${YOUTUBE_COBALT_APP_DIR}/appinfo.json
    install -m 0644 ${UNPACKDIR}/youtube-icon-192.png ${D}${YOUTUBE_COBALT_APP_DIR}/icon.png
    sed -e 's|@COBALT_LOADER@|${COBALT_LOADER}|g' \
        -e 's|@APP_ID@|${BPN}|g' \
        -e 's|@PROFILE_ROOT@|${webos_persistentstoragedir}|g' \
        ${S}/app/youtube-cobalt-launch > ${D}${YOUTUBE_COBALT_APP_DIR}/launch
    chmod 0755 ${D}${YOUTUBE_COBALT_APP_DIR}/launch
}

python install_lifecycle_policy() {
    import json
    from pathlib import Path

    app_id = d.getVar("BPN")
    role = Path(d.getVar("webos_sysbus_rolesdir")) / (app_id + ".app.json")
    permissions = Path(d.getVar("webos_sysbus_permissionsdir")) / role.name
    manifest = Path(d.getVar("webos_sysbus_manifestsdir")) / (app_id + ".manifest.json")
    names = [app_id, app_id + "-*"]
    # g-media-pipeline runs in the loader. It registers these names to acquire
    # decoders and to register the audio track. Their client permissions come
    # with g-media-pipeline and umediaserver.
    media_names = ["com.webos.pipeline*", "com.webos.rm.client*"]
    policy = {
        role: {
            "exeName": d.getVar("COBALT_LOADER"),
            "type": "regular",
            "allowedNames": names + media_names,
            "permissions": [{
                "service": name,
                "outbound": ["com.webos.service.applicationmanager",
                             "com.webos.service.connectionmanager",
                             "com.webos.service.mediacontroller",
                             "com.webos.settingsservice",
                             "com.webos.service.memorymanager",
                             "com.webos.service.audiofocusmanager",
                             "com.webos.service.tts"],
            } for name in names] + [{
                "service": name,
                "outbound": ["com.webos.media", "com.webos.service.audio"],
            } for name in media_names],
            "trustLevel": "oem",
        },
        # Media Controller sessions need the oem query group. The management
        # group allows injectMediaKeyEvent, used to pause the previous session.
        # networkconnection.query allows connectionmanager/getStatus, and
        # settings.query settingsservice/getSystemSettings for the language and
        # the audio guidance. The last three allow the memory level, the audio
        # focus and speech synthesis.
        permissions: {name: ["application.operation", "public", "private",
                             "mediacontroller.query", "mediacontroller.management",
                             "networkconnection.query", "settings.query",
                             "memorymanager.query", "audiofocus.operation",
                             "tts.operation"]
                      for name in names},
        manifest: {
            "id": app_id,
            "version": d.getVar("PV"),
            "roleFiles": [str(role)],
            "clientPermissionFiles": [str(permissions)],
        },
    }
    for path, content in policy.items():
        target = Path(d.getVar("D")) / path.relative_to("/")
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_text(json.dumps(content, indent=4) + "\n", encoding="utf-8")
        target.chmod(0o644)
}
do_install[postfuncs] += "install_lifecycle_policy"

FILES:${PN} = " \
    ${YOUTUBE_COBALT_APP_DIR} \
    ${webos_sysbus_rolesdir}/${BPN}.app.json \
    ${webos_sysbus_permissionsdir}/${BPN}.app.json \
    ${webos_sysbus_manifestsdir}/${BPN}.manifest.json \
"
RDEPENDS:${PN} = "cobalt-starboard cobalt-evergreen ca-certificates"
