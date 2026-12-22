# Copyright (c) 2026 Tux Developer
#
# SPDX-License-Identifier: Apache-2.0
#
# Packages an LVGL program that uses lvgl-webos as a webOS native app: the
# appinfo.json that makes the application manager (SAM) list and launch it, and
# the Luna bus files that let it call SAM.
#
#   inherit cmake pkgconfig webos_lvgl_app
#   WEBOS_LVGL_APP_ID = "com.example.app"
#   WEBOS_LVGL_APP_TITLE = "Example"
#   WEBOS_LVGL_APP_BINARY = "example"   (installed by the recipe in
#                                        ${WEBOS_LVGL_APP_DIR})
#   WEBOS_LVGL_APP_ICON = "icon.png"    (a PNG in ${S}; a generic icon
#                                        is used without one)

inherit webos_filesystem_paths

WEBOS_LVGL_APP_ID ??= ""
WEBOS_LVGL_APP_TITLE ??= "${SUMMARY}"
WEBOS_LVGL_APP_VERSION ??= "${PV}"
WEBOS_LVGL_APP_VENDOR ??= "webOS OSE"
WEBOS_LVGL_APP_BINARY ??= "${BPN}"
WEBOS_LVGL_APP_ICON ??= ""
# "0" for an app that the launch pad does not show.
WEBOS_LVGL_APP_VISIBLE ??= "1"
# appinfo.json defaultWindowType, such as "system_ui" for a system app.
WEBOS_LVGL_APP_DEFAULT_WINDOW_TYPE ??= ""
# Luna permission groups beyond "public" and "private". The default covers the
# app's own lifecycle; a launcher adds application.launcher, and
# applicationinstall.management if it removes apps.
WEBOS_LVGL_APP_PERMISSIONS ??= "application.operation"
WEBOS_LVGL_APP_DIR = "${webos_applicationsdir}/${WEBOS_LVGL_APP_ID}"

DEPENDS += "lvgl-webos"

python () {
    if not d.getVar('WEBOS_LVGL_APP_ID'):
        bb.fatal('webos_lvgl_app: set WEBOS_LVGL_APP_ID')
}

python webos_lvgl_app_files() {
    import json, os, shutil

    app_id = d.getVar('WEBOS_LVGL_APP_ID')
    version = d.getVar('WEBOS_LVGL_APP_VERSION')
    groups = d.getVar('WEBOS_LVGL_APP_PERMISSIONS').split()
    binary = d.getVar('WEBOS_LVGL_APP_BINARY')
    appdir = d.getVar('WEBOS_LVGL_APP_DIR')
    roles = d.getVar('webos_sysbus_rolesdir')
    permissions = d.getVar('webos_sysbus_permissionsdir')
    manifests = d.getVar('webos_sysbus_manifestsdir')

    def write(directory, name, content):
        path = d.getVar('D') + directory
        os.makedirs(path, exist_ok=True)
        with open(os.path.join(path, name), 'w') as f:
            json.dump(content, f, indent=4)
            f.write('\n')
        os.chmod(os.path.join(path, name), 0o644)

    appinfo = {
        'id': app_id,
        'version': version,
        'vendor': d.getVar('WEBOS_LVGL_APP_VENDOR'),
        'type': 'native',
        'main': binary,
        'title': d.getVar('WEBOS_LVGL_APP_TITLE'),
        'visible': d.getVar('WEBOS_LVGL_APP_VISIBLE') == '1',
        'nativeLifeCycleInterfaceVersion': 2,
        'requiredPermissions': groups,
    }
    window_type = d.getVar('WEBOS_LVGL_APP_DEFAULT_WINDOW_TYPE')
    if window_type:
        appinfo['defaultWindowType'] = window_type
    # SAM does not list an app whose appinfo.json has no icon.
    icon = d.getVar('WEBOS_LVGL_APP_ICON')
    if icon:
        source = os.path.join(d.getVar('S'), icon)
    else:
        source = d.getVar('STAGING_DATADIR') + '/lvgl-webos/default-icon.png'
    appinfo['icon'] = 'icon.png'
    os.makedirs(d.getVar('D') + appdir, exist_ok=True)
    target = d.getVar('D') + appdir + '/icon.png'
    shutil.copyfile(source, target)
    os.chmod(target, 0o644)
    write(appdir, 'appinfo.json', appinfo)

    # SAM starts the app with the bus name <app id>-<number>. A db8 kind can only
    # be owned by the app id itself, so the app may register that name too.
    names = [app_id, app_id + '-*']
    write(roles, app_id + '.app.json', {
        'exeName': appdir + '/' + binary,
        'type': 'regular',
        'allowedNames': names,
        'permissions': [{'service': name, 'outbound': ['*']} for name in names],
        'trustLevel': 'oem',
    })
    write(permissions, app_id + '.app.json',
          {name: groups + ['public', 'private'] for name in names})
    write(manifests, app_id + '.manifest.json', {
        'id': app_id,
        'version': version,
        'roleFiles': [roles + '/' + app_id + '.app.json'],
        'clientPermissionFiles': [permissions + '/' + app_id + '.app.json'],
    })
}
do_install[postfuncs] += "webos_lvgl_app_files"
do_install[vardeps] += "webos_lvgl_app_files"

FILES:${PN} += "${WEBOS_LVGL_APP_DIR} ${webos_sysbus_rolesdir} ${webos_sysbus_permissionsdir} ${webos_sysbus_manifestsdir}"
