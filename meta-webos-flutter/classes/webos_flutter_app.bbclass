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
#
# An app that calls Luna services lists the permission groups it needs:
#
#   WEBOS_FLUTTER_APP_PERMISSIONS = "application.launcher"
#
# Some Flutter plugins need a webOS version, which this class adds without a
# change to the app. An app that uses them, directly or not, lists them:
#
#   WEBOS_FLUTTER_PLUGINS = "connectivity_plus path_provider sqflite url_launcher"
#
# db8, the webOS database, lets an app read only the kinds listed for it:
#
#   WEBOS_FLUTTER_DB8_READ = "com.webos.notificationhistory:1"
#
# The bus knows a native app by its program, so every app gets a copy of
# flutter-client in its own directory, and Luna files that allow that program
# only the app's own bus name.

inherit webos_filesystem_paths

DEPENDS += "flutter-wayland-client"

require conf/include/flutter-webos-plugins.inc

# meta-flutter joins S, this and .dart_tool with slashes. With an empty path
# that gives "//", which Dart counts as one more directory when it resolves the
# relative path of a package, such as those in flutter-webos-plugins.
FLUTTER_APPLICATION_PATH ?= "."

WEBOS_FLUTTER_APP_ID ??= ""
WEBOS_FLUTTER_APP_TITLE ??= "${SUMMARY}"
WEBOS_FLUTTER_APP_VERSION ??= "${PV}"
WEBOS_FLUTTER_APP_VENDOR ??= "webOS OSE"
WEBOS_FLUTTER_APP_ICON ??= ""
WEBOS_FLUTTER_RUNTIME_MODE ??= "release"
# Extra flutter-client options, e.g. "--force-scale-factor=1.5".
WEBOS_FLUTTER_CLIENT_ARGS ??= ""
# Luna permission groups beyond "public" and "private".
WEBOS_FLUTTER_APP_PERMISSIONS ??= ""
WEBOS_FLUTTER_PLUGINS ??= ""
WEBOS_FLUTTER_DB8_READ ??= ""

# The plugins that have a webOS version, with the Luna permissions they need.
WEBOS_FLUTTER_PLUGIN_PERMISSIONS[connectivity_plus] = "networkconnection.query"
WEBOS_FLUTTER_PLUGIN_PERMISSIONS[path_provider] = ""
WEBOS_FLUTTER_PLUGIN_PERMISSIONS[sqflite] = ""
WEBOS_FLUTTER_PLUGIN_PERMISSIONS[url_launcher] = "application.launcher"

python () {
    if not d.getVar('WEBOS_FLUTTER_APP_ID'):
        bb.fatal('webos_flutter_app: set WEBOS_FLUTTER_APP_ID')

    plugins = d.getVarFlags('WEBOS_FLUTTER_PLUGIN_PERMISSIONS')
    for plugin in d.getVar('WEBOS_FLUTTER_PLUGINS').split():
        if plugin not in plugins:
            bb.fatal('webos_flutter_app: there is no webOS version of the plugin %s, only of %s'
                     % (plugin, ', '.join(sorted(plugins))))
        d.appendVar('WEBOS_FLUTTER_APP_PERMISSIONS', ' ' + plugins[plugin])
    if d.getVar('WEBOS_FLUTTER_DB8_READ').strip():
        d.appendVar('WEBOS_FLUTTER_APP_PERMISSIONS', ' database.operation')
}

# Points pub at the packages in flutter-webos-plugins. A plugin has to be a dependency in
# pubspec.yaml itself: Flutter prefers an implementation over the plugin's own
# only if the app names it.
python do_webos_flutter_packages() {
    import hashlib, os, re

    app = os.path.join(d.getVar('S'), d.getVar('FLUTTER_APPLICATION_PATH') or '')
    packages = os.path.join(d.getVar('FLUTTER_WEBOS_PLUGINS_DIR'), 'packages')
    pubspec = os.path.join(app, 'pubspec.yaml')
    overrides = os.path.join(app, 'pubspec_overrides.yaml')
    plugins = d.getVar('WEBOS_FLUTTER_PLUGINS').split()

    with open(pubspec) as f:
        text = f.read()
    for plugin in d.getVarFlags('WEBOS_FLUTTER_PLUGIN_PERMISSIONS'):
        if plugin not in plugins and re.search(r'^  %s:' % plugin, text, re.M):
            bb.warn('%s uses the plugin %s, which does not work on webOS unless '
                    'WEBOS_FLUTTER_PLUGINS lists it' % (d.getVar('PN'), plugin))

    names = [name for name in sorted(os.listdir(packages))
             if name.removesuffix('_webos') in plugins
             or re.search(r'^  %s:' % name, text, re.M)]
    if not names:
        return
    # most of the others need it
    if 'webos_luna' not in names:
        names.append('webos_luna')
    if os.path.exists(overrides):
        with open(overrides) as f:
            if not f.read().startswith('# webos_flutter_app'):
                bb.fatal('%s: the app has a pubspec_overrides.yaml, which '
                         'webos_flutter_app has to write' % d.getVar('PN'))

    # The pub cache archive is named after the contents of the app's directory,
    # so the hash makes a change in the packages count.
    digest = hashlib.sha256()
    for root, dirs, files in os.walk(packages):
        dirs.sort()
        for name in sorted(files):
            with open(os.path.join(root, name), 'rb') as f:
                digest.update(name.encode() + b'\0' + f.read())
    with open(overrides, 'w') as f:
        f.write('# webos_flutter_app %s\ndependency_overrides:\n' % digest.hexdigest())
        for name in names:
            f.write('  %s:\n    path: %s\n' % (
                name, os.path.relpath(os.path.join(packages, name), app)))

    missing = [n for n in names if not re.search(r'^  %s:' % n, text, re.M)]
    if missing:
        text, count = re.subn(r'^dependencies:[ \t]*\n', lambda m: m.group(0) + ''.join(
            '  %s: any\n' % n for n in missing), text, count=1, flags=re.M)
        if not count:
            bb.fatal('%s: no dependencies in %s' % (d.getVar('PN'), pubspec))
    # package:sqlite3 would download its own SQLite.
    library = d.getVar('libdir') + '/libsqlite3.so.0'
    if 'sqflite' in plugins and library not in text:
        if re.search(r'^hooks:', text, re.M):
            bb.fatal('%s: set the sqlite3 hook in pubspec.yaml to source: system '
                     'and name: %s' % (d.getVar('PN'), library))
        text += ('\nhooks:\n  user_defines:\n    sqlite3:\n'
                 '      source: system\n      name: %s\n' % library)
    with open(pubspec, 'w') as f:
        f.write(text)
}
addtask webos_flutter_packages after do_patch before do_archive_pub_cache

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
    # both. The app finds the JSON argument in WEBOS_LAUNCH_PARAMS.
    #
    # flutter-client links against libflutter_engine.so, which meta-flutter
    # installs in the bundle's lib directory rather than in ${libdir}, so the
    # dynamic loader has to be told where it is.
    bundle=${FLUTTER_INSTALL_DIR}/${FLUTTER_SDK_VERSION}/${WEBOS_FLUTTER_RUNTIME_MODE}
    launcher=${appdir}/run-flutter
    install -m 0755 ${STAGING_BINDIR}/flutter-client ${appdir}/flutter-client

    # package_info_plus looks for the version beside the program.
    ln -s ${bundle}/data ${appdir}/data
    printf '{"app_name":"%s","package_name":"%s","version":"%s","build_number":""}\n' \
        "${WEBOS_FLUTTER_APP_TITLE}" "${WEBOS_FLUTTER_APP_ID}" "${WEBOS_FLUTTER_APP_VERSION}" \
        > ${D}${bundle}/data/flutter_assets/version.json

    printf '#!/bin/sh\n' > ${launcher}
    printf 'export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/tmp/xdg}"\n' >> ${launcher}
    printf 'export LD_LIBRARY_PATH="%s/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"\n' "$bundle" >> ${launcher}
    printf 'export WEBOS_LAUNCH_PARAMS="$1"\n' >> ${launcher}
    # Plugins name an app's folder after the program, which is the same for
    # every Flutter app.
    printf 'app=flutter-apps/%s\n' "${WEBOS_FLUTTER_APP_ID}" >> ${launcher}
    printf 'home="${HOME:-/home/root}"\n' >> ${launcher}
    printf 'export XDG_DATA_HOME="${XDG_DATA_HOME:-$home/.local/share}/$app"\n' >> ${launcher}
    printf 'export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$home/.config}/$app"\n' >> ${launcher}
    printf 'export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$home/.cache}/$app"\n' >> ${launcher}
    printf 'exec %s/flutter-client \\\n' "${webos_applicationsdir}/${WEBOS_FLUTTER_APP_ID}" >> ${launcher}
    printf '    --bundle=%s \\\n' "$bundle" >> ${launcher}
    printf '    --app-id=%s \\\n' "${WEBOS_FLUTTER_APP_ID}" >> ${launcher}
    printf '    --title="%s" \\\n' "${WEBOS_FLUTTER_APP_TITLE}" >> ${launcher}
    printf '    --fullscreen %s\n' "${WEBOS_FLUTTER_CLIENT_ARGS}" >> ${launcher}
    chmod 0755 ${launcher}
}

python webos_flutter_app_luna_files() {
    import json, os

    groups = sorted(set(d.getVar('WEBOS_FLUTTER_APP_PERMISSIONS').split()))
    app_id = d.getVar('WEBOS_FLUTTER_APP_ID')
    appdir = d.getVar('webos_applicationsdir') + '/' + app_id
    roles = d.getVar('webos_sysbus_rolesdir')
    permissions = d.getVar('webos_sysbus_permissionsdir')

    def write(directory, name, content):
        path = d.getVar('D') + directory
        os.makedirs(path, exist_ok=True)
        with open(os.path.join(path, name), 'w') as f:
            json.dump(content, f, indent=4)
            f.write('\n')
        os.chmod(os.path.join(path, name), 0o644)

    with open(d.getVar('D') + appdir + '/appinfo.json') as f:
        appinfo = json.load(f)
    appinfo['requiredPermissions'] = groups
    write(appdir, 'appinfo.json', appinfo)

    # SAM starts the app with the bus name <app id>-<number>.
    name = app_id + '-*'
    write(roles, app_id + '.app.json', {
        'exeName': appdir + '/flutter-client',
        'type': 'regular',
        'allowedNames': [name],
        'permissions': [{'service': name, 'outbound': ['*']}],
        'trustLevel': 'oem',
    })
    write(permissions, app_id + '.app.json',
          {name: groups + ['public', 'private']})
    kinds = d.getVar('WEBOS_FLUTTER_DB8_READ').split()
    if kinds:
        write(d.getVar('webos_sysconfdir') + '/db/permissions', app_id, [{
            'type': 'db.kind',
            'object': kind,
            'caller': name,
            'operations': {'read': 'allow'},
        } for kind in kinds])
    write(d.getVar('webos_sysbus_manifestsdir'), app_id + '.manifest.json', {
        'id': app_id,
        'version': d.getVar('WEBOS_FLUTTER_APP_VERSION'),
        'roleFiles': [roles + '/' + app_id + '.app.json'],
        'clientPermissionFiles': [permissions + '/' + app_id + '.app.json'],
    })
}
do_install[postfuncs] += "webos_flutter_app_luna_files"
do_install[vardeps] += "webos_flutter_app_luna_files"

FILES:${PN} += "${webos_applicationsdir}/${WEBOS_FLUTTER_APP_ID} \
    ${webos_sysbus_rolesdir} ${webos_sysbus_permissionsdir} ${webos_sysbus_manifestsdir} \
    ${webos_sysconfdir}/db/permissions"
RDEPENDS:${PN} += "flutter-wayland-client"
# Loaded by the app with dart:ffi.
RDEPENDS:${PN} += "webos-flutter-luna ${@bb.utils.contains('WEBOS_FLUTTER_PLUGINS', 'sqflite', 'libsqlite3', '', d)}"
