# Copyright (c) 2022-2026 LG Electronics, Inc.

SUMMARY = "TensorFlow Lite CPP Library"
# Bundled into the library: XNNPACK, cpuinfo, pthreadpool (BSD), farmhash, FP16 (MIT), eigen (MPL-2.0)
LICENSE = "Apache-2.0 & BSD-2-Clause & BSD-3-Clause & MIT & MPL-2.0"

LIC_FILES_CHKSUM = "file://LICENSE;md5=4158a261ca7f2525513e31ba9c50ae98"

BRANCH = "r${@oe.utils.trim_version('${PV}', 2)}"

SRCREV_FORMAT = "tensorflow"
# Matches v${PV} tag
SRCREV_tensorflow = "b3c3b32d1f3d78ea64e375cf9cd344119e5a4120"

# The pins below match tensorflow/lite/tools/cmake/modules/*.cmake of v${PV}
# (and XNNPACK's cmake/Download*.cmake for pthreadpool and KleidiAI).
# abseil-cpp, flatbuffers and protobuf come from the system instead.
SRCREV_cpuinfo = "8ce83db858065145192c97af90cb668ad72a12e9"
SRCREV_egl-headers = "649981109e263b737e7735933c90626c29a306f2"
SRCREV_eigen = "ea13a98decd497a8c5588fb5de71b57bcf10d864"
# v1.0
SRCREV_fft2d = "c6fd2dd6d21397baa6653139d31d84540d5449a2"
SRCREV_farmhash = "0d859a811870d10f53a594927d0d0b97573ad06d"
SRCREV_fp16 = "0a92994d729ff76a58f692d3028ca1b64b145d91"
# pthreadpool fetches FXdiv from master
SRCREV_fxdiv = "63058eff77e11aa15bf531df5dd34395ec3017c8"
SRCREV_gemmlowp = "16e8662c34917be0065110bfcd9cc27d30f52fdf"
SRCREV_kleidiai = "4bc7bd457930de119f8b826ecfdebfbd9c08cf8c"
SRCREV_ml-dtypes = "00d98cd92ade342fef589c0470379abb27baebe9"
SRCREV_neon2sse = "a15b489e1222b2087007546b4912e21293ea86ff"
SRCREV_opencl-headers = "dcd5bede6859d26833cd85f0d6bbcee7382dc9b3"
SRCREV_opengl-headers = "0cb0880d91581d34f96899c86fc1bf35627b4b81"
SRCREV_pthreadpool = "15a6644ba1c45f1acc16ac1e883efc3e56c6bed2"
SRCREV_ruy = "3286a34cc8de6149ac6844107dfdffac91531e72"
SRCREV_vulkan-headers = "32c07c0c5334aea069e518206d75e002ccd85389"
SRCREV_xnnpack = "d89ef6669a14db203b3b7935b1b3862cb63fb6df"

DEPS_DIR = "oe-deps"

SRC_URI += " \
    git://github.com/tensorflow/tensorflow.git;branch=${BRANCH};protocol=https;name=tensorflow \
    git://github.com/pytorch/cpuinfo;nobranch=1;protocol=https;destsuffix=${BP}/${DEPS_DIR}/cpuinfo;name=cpuinfo \
    git://github.com/KhronosGroup/EGL-Registry;nobranch=1;protocol=https;destsuffix=${BP}/${DEPS_DIR}/egl_headers;name=egl-headers \
    git://gitlab.com/libeigen/eigen;nobranch=1;protocol=https;destsuffix=${BP}/${DEPS_DIR}/eigen;name=eigen \
    git://github.com/google/farmhash;nobranch=1;protocol=https;destsuffix=${BP}/${DEPS_DIR}/farmhash;name=farmhash \
    git://github.com/petewarden/OouraFFT;nobranch=1;protocol=https;destsuffix=${BP}/${DEPS_DIR}/fft2d;name=fft2d \
    git://github.com/Maratyszcza/FP16;nobranch=1;protocol=https;destsuffix=${BP}/${DEPS_DIR}/fp16_headers;name=fp16 \
    git://github.com/Maratyszcza/FXdiv;nobranch=1;protocol=https;destsuffix=${BP}/${DEPS_DIR}/fxdiv;name=fxdiv \
    git://github.com/google/gemmlowp;nobranch=1;protocol=https;destsuffix=${BP}/${DEPS_DIR}/gemmlowp;name=gemmlowp \
    git://gitlab.arm.com/kleidi/kleidiai.git;nobranch=1;protocol=https;destsuffix=${BP}/${DEPS_DIR}/kleidiai;name=kleidiai \
    git://github.com/jax-ml/ml_dtypes;nobranch=1;protocol=https;destsuffix=${BP}/${DEPS_DIR}/ml_dtypes;name=ml-dtypes \
    git://github.com/intel/ARM_NEON_2_x86_SSE;nobranch=1;protocol=https;destsuffix=${BP}/${DEPS_DIR}/neon2sse;name=neon2sse \
    git://github.com/KhronosGroup/OpenCL-Headers;nobranch=1;protocol=https;destsuffix=${BP}/${DEPS_DIR}/opencl_headers;name=opencl-headers \
    git://github.com/KhronosGroup/OpenGL-Registry;nobranch=1;protocol=https;destsuffix=${BP}/${DEPS_DIR}/opengl_headers;name=opengl-headers \
    git://github.com/google/pthreadpool;nobranch=1;protocol=https;destsuffix=${BP}/${DEPS_DIR}/pthreadpool;name=pthreadpool \
    git://github.com/google/ruy;nobranch=1;protocol=https;destsuffix=${BP}/${DEPS_DIR}/ruy;name=ruy \
    git://github.com/KhronosGroup/Vulkan-Headers;nobranch=1;protocol=https;destsuffix=${BP}/${DEPS_DIR}/vulkan_headers;name=vulkan-headers \
    git://github.com/google/XNNPACK;nobranch=1;protocol=https;destsuffix=${BP}/${DEPS_DIR}/xnnpack;name=xnnpack \
    file://0001-enable-nnapi-delegate.patch \
    file://0002-opencl_wrapper-dlopen-libOpenCL.so.1-instead-of-libO.patch \
    file://0003-gpu-delegate-CPU-fallback-percentage-and-PyTorch-con.patch \
    file://0004-Pass-the-RNN-nodes-not-checking-if-it-iss-half_pixel.patch \
    file://0005-lite-allow-building-the-GPU-delegate-with-only-the-O.patch \
    file://0006-generated-flatbuffer-headers-accept-newer-25.x-flatb.patch \
    file://0007-lite-add-TFLITE_BUILD_SHARED_LIB-option.patch \
    file://0008-gpu-delegate-use-the-GPU-status-macros-instead-of-ab.patch \
"

inherit cmake python3native

DEPENDS += " \
    abseil-cpp \
    flatbuffers \
    flatbuffers-native \
    protobuf \
    protobuf-native \
    python3-native \
"

RDEPENDS:${PN} = " \
    ${@bb.utils.contains('MACHINE_FEATURES', 'webos-nnapi', '${MLPREFIX}webos-nnruntime', '', d)} \
"

ARM_INSTRUCTION_SET = "arm"

do_generate_toolchain_file:append:arm() {
    # XNNPACK does not recognize this when CMAKE_SYSTEM_PROCESSOR is arm.
    # Instead, you need to change it to armv7.
    sed -i 's:CMAKE_SYSTEM_PROCESSOR arm:CMAKE_SYSTEM_PROCESSOR armv7:g' ${WORKDIR}/toolchain.cmake
}

# tensorflow-lite and XNNPACK add their own -march flags per microkernel
# (e.g. -march=armv8.2-a+fp16+dotprod), which conflict with -mcpu from
# TUNE_CCARGS:
# rpi4: cc1: warning: switch '-mcpu=cortex-a72' conflicts with '-march=armv8.2-a+fp16+dotprod' switch
# and the assembler then rejects the fp16 microkernels.
MCPU_OPTS_TO_REMOVE = "-mcpu=cortex-a72+crc+crypto -mcpu=cortex-a72 -mcpu=cortex-a53+crc -mcpu=cortex-a53 -mcpu=cortex-a72+crc"
TUNE_CCARGS:remove = "${MCPU_OPTS_TO_REMOVE}"

OECMAKE_SOURCEPATH = "${S}/tensorflow/lite"

PACKAGECONFIG ?= "xnnpack"
PACKAGECONFIG += "${@bb.utils.contains('COMBINED_FEATURES', 'webos-gpu-delegate', 'gpu', '', d)}"
PACKAGECONFIG += "${@bb.utils.contains('MACHINE_FEATURES', 'webos-gl-backend', bb.utils.contains_any('DISTRO_FEATURES', 'vulkan opengl', 'gl-backend', '', d), '', d)}"
PACKAGECONFIG += "${@bb.utils.contains('MACHINE_FEATURES', 'webos-nnapi', 'nnapi', '', d)}"

PACKAGECONFIG[xnnpack] = "-DTFLITE_ENABLE_XNNPACK=ON,-DTFLITE_ENABLE_XNNPACK=OFF"
PACKAGECONFIG[gpu] = "-DTFLITE_ENABLE_GPU=ON,-DTFLITE_ENABLE_GPU=OFF"
PACKAGECONFIG[gl-backend] = "-DTFLITE_ENABLE_GPU_GL_ONLY=ON, -DTFLITE_ENABLE_GPU_GL_ONLY=OFF, virtual/egl virtual/libgles2"
PACKAGECONFIG[nnapi] = "-DTFLITE_ENABLE_NNAPI=ON,-DTFLITE_ENABLE_NNAPI=OFF"

# The CMake build fetches its dependencies with FetchContent in do_configure.
# Point every one of them at the copy fetched by bitbake instead, and fail
# rather than download anything.
DEPS = "${S}/${DEPS_DIR}"
EXTRA_OECMAKE += " \
    -DFETCHCONTENT_FULLY_DISCONNECTED=ON \
    -DFETCHCONTENT_SOURCE_DIR_CPUINFO=${DEPS}/cpuinfo \
    -DFETCHCONTENT_SOURCE_DIR_EGL_HEADERS=${DEPS}/egl_headers \
    -DFETCHCONTENT_SOURCE_DIR_EIGEN=${DEPS}/eigen \
    -DFETCHCONTENT_SOURCE_DIR_FARMHASH=${DEPS}/farmhash \
    -DFETCHCONTENT_SOURCE_DIR_FFT2D=${DEPS}/fft2d \
    -DFETCHCONTENT_SOURCE_DIR_FP16_HEADERS=${DEPS}/fp16_headers \
    -DFETCHCONTENT_SOURCE_DIR_GEMMLOWP=${DEPS}/gemmlowp \
    -DFETCHCONTENT_SOURCE_DIR_ML_DTYPES=${DEPS}/ml_dtypes \
    -DFETCHCONTENT_SOURCE_DIR_NEON2SSE=${DEPS}/neon2sse \
    -DFETCHCONTENT_SOURCE_DIR_OPENCL_HEADERS=${DEPS}/opencl_headers \
    -DFETCHCONTENT_SOURCE_DIR_OPENGL_HEADERS=${DEPS}/opengl_headers \
    -DFETCHCONTENT_SOURCE_DIR_RUY=${DEPS}/ruy \
    -DFETCHCONTENT_SOURCE_DIR_VULKAN_HEADERS=${DEPS}/vulkan_headers \
    -DFETCHCONTENT_SOURCE_DIR_XNNPACK=${DEPS}/xnnpack \
    -DPTHREADPOOL_SOURCE_DIR=${DEPS}/pthreadpool \
    -DFXDIV_SOURCE_DIR=${DEPS}/fxdiv \
    -DFP16_SOURCE_DIR=${DEPS}/fp16_headers \
    -DPTHREADPOOL_BUILD_TESTS=OFF \
    -DPTHREADPOOL_BUILD_BENCHMARKS=OFF \
    -DTENSORFLOW_SOURCE_DIR=${S} \
    -DKLEIDIAI_SOURCE_DIR=${DEPS}/kleidiai \
    -DXNNPACK_BUILD_TESTS=OFF \
    -DXNNPACK_BUILD_BENCHMARKS=OFF \
    -DTFLITE_HOST_TOOLS_DIR=${STAGING_BINDIR_NATIVE} \
    -DProtobuf_PROTOC_EXECUTABLE=${STAGING_BINDIR_NATIVE}/protoc \
    -DCMAKE_FIND_PACKAGE_PREFER_CONFIG=ON \
    -DCMAKE_FIND_PACKAGE_TARGETS_GLOBAL=ON \
    -DCMAKE_POSITION_INDEPENDENT_CODE=ON \
    -DPython_EXECUTABLE=${PYTHON} \
"

do_configure:prepend() {
    # Use the system abseil-cpp, flatbuffers and protobuf (their CMake
    # config files) instead of the modules that fetch and build them.
    rm -f ${OECMAKE_SOURCEPATH}/tools/cmake/modules/Findabsl.cmake \
          ${OECMAKE_SOURCEPATH}/tools/cmake/modules/FindFlatBuffers.cmake \
          ${OECMAKE_SOURCEPATH}/tools/cmake/modules/FindProtobuf.cmake
    # The OpenGL and EGL registries have no license file in their repos: CMake
    # would download the Apache-2.0 text named by their LICENSE_URL.
    for h in opengl_headers egl_headers; do
        cp ${COMMON_LICENSE_DIR}/Apache-2.0 ${DEPS}/$h/${h}_LICENSE.txt
    done
    # The static libflatbuffers.a is not built as PIC: link the shared one.
    sed -i 's/flatbuffers::flatbuffers$/flatbuffers::flatbuffers_shared/' ${OECMAKE_SOURCEPATH}/CMakeLists.txt
}

# Some switch statements over enums end without a return.
CXXFLAGS += "-Wno-error=return-type"

# With __ARM_FEATURE_DOTPROD (e.g. -mcpu=cortex-a76+crypto) the optimized
# depthwise conv kernels mix int8x8_t and int32x2_t:
# tensorflow/lite/kernels/internal/optimized/depthwiseconv_3x3_filter_common.h: error: cannot convert '__Int32x2_t' to 'int8x8_t'
CXXFLAGS:append:aarch64 = " -flax-vector-conversions"
