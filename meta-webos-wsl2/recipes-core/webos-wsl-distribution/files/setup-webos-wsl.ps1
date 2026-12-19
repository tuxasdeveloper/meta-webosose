<#
.SYNOPSIS
    Installs the webOS OSE WSL2 image as a WSL distribution, with systemd,
    a Start menu icon and a Windows Terminal profile.

.DESCRIPTION
    Run it from PowerShell on Windows, next to webos-image-qemux86-64.tar.gz
    (or pass -Image). It:
      1. checks WSL, WSLg and the WSL version;
      2. replaces an existing distribution of the same name only with -Force
         (and exports it first unless -NoBackup);
      3. installs the image with "wsl --install --from-file" on WSL 2.4.4 and
         later, which reads /etc/wsl-distribution.conf in the image and creates
         the Start menu shortcut with the webOS OSE icon and the Windows
         Terminal profile; on older WSL it falls back to "wsl --import" and
         creates the shortcut and profile itself;
      4. makes sure systemd is PID 1 (/etc/wsl.conf [boot] systemd=true);
      5. adds a "webOS OSE (GUI)" Start menu shortcut that keeps the
         distribution running so the webOS window stays open;
      6. checks the GPU (/dev/dxg) and the webOS services.

.EXAMPLE
    .\setup-webos-wsl.ps1
.EXAMPLE
    .\setup-webos-wsl.ps1 -Image D:\images\webos-image-qemux86-64.tar.gz -Force
#>
[CmdletBinding()]
param(
    [string]$Image,
    [string]$Name = "webOS",
    [string]$Location = "C:\WSL\webOS",
    [switch]$Force,
    [switch]$NoBackup,
    [switch]$NoGuiShortcut
)

$ErrorActionPreference = "Stop"

function Write-Step([string]$Text) { Write-Host "==> $Text" -ForegroundColor Cyan }
function Write-Ok([string]$Text)   { Write-Host "    $Text" -ForegroundColor Green }
function Write-Warn2([string]$Text) { Write-Host "    $Text" -ForegroundColor Yellow }

# wsl.exe writes UTF-16; drop the NUL bytes PowerShell 5.1 leaves in.
# Arguments go in an array so that PowerShell passes them through unchanged.
# Commands run inside the distribution must not contain double quotes:
# PowerShell 5.1 does not escape them for native programs.
function Invoke-Wsl([string[]]$WslArgs) {
    # PowerShell 5.1 turns redirected stderr lines into errors; with "Stop"
    # they would end the script, so judge success by the exit code instead.
    $ErrorActionPreference = "Continue"
    $out = & wsl.exe @WslArgs 2>&1
    $code = $LASTEXITCODE
    $text = (($out | ForEach-Object { "$_" }) -join "`n") -replace "`0", ""
    return [pscustomobject]@{ Code = $code; Text = $text.Trim() }
}

function Invoke-InDistro([string]$Command) {
    $result = Invoke-Wsl @('-d', $Name, '-u', 'root', '--exec', '/bin/sh', '-c', $Command)
    # WSL can prepend host warnings even when the command returns valid output.
    $output = ($result.Text -replace '(?m)^wsl:.*(?:\n|$)', '').Trim()
    if ($output -or $result.Code -eq 0) { $result.Text = $output }
    return $result
}

# --- 1. WSL checks ---------------------------------------------------------
Write-Step "Checking WSL"
if (-not (Get-Command wsl.exe -ErrorAction SilentlyContinue)) {
    throw "wsl.exe not found. Install WSL first: wsl --install --no-distribution"
}
$ver = Invoke-Wsl @('--version')
$wslVersion = $null
if ($ver.Code -eq 0 -and $ver.Text -match 'WSL[^\r\n\d]*?(\d+)\.(\d+)\.(\d+)') {
    $wslVersion = [version]"$($Matches[1]).$($Matches[2]).$($Matches[3])"
    Write-Ok "WSL $wslVersion"
} else {
    Write-Warn2 "Could not read the WSL version (old inbox WSL?). Run: wsl --update"
}
if ($ver.Text -match 'WSLg[^\r\n\d]*?(\d+\.\d+\.\d+)') { Write-Ok "WSLg $($Matches[1])" }
else { Write-Warn2 "WSLg not reported: the webOS window needs WSLg (wsl --update)" }
$modernInstall = $wslVersion -and ($wslVersion -ge [version]"2.4.4")

# --- 2. Find the image -----------------------------------------------------
Write-Step "Finding the image"
if (-not $Image) {
    $search = @($PSScriptRoot, (Get-Location).Path, $env:USERPROFILE, "$env:USERPROFILE\Downloads") |
        Where-Object { $_ } | Select-Object -Unique
    $found = foreach ($dir in $search) {
        Get-ChildItem -Path $dir -File -ErrorAction SilentlyContinue |
            Where-Object { $_.Name -like "webos-image*.tar.gz" -or $_.Name -like "webos-image*.wsl" }
    }
    $pick = $found | Sort-Object LastWriteTime -Descending | Select-Object -First 1
    if (-not $pick) { throw "No webos-image*.tar.gz found. Pass -Image <path>." }
    $Image = $pick.FullName
}
$Image = (Resolve-Path $Image).Path
Write-Ok "$Image ($([math]::Round((Get-Item $Image).Length / 1MB)) MB)"

# --- 3. Existing distribution ----------------------------------------------
Write-Step "Checking for an existing '$Name' distribution"
$list = Invoke-Wsl @('--list', '--quiet')
$existing = $list.Text -split "`n" | ForEach-Object { $_.Trim() } | Where-Object { $_ -eq $Name }
if ($existing) {
    if (-not $Force) {
        throw "'$Name' is already installed. Re-run with -Force to replace it (it is exported first unless -NoBackup), or pick another -Name."
    }
    if (-not $NoBackup) {
        $backup = Join-Path (Split-Path $Location -Parent) ("$Name-backup-" + (Get-Date -Format "yyyyMMdd-HHmmss") + ".tar")
        Write-Ok "Exporting the current '$Name' to $backup"
        $r = Invoke-Wsl @('--export', $Name, $backup)
        if ($r.Code -ne 0) { throw "Export failed: $($r.Text)" }
    }
    Write-Ok "Unregistering the current '$Name'"
    $r = Invoke-Wsl @('--unregister', $Name)
    if ($r.Code -ne 0) { throw "Unregister failed: $($r.Text)" }
} else {
    Write-Ok "none"
}

# --- 4. Install ------------------------------------------------------------
Write-Step "Installing '$Name' to $Location"
New-Item -ItemType Directory -Force -Path $Location | Out-Null
$installed = $false
if ($modernInstall) {
    # A .wsl file is the same gzip tarball under another name.
    $wslFile = $Image
    if ($Image -notlike "*.wsl") {
        $wslFile = Join-Path $env:TEMP ("webos-" + [guid]::NewGuid().ToString("N") + ".wsl")
        Copy-Item $Image $wslFile
    }
    $r = Invoke-Wsl @('--install', '--from-file', $wslFile, '--name', $Name, '--location', $Location, '--no-launch')
    if ($wslFile -ne $Image) { Remove-Item $wslFile -ErrorAction SilentlyContinue }
    if ($r.Code -eq 0) {
        $installed = $true
        Write-Ok "Installed with wsl --install (Start menu icon and Terminal profile come from the image)"
    } else {
        Write-Warn2 "wsl --install --from-file failed, falling back to wsl --import: $($r.Text)"
    }
}
if (-not $installed) {
    $r = Invoke-Wsl @('--import', $Name, $Location, $Image, '--version', '2')
    if ($r.Code -ne 0) { throw "wsl --import failed: $($r.Text)" }
    Write-Ok "Imported with wsl --import"
}

# --- 5. systemd ------------------------------------------------------------
Write-Step "Checking systemd"
$pid1 = (Invoke-InDistro "cat /proc/1/comm").Text
if ($pid1 -ne "systemd") {
    Write-Warn2 "PID 1 is '$pid1': enabling systemd in /etc/wsl.conf"
    $fix = @'
f=/etc/wsl.conf; touch $f; if grep -q '^\[boot\]' $f; then sed -i '/^\[boot\]/,/^\[/{/^systemd=/d}' $f; sed -i '/^\[boot\]/a systemd=true' $f; else printf '\n[boot]\nsystemd=true\n' >> $f; fi
'@
    Invoke-InDistro $fix.Trim() | Out-Null
    Invoke-Wsl @('--terminate', $Name) | Out-Null
    $pid1 = (Invoke-InDistro "cat /proc/1/comm").Text
}
if ($pid1 -eq "systemd") { Write-Ok "systemd is PID 1" } else { throw "systemd did not start (PID 1 is '$pid1')" }

$state = ""
for ($i = 0; $i -lt 30; $i++) {
    $state = (Invoke-InDistro "systemctl is-system-running 2>/dev/null").Text
    if ($state -in @("running", "degraded")) { break }
    Start-Sleep -Seconds 2
}
Write-Ok "System state: $state"
if ($state -eq "degraded") {
    $failed = (Invoke-InDistro "systemctl --failed --no-legend --plain 2>/dev/null").Text
    if ($failed) { Write-Warn2 "Failed units:`n$failed" }
}

# --- 6. Shortcuts ----------------------------------------------------------
# Copy the icon out of the distribution for the shortcuts made here.
$icon = Join-Path $Location "webosose.ico"
try {
    Copy-Item -LiteralPath "\\wsl$\$Name\usr\lib\wsl\webosose.ico" -Destination $icon -Force
} catch {
    Write-Warn2 "Could not copy the icon out of the distribution: shortcuts use the default icon"
    $icon = $null
}
$programs = [Environment]::GetFolderPath("Programs")
$wslExe = Join-Path $env:SystemRoot "System32\wsl.exe"
$shell = New-Object -ComObject WScript.Shell

if (-not $installed) {
    Write-Step "Creating the Start menu shortcut and Terminal profile"
    $lnk = $shell.CreateShortcut((Join-Path $programs "$Name.lnk"))
    $lnk.TargetPath = $wslExe
    $lnk.Arguments = "-d $Name"
    if ($icon) { $lnk.IconLocation = $icon }
    $lnk.Save()
    Write-Ok "Start menu: $Name"

    $fragDir = Join-Path $env:LOCALAPPDATA "Microsoft\Windows Terminal\Fragments\webOS OSE"
    New-Item -ItemType Directory -Force -Path $fragDir | Out-Null
    $termProfile = [ordered]@{ name = $Name; commandline = "wsl.exe -d $Name"; startingDirectory = "~" }
    if ($icon) { $termProfile.icon = $icon }
    @{ profiles = @($termProfile) } | ConvertTo-Json -Depth 4 |
        Set-Content -Encoding UTF8 (Join-Path $fragDir "webos.json")
    Write-Ok "Windows Terminal profile: $Name"
}

if (-not $NoGuiShortcut) {
    # WSL stops a distribution shortly after its last session closes, and the
    # webOS window goes with it. This shortcut keeps a minimized session open.
    Write-Step "Creating the 'webOS OSE (GUI)' shortcut"
    $gui = $shell.CreateShortcut((Join-Path $programs "webOS OSE (GUI).lnk"))
    $gui.TargetPath = $wslExe
    $gui.Arguments = "-d $Name -u root --exec /bin/sh -c `"while :; do sleep 3600; done`""
    $gui.WindowStyle = 7
    $gui.Description = "Start webOS OSE in WSLg. Close the minimized window to stop it."
    if ($icon) { $gui.IconLocation = $icon }
    $gui.Save()
    Write-Ok "Start menu: webOS OSE (GUI)"
}

# --- 7. Health check -------------------------------------------------------
Write-Step "Checking the GPU, WSLg and webOS services"
$checks = @(
    @{ What = "GPU device /dev/dxg";       Cmd = "test -c /dev/dxg" },
    @{ What = "WSL D3D12 libraries";       Cmd = "test -e /usr/lib/wsl/lib/libd3d12.so" },
    @{ What = "WSLg Wayland socket";       Cmd = "test -S /mnt/wslg/runtime-dir/wayland-0" },
    @{ What = "surface-manager-daemon";    Cmd = "systemctl is-active --quiet surface-manager-daemon" },
    @{ What = "webapp-mgr";                Cmd = "systemctl is-active --quiet webapp-mgr" }
)
foreach ($c in $checks) {
    $r = Invoke-InDistro $c.Cmd
    if ($r.Code -eq 0) { Write-Ok "OK    $($c.What)" } else { Write-Warn2 "FAIL  $($c.What)" }
}
$gpu = Invoke-InDistro 'p=$(systemctl show -p MainPID --value surface-manager-daemon); grep -q libigd12umd64.so /proc/$p/maps 2>/dev/null && echo intel; grep -q libd3d12core.so /proc/$p/maps 2>/dev/null && echo d3d12'
if ($gpu.Text -match "d3d12") { Write-Ok "Compositor renders with D3D12 $(if ($gpu.Text -match 'intel') { '(Intel)' })" }
else { Write-Warn2 "Compositor is not using D3D12 (software rendering)" }

Write-Host ""
Write-Host "Done. Start webOS from the Start menu ('webOS OSE (GUI)'), or run: wsl -d $Name" -ForegroundColor Green
