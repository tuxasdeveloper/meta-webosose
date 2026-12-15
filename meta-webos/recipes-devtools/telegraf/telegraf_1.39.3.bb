# Copyright (c) 2022-2025 LG Electronics, Inc.

HOMEPAGE = "https://github.com/influxdata/telegraf"
SUMMARY = "Telegraf is the open source server agent to help you collect metrics from your stacks, sensors, and systems."
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://src/${GO_IMPORT}/LICENSE;md5=fe53cff8eef1afa881ea0e6325071ecd"

# 1.39 is the newest release series that builds with Go 1.26 (1.40 needs Go 1.27).
SRCREV = "eb37a442fe17694caabb7b83146d81dcd245f717"
SRC_URI = "git://github.com/influxdata/telegraf.git;protocol=https;branch=release-1.39;destsuffix=${GO_SRCURI_DESTSUFFIX} \
    file://telegraf.conf \
"

GO_IMPORT = "import"

inherit goarch
inherit go

# Only the plugins com.webos.service.sdkagent and its dashboard use are built
# in (telegraf's "custom" build tags replace the old patches that commented
# the other plugins out of plugins/*/all/all.go).
TELEGRAF_PLUGINS = "\
    inputs.cpu inputs.disk inputs.diskio inputs.interrupts inputs.kernel \
    inputs.linux_sysctl_fs inputs.mem inputs.net inputs.netstat \
    inputs.processes inputs.procstat inputs.socket_listener inputs.swap \
    inputs.system \
    outputs.influxdb \
    parsers.influx serializers.influx \
"

# Release builds of telegraf are pure Go (CGO_ENABLED=0) too.
CGO_ENABLED = "0"

GO_EXTRA_LDFLAGS += "-w -X github.com/influxdata/telegraf/internal.Version=${PV}"

# Go modules are downloaded from the module proxy while compiling.
do_compile[network] = "1"

do_compile() {
    export GOPATH="${S}/src"
    export GOTOOLCHAIN="local"
    cd ${S}/src/${GO_IMPORT}
    ${GO} build ${GOBUILDFLAGS} \
        -tags "custom,${@','.join(d.getVar('TELEGRAF_PLUGINS').split())}" \
        -o ${B}/telegraf ./cmd/telegraf

    # Golang forces permissions to 0500 on directories and 0400 on files in
    # the module cache which prevents us from easily cleaning up the build
    # directory. Let's just fix the permissions here so we don't have to
    # hack the clean tasks.
    chmod -R u+w ${S}/src/pkg/mod
}

do_install() {
    install -d ${D}${bindir}
    install -m 0755 ${B}/telegraf ${D}${bindir}/

    # Run as root with the configuration owned by com.webos.service.sdkagent
    install -d ${D}${systemd_system_unitdir}
    sed -e 's/^User=telegraf/User=root/' \
        -e 's#/etc/telegraf/telegraf.conf#${localstatedir}/lib/com.webos.service.sdkagent/telegraf/telegraf.conf#' \
        -e 's#/etc/telegraf/telegraf.d#${localstatedir}/lib/com.webos.service.sdkagent/telegraf/telegraf.d#' \
        ${S}/src/${GO_IMPORT}/scripts/telegraf.service > ${D}${systemd_system_unitdir}/telegraf.service
    chmod 0644 ${D}${systemd_system_unitdir}/telegraf.service

    install -d ${D}${localstatedir}/logrotate.d
    install -d ${D}${localstatedir}/lib/com.webos.service.sdkagent/telegraf/telegraf.d
    install -m 0644 ${UNPACKDIR}/telegraf.conf ${D}${localstatedir}/lib/com.webos.service.sdkagent/telegraf/
}

inherit systemd
SYSTEMD_SERVICE:${PN} = "telegraf.service"
SYSTEMD_AUTO_ENABLE:${PN} = "disable"
