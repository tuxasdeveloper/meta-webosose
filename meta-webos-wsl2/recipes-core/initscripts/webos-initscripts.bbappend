EXTENDPRAUTO:append:wsl2 = "weboswsl2-1"

# WSL2: let every service find the Windows GPU libraries for Mesa's d3d12 driver
do_install:append:wsl2() {
    echo "DefaultEnvironment=LD_LIBRARY_PATH=/usr/lib/wsl/lib" >> \
        ${D}${sysconfdir}/systemd/system.conf.d/webos-global.conf
}
