# The part of the Cobalt source that the loader builds from. The task below
# fetches it at pinned commits, about 1 GB of the 19 GB that "gclient sync"
# checks out. BitBake's git fetcher is not used because it clones the whole
# history. The result is kept in DL_DIR, so only the first build needs the
# network.
#
# To build from a source bundle of your own instead, made for example with
# scripts/prepare-cobalt-source.sh of cobalt-webos, set both of these.
COBALT_SOURCE_URI ?= ""
COBALT_SOURCE_SHA256 ?= ""

COBALT_REPO = "https://github.com/youtube/cobalt.git"
# 27.lts.30
COBALT_REVISION = "bfcce9d91fc7c9da5083a071314d27be49874031"
# The time of that commit, which gclient writes next to the source.
COBALT_COMMITTIME = "1796939263"

# Directories and files of the Cobalt repository. The directories the build
# uses go in whole. From the large ones that GN only reads settings or headers
# from, single files do.
COBALT_PATHS = "\
    .gn LICENSE base/ build/ build_overrides/ cobalt/ !cobalt/demos/ !cobalt/devinfra/ \
    copied_base/ starboard/ \
    third_party/abseil-cpp/ third_party/boringssl/ third_party/crashpad/ third_party/dav1d/ \
    third_party/de265_includes/ third_party/ffmpeg_includes/ third_party/icu/ third_party/jsoncpp/ \
    third_party/libc++/ third_party/libc++abi/ third_party/libfdkaac/ third_party/libjpeg_turbo/ \
    third_party/libvpx/ third_party/llvm-libc/ third_party/lz4_lib/ third_party/modp_b64/ \
    third_party/nasm/ third_party/opus/ third_party/protobuf/ third_party/protobuf-javascript/ \
    third_party/pulseaudio_includes/ third_party/zlib/ third_party/zstd/ \
    buildtools/checkdeps/ buildtools/third_party/ buildtools/deps_revisions.gni \
    chrome/VERSION \
    testing/gtest/ testing/libfuzzer/fuzzer_test.gni testing/test.gni \
    third_party/angle/dotfile_settings.gni \
    third_party/closure_compiler/closure_args.gni third_party/closure_compiler/compile_js.gni \
    third_party/compiler-rt/BUILD.gn \
    third_party/googletest/src/googletest/include/ \
    third_party/llvm-project/libunwind/ \
    third_party/openh264/include/ \
    third_party/rust/cxx/chromium_integration/rust_cxx.gni \
    tools/generate_shim_headers/ tools/protoc_wrapper/ \
    v8/gni/snapshot_toolchain.gni \
"

# Directories that come from other repositories, as directory;repository;commit
# and, when only some files are needed, the files. The commits are the ones the
# Cobalt revision records.
CHROMIUM_GIT = "https://chromium.googlesource.com"
COBALT_DEPS = "\
    third_party/compiler-rt/src;${CHROMIUM_GIT}/external/github.com/llvm/llvm-project/compiler-rt.git;57196dd146582915c955f6d388e31aea93220c51;lib/builtins/assembly.h,lib/builtins/atomic.c \
    third_party/dav1d/libdav1d;${CHROMIUM_GIT}/external/github.com/videolan/dav1d.git;8d956180934f16244bdb58b39175824775125e55 \
    third_party/jsoncpp/source;${CHROMIUM_GIT}/external/github.com/open-source-parsers/jsoncpp.git;42e892d96e47b1f6e29844cc705e148ec4856448 \
    third_party/libc++abi/src;${CHROMIUM_GIT}/external/github.com/llvm/llvm-project/libcxxabi.git;9810fb23f6ba666f017c2b67c67de2bcac2b44bd \
    third_party/libjpeg_turbo;${CHROMIUM_GIT}/chromium/deps/libjpeg_turbo.git;e14cbfaa85529d47f9f55b0f104a579c1061f9ad \
    third_party/libvpx/source/libvpx;${CHROMIUM_GIT}/webm/libvpx.git;b84ca9b63730e7d4563573a56a66317eb0087ebf \
    third_party/llvm-libc/src;${CHROMIUM_GIT}/external/github.com/llvm/llvm-project/libc.git;9c3ae3120fe83b998d0498dcc9ad3a56c29fad0c \
    third_party/lss;${CHROMIUM_GIT}/linux-syscall-support.git;ed31caa60f20a4f6569883b2d752ef7522de51e0 \
    third_party/nasm;${CHROMIUM_GIT}/chromium/deps/nasm.git;9f916e90e6fc34ec302573f6ce147e43e33d68ca \
    third_party/protobuf-javascript/src;${CHROMIUM_GIT}/external/github.com/protocolbuffers/protobuf-javascript;28bf5df73ef2f345a936d9cc95d64ba8ed426a53 \
    third_party/zstd/src;${CHROMIUM_GIT}/external/github.com/facebook/zstd.git;f9938c217da17ec3e9dcd2a2d99c5cf39536aeb9 \
"

# The files that "gclient sync" writes from its DEPS file and its toolchain.
COBALT_RUSTC_VERSION = "rustc 1.88.0 4a0969e06dbeaaa43914d2d00b2e843d49aa3886 (4a0969e06dbeaaa43914d2d00b2e843d49aa3886-1-llvmorg-21-init-11777-gfd3fecfc chromium)"
COBALT_GCLIENT_ARGS = "\
build_with_chromium = true; \
    checkout_android = false; \
    checkout_android_prebuilts_build_tools = false; \
    checkout_clang_coverage_tools = false; \
    checkout_cobalt_internal = false; \
    checkout_copybara = false; \
    checkout_glic_e2e_tests = false; \
    checkout_ios_webkit = false; \
    checkout_mutter = false; \
    checkout_nacl = false; \
    checkout_openxr = false; \
    checkout_src_internal = false; \
    checkout_src_internal_infra = false; \
    cros_boards = ""; \
    cros_boards_with_qemu_images = ""; \
    generate_location_tags = true \
"

# Without a source bundle, S is empty until do_fetch_cobalt fills it. Create it
# here, so that unpack does not warn about a missing source directory.
do_unpack:append() {
    bb.utils.mkdirhier(d.getVar("S"))
}

python do_fetch_cobalt() {
    import hashlib
    import os
    import shutil
    import tarfile
    import tempfile
    from bb.fetch2 import runfetchcmd

    if d.getVar("COBALT_SOURCE_URI"):
        return

    repo, revision = d.getVar("COBALT_REPO"), d.getVar("COBALT_REVISION")
    paths = d.getVar("COBALT_PATHS").split()
    deps = [entry.split(";") for entry in d.getVar("COBALT_DEPS").split()]
    # A change of any pin or path makes a new cache file.
    pins = "\n".join([repo, revision, d.getVar("COBALT_COMMITTIME")] + paths
                     + [";".join(dep) for dep in deps])
    cache = os.path.join(d.getVar("DL_DIR"), "cobalt-loader-%s-%s.tar"
                         % (revision[:12], hashlib.sha256(pins.encode()).hexdigest()[:12]))

    def patterns(entries):
        return ["!/" + p[1:] if p.startswith("!") else "/" + p for p in entries]

    def checkout(directory, url, commit, sparse):
        def git(*args):
            import shlex
            runfetchcmd(" ".join(["git"] + [shlex.quote(a) for a in args]), d, workdir=directory)
        os.makedirs(directory, exist_ok=True)
        git("init", "-q")
        git("remote", "add", "origin", url)
        if sparse:
            git("sparse-checkout", "set", "--no-cone", *patterns(sparse))
        # Only this commit, and only the files that are checked out.
        git("fetch", "-q", "--depth=1", "--filter=blob:none", "origin", commit)
        git("checkout", "-q", "--detach", "FETCH_HEAD")

    if not os.path.exists(cache):
        if bb.utils.to_boolean(d.getVar("BB_NO_NETWORK")):
            bb.fatal("BB_NO_NETWORK is set and %s does not exist" % cache)
        with tempfile.TemporaryDirectory(dir=d.getVar("WORKDIR")) as temp:
            src = os.path.join(temp, "src")
            bb.note("Fetching Cobalt %s" % revision)
            checkout(src, repo, revision, paths)
            for dep in deps:
                directory, url, commit = dep[:3]
                bb.note("Fetching %s" % directory)
                clone = os.path.join(temp, "dep")
                checkout(clone, url, commit, dep[3].split(",") if len(dep) > 3 else None)
                shutil.rmtree(os.path.join(clone, ".git"))
                target = os.path.join(src, directory)
                shutil.copytree(clone, target, symlinks=True, dirs_exist_ok=True)
                shutil.rmtree(clone)
            shutil.rmtree(os.path.join(src, ".git"))
            fd, part = tempfile.mkstemp(dir=d.getVar("DL_DIR"), suffix=".part")
            os.close(fd)
            with tarfile.open(part, "w") as archive:
                archive.add(src, arcname="src")
            os.chmod(part, 0o644)
            os.replace(part, cache)

    source = d.getVar("S")
    shutil.rmtree(source, ignore_errors=True)
    with tarfile.open(cache) as archive:
        archive.extractall(d.getVar("UNPACKDIR"), filter="tar")

    # The files that "gclient sync" generates and the build reads.
    def write(name, text):
        path = os.path.join(source, name)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "w") as stream:
            stream.write(text)

    write("build/util/LASTCHANGE", "LASTCHANGE=%s\nLASTCHANGE_YEAR=2026\n" % revision)
    write("build/util/LASTCHANGE.committime", d.getVar("COBALT_COMMITTIME"))
    write("third_party/rust-toolchain/VERSION", d.getVar("COBALT_RUSTC_VERSION") + "\n")
    write("build/config/gclient_args.gni", "".join("%s\n" % line.strip()
                                               for line in d.getVar("COBALT_GCLIENT_ARGS").split(";")))
}
do_fetch_cobalt[network] = "1"
do_fetch_cobalt[vardeps] += "COBALT_RUSTC_VERSION COBALT_GCLIENT_ARGS"
addtask fetch_cobalt after do_unpack before do_patch
