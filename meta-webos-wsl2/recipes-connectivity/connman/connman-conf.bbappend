EXTENDPRAUTO:append:wsl2 = "weboswsl2-1"

# WSL2 sets up eth0 itself; connman must leave it alone
do_install:append:wsl2() {
    echo "NetworkInterfaceBlacklist = eth,lo,usb" >> ${D}${sysconfdir}/connman/main.conf
}
