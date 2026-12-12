# Copyright (c) 2021-2025 LG Electronics, Inc.

EXTENDPRAUTO:append = "webos6"

FILESEXTRAPATHS:prepend := "${THISDIR}/${BPN}:"

# webOS services load the engine as a library
PACKAGECONFIG:append = " shared-lib"

inherit webos_systemd
WEBOS_SYSTEMD_SERVICE = "fluent-bit.service"
WEBOS_SYSTEMD_SCRIPT = "fluent-bit.sh.in"

do_install:append() {
    # External plugins (webos-fluentbit-plugins) need headers that upstream
    # does not install
    for l in cfl cmetrics ctraces cprofiles; do
        cp -r --no-preserve=ownership ${S}/lib/$l/include/. ${D}${includedir}/
    done
    cp --no-preserve=ownership ${B}/lib/cprofiles/include/cprofiles/*.h ${D}${includedir}/cprofiles/

    cp -r --no-preserve=ownership ${S}/lib/monkey/include/monkey/. ${D}${includedir}/monkey/
    cp -r --no-preserve=ownership ${B}/lib/monkey/include/monkey/. ${D}${includedir}/monkey/
    install -m 644 ${S}/lib/monkey/deps/rbtree/rbtree.h ${D}${includedir}/monkey/

    install -d ${D}${includedir}/mpack ${D}${includedir}/jsmn
    install -m 644 ${S}/lib/mpack-amalgamation-*/src/mpack/mpack.h ${D}${includedir}/mpack/
    install -m 644 ${S}/lib/jsmn/jsmn.h ${D}${includedir}/jsmn/

    find ${D}${includedir} \( -name CMakeLists.txt -o -name '*.in' \) -delete
    # several headers record build paths and the compiler command
    find ${D}${includedir} -name '*.h' -exec sed -i -e 's|${B}|${TARGET_DBGSRC_DIR}|g' \
        -e 's|${S}|${TARGET_DBGSRC_DIR}|g' -e 's|${RECIPE_SYSROOT_NATIVE}||g' {} +

    # the relative include does not resolve once installed, and C++ does not
    # allow a goto past an initialization
    sed -i 's#"\.\./\.\./deps/rbtree/rbtree\.h"#<monkey/rbtree.h>#' ${D}${includedir}/monkey/mk_config.h
    sed -i 's/^\(\s*\)struct rb_tree_node \*y = x->parent;/\1struct rb_tree_node *y;\n\1y = x->parent;/' ${D}${includedir}/monkey/rbtree.h
}
