SUMMARY = "webOS Starboard 18 platform and Evergreen loader"
LICENSE = "BSD-3-Clause & Apache-2.0"
LIC_FILES_CHKSUM = "file://LICENSE;md5=c408a301e3407c3803499ce9290515d6 \
                    file://${COMMON_LICENSE_DIR}/Apache-2.0;md5=89aea4e17d99a7cacdbeed46a0096b10 "

inherit pkgconfig python3native

COMPATIBLE_MACHINE = "^(qemux86-64|raspberrypi5)$"
COMPATIBLE_HOST = "^(x86_64|aarch64).*-linux$"
TOOLCHAIN = "clang"
# Crashpad's x86-only accessors end in NOTREACHED() on arm64, without a return.
EXTRA_WEBOS_WERROR = ""
# GN, NASM, protoc and the Clang that builds the host tools come from Yocto,
# not from the copies in the Cobalt source, which are removed before
# configuring. So do Protocol Buffers and Abseil, which the loader links.
DEPENDS = "ninja-native gn-native clang-native lld-native llvm-native compiler-rt-native compiler-rt \
           wayland-native wayland wayland-protocols webos-wayland-extensions \
           virtual/egl virtual/libgles2 libxkbcommon glib-2.0 libpbnjson luna-service2 \
           pulseaudio alsa-lib nasm-native libjpeg-turbo zlib \
           protobuf-native protobuf abseil-cpp"
RDEPENDS:${PN} += "libpulse"

# The player backend. With gmp, video and audio play through g-media-pipeline,
# which also makes the webOS resource manager and audio service aware of them.
# Without it Cobalt decodes by itself and plays the audio through PulseAudio.
# To choose that, set PACKAGECONFIG:remove:pn-cobalt-starboard = "gmp".
PACKAGECONFIG ??= "gmp"
PACKAGECONFIG[gmp] = ",,g-media-pipeline gstreamer1.0"

# What the product reports to YouTube about itself. An empty brand and model
# come from the device tree or from DMI. The year and the integrator, the
# company that certifies the device, are not reported when empty.
COBALT_DEVICE_BRAND ?= ""
COBALT_DEVICE_MODEL ?= ""
COBALT_DEVICE_MODEL_YEAR ?= ""
COBALT_DEVICE_INTEGRATOR ?= ""

# Supply the synchronized source bundle from scripts/prepare-cobalt-source.sh of cobalt-webos.
# Keeping network access out of do_configure also makes offline rebuilds possible.
COBALT_SOURCE_URI ?= ""
COBALT_SOURCE_SHA256 ?= ""
SRC_URI = "${COBALT_SOURCE_URI} "
SRC_URI[sha256sum] = "${COBALT_SOURCE_SHA256}"
require cobalt-webos.inc
S = "${UNPACKDIR}/src"
B = "${S}/out/webos"
COBALT_CPU = "${@{'x86_64':'x64','aarch64':'arm64'}.get(d.getVar('TARGET_ARCH'), 'unsupported')}"
COBALT_DIR = "${prefix}/lib/cobalt"

python do_fetch:prepend() {
    import hashlib
    import re
    uri = d.getVar("COBALT_SOURCE_URI")
    digest = d.getVar("COBALT_SOURCE_SHA256")
    if not uri or not re.fullmatch("[0-9a-f]{64}", digest):
        bb.fatal("Run scripts/prepare-cobalt-source.sh of cobalt-webos and configure COBALT_SOURCE_URI and COBALT_SOURCE_SHA256")
    # Local file fetches are exempt from the usual remote fetcher hash check.
    if uri.startswith("file://"):
        with open(bb.fetch2.localpath(uri, d), "rb") as stream:
            if hashlib.file_digest(stream, "sha256").hexdigest() != digest:
                bb.fatal("Cobalt source bundle checksum mismatch")
}

# do_patch only takes patches from SRC_URI itself, not from a fetched repository.
apply_webos_port() {
    for change in ${COBALT_WEBOS_DIR}/patches/*.patch; do
        patch -p1 -d ${S} < "$change"
    done
    cp -R ${COBALT_WEBOS_DIR}/starboard/webos ${S}/starboard/
}
do_patch[postfuncs] += "apply_webos_port"

do_configure[cleandirs] = "${B}"
python do_configure() {
    import json
    import os
    import shutil
    import subprocess
    src = d.getVar("S")
    out = d.getVar("B")
    # GN uses generic Linux triples. Clang cannot infer the webOS GCC
    # installation or libstdc++ include directories from those triples.
    from pathlib import Path
    triple = d.getVar("TARGET_SYS")
    gcc_root = Path(d.getVar("STAGING_LIBDIR")) / triple
    gcc, = [p for p in gcc_root.glob("*") if (p / "libgcc.a").exists()]
    cxx = Path(d.getVar("STAGING_INCDIR")) / "c++" / gcc.name
    # GN does not see CFLAGS, which has the map that keeps build paths out of
    # the binaries.
    toolchain = " --gcc-install-dir=%s %s" % (gcc, " ".join(d.getVar("DEBUG_PREFIX_MAP").split()))
    headers = " -stdlib=libstdc++ -isystem %s -isystem %s" % (cxx, cxx / triple)
    # Drop the prebuilt Clang, GN and Debian sysroots of the source, so that
    # nothing can fall back to them. The host tools build like any native
    # recipe, with Yocto's Clang and the host C library.
    shutil.rmtree(os.path.join(src, "third_party", "llvm-build"), ignore_errors=True)
    Path(src, "buildtools", "linux64", "gn").unlink(missing_ok=True)
    for sysroot in Path(src, "build", "linux").glob("debian_*-sysroot"):
        shutil.rmtree(sysroot)
    # Protocol Buffers and Abseil come from the image. Chromium's unbundling
    # replaces the Abseil build files with ones that use pkg-config, and the
    # bundled sources go, so that no header of theirs can be picked up.
    unbundle = Path(src, "build", "linux", "unbundle")
    absl = sorted(f.stem for f in unbundle.glob("absl_*.gn"))
    subprocess.run(["python3", str(unbundle / "replace_gn_files.py"), "--system-libraries"] + absl,
                   cwd=src, check=True)
    for bundled in (Path(src, "third_party", "abseil-cpp"), Path(src, "third_party", "protobuf", "src")):
        for f in bundled.rglob("*"):
            if f.suffix in (".h", ".cc", ".inc", ".proto"):
                f.unlink()
    # Chromium's host toolchain runs $clang_base_path/bin/clang, and every
    # Clang link takes lib/clang/<version>/lib/<triple>/libclang_rt.builtins.a
    # from the same path. Lay out Yocto's Clang and compiler-rt that way.
    def builtins(libdir, arch):
        found = sorted(Path(libdir).glob("clang/*/lib/linux/libclang_rt.builtins-%s.a" % arch))
        if not found:
            bb.fatal("No compiler-rt builtins for %s in %s" % (arch, libdir))
        return found[-1]
    host = builtins(d.getVar("STAGING_LIBDIR_NATIVE"), "x86_64")
    clang_version = host.parents[2].name
    clang = Path(d.getVar("WORKDIR"), "clang")
    shutil.rmtree(clang, ignore_errors=True)
    resource = clang / "lib" / "clang" / clang_version
    (resource / "lib").mkdir(parents=True)
    (clang / "bin").symlink_to(d.getVar("STAGING_BINDIR_NATIVE"))
    (resource / "include").symlink_to(host.parents[2] / "include")
    runtimes = {"x86_64-unknown-linux-gnu": host}
    # On x86-64 the host and target share a directory. The native builtins are
    # built for any x86-64 processor, so they serve both.
    if d.getVar("TARGET_ARCH") == "aarch64":
        runtimes["aarch64-unknown-linux-gnu"] = builtins(d.getVar("STAGING_LIBDIR"), "aarch64")
    for directory, library in runtimes.items():
        (resource / "lib" / directory).mkdir()
        (resource / "lib" / directory / "libclang_rt.builtins.a").symlink_to(library)
    args = {
        "webos_cc": d.getVar("CC") + toolchain,
        "webos_cxx": d.getVar("CXX") + toolchain + headers,
        "webos_ar": d.getVar("AR"),
        "webos_readelf": d.getVar("READELF"),
        "webos_nm": d.getVar("NM"),
        "webos_wayland_scanner": d.expand("${STAGING_BINDIR_NATIVE}/wayland-scanner"),
        "webos_shell_xml": d.expand("${STAGING_DATADIR}/wayland-webos/webos-shell.xml"),
        "webos_foreign_xml": d.expand("${STAGING_DATADIR}/wayland-webos/webos-foreign.xml"),
        "webos_device_brand": d.getVar("COBALT_DEVICE_BRAND"),
        "webos_device_model": d.getVar("COBALT_DEVICE_MODEL"),
        "webos_device_model_year": d.getVar("COBALT_DEVICE_MODEL_YEAR"),
        "webos_device_integrator": d.getVar("COBALT_DEVICE_INTEGRATOR"),
        "webos_use_gmp": bb.utils.contains("PACKAGECONFIG", "gmp", True, False, d),
        "webos_xdg_shell_xml": d.expand("${STAGING_DATADIR}/wayland-protocols/stable/xdg-shell/xdg-shell.xml"),
        "pkg_config": d.getVar("PKG_CONFIG") or "pkg-config",
        "use_remoteexec": False,
        "use_siso": False,
        "clang_base_path": str(clang),
        "clang_version": clang_version,
        "clang_use_chrome_plugins": False,
        "use_sysroot": False,
        # protoc generates code for exactly its own version of the library.
        "webos_protoc": d.expand("${STAGING_BINDIR_NATIVE}/protoc"),
        "webos_protobuf_lite": "//starboard/webos/system:protobuf_lite",
        # The shims put the system Abseil behind the include paths of the
        # bundled copy, which Cobalt's sources use.
        "shim_headers_in_official_build": True,
    }
    # The x86 assembly of libvpx, dav1d and libjpeg-turbo goes through NASM.
    if d.getVar("COBALT_CPU") == "x64":
        args["webos_nasm"] = d.expand("${STAGING_BINDIR_NATIVE}/nasm")
    with open(os.path.join(out, "args.gn"), "w") as config:
        config.write('import("//starboard/webos/args/%s/args.gn")\n' % d.getVar("COBALT_CPU"))
        for key, value in args.items():
            config.write("%s = %s\n" % (key, json.dumps(value)))
    subprocess.run([d.expand("${STAGING_BINDIR_NATIVE}/gn"), "gen", out, "--root-target=//starboard/webos:webos_loader",
                    "--root-pattern=//starboard/webos:webos_loader"], cwd=src, check=True)
}

do_compile() {
    export TMPDIR="${T}"
    ninja -C ${B} ${PARALLEL_MAKE} webos_loader
}

do_install() {
    dest=${D}${COBALT_DIR}
    install -d "$dest"
    install -m 0755 ${B}/loader_app "$dest/"
    install -d "$dest/native_target"
    install -m 0755 ${B}/native_target/crashpad_handler "$dest/native_target/"
    # Evergreen embeds the platform component in the loader. Preserve any
    # separate DSOs emitted by the selected toolchain in its search directory.
    for library in ${B}/libstarboard.so* ${B}/starboard/libstarboard.so*; do
        if [ -f "$library" ]; then
            install -m 0755 "$library" "$dest/"
        fi
    done
    for fonts in ${B}/fonts ${B}/starboard/fonts; do
        if [ -d "$fonts" ]; then
            cp -R --no-preserve=ownership "$fonts" "$dest/"
            break
        fi
    done
}

FILES:${PN} += "${COBALT_DIR}"
