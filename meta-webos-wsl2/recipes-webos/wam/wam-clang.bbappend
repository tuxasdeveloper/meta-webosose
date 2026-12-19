RDEPENDS:${PN}:append:wsl2 = " webos-wsl-gpu-config"

install_units:append:wsl2() {
    script=${D}${systemd_system_unitdir}/scripts/webapp-mgr.sh
    sed -i \
        -e '/^[[:space:]]*--disable-gpu-rasterization[[:space:]]/d' \
        -e '/^exec \$WAM_EXE_PATH /s/$/ --use-gl=egl --enable-gpu-rasterization/' \
        "$script"

    # Chromium needs the system bus until WebAppMgr has stopped.
    unit_dir=${D}${systemd_system_unitdir}/webapp-mgr.service.d
    install -d "$unit_dir"
    printf '%s\n' '[Unit]' 'After=dbus.service' > "$unit_dir/60-wsl-shutdown.conf"
}
