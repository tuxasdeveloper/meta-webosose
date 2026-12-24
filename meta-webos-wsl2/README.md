meta-webos-wsl2
===============

webOS OSE changes for running the image as a Windows Subsystem for Linux 2
(WSL2) distro. The machine, the WSL settings and the Mesa D3D12 driver come
from the BSP layer `meta-wsl2`; this layer holds only what webOS needs on top.
Every change uses the `wsl2` override, so other machines are not affected.

| Recipe | Change |
|---|---|
| weston | Adds the Wayland backend, so that the compositor runs as a window on the WSLg desktop, and the `--fit-window` option: webOS keeps its 1920x1080 screen, scaled to the window. F11 switches to fullscreen. |
| weston-webos-shell | `/etc/surface-manager.d/weston.env` selects the Wayland backend and the WSLg socket. |
| auto-luna-surface-manager | Only with `WEBOS_SURFACE_MANAGER = "qt"`. The compositor runs as a window on the WSLg desktop (`wayland-egl` platform). Its own socket keeps the webOS name `wayland-0`; `WAYLAND_DISPLAY` points at the WSLg socket. |
| qtwayland | Only with `WEBOS_SURFACE_MANAGER = "qt"`. Keeps the stock Qt Wayland client plugins in `/usr/lib/plugins-wsl2` for the compositor only (meta-webos deletes them, as the webOS plugin uses the same keys) and adds xdg-shell, which WSLg needs. |
| webos-initscripts | Services find the Windows GPU libraries in `/usr/lib/wsl/lib`. |
| connman-conf | connman leaves `eth0` to WSL. |

Build
-----

Add `meta-wsl2` and `meta-webos-wsl2` to `bblayers.conf`, then:

    MACHINE=wsl2 bitbake webos-image

The result is `deploy/images/wsl2/webos-image-qemux86-64.tar.gz`.

Install on Windows
------------------

The build also deploys `setup-webos-wsl.ps1` next to the image tarball. Copy
both to Windows and run, in PowerShell:

    powershell -ExecutionPolicy Bypass -File .\setup-webos-wsl.ps1

Add `-Force` to replace an existing `webOS` distribution (it is exported to a
backup tar first unless `-NoBackup`). On WSL 2.4.4 and later the script uses
`wsl --install --from-file`, which reads `/etc/wsl-distribution.conf` from the
image (recipe `webos-wsl-distribution`) to create the Start menu shortcut with
the webOS OSE icon and a Windows Terminal profile. Older WSL falls back to
`wsl --import`, and the script creates the shortcut and profile itself. It
checks that systemd is PID 1 (`/etc/wsl.conf`) and that the GPU and webOS
services are up, and adds a "webOS OSE (GUI)" shortcut that keeps the
distribution running so the webOS window stays open on the Windows desktop.

By hand:

    wsl --update
    wsl --import webOS C:\WSL\webOS webos-image-qemux86-64.tar.gz
    wsl -d webOS
