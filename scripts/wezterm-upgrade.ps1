# WezTerm nightly upgrade script (one-click)
# Steps: close WezTerm -> backup old dir -> silent install nightly -> update system PATH -> verify
# Self-elevates via UAC (system PATH modification needs admin).

$ErrorActionPreference = 'Stop'

# ---------- self elevate ----------
$identity  = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = New-Object Security.Principal.WindowsPrincipal($identity)
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "Requesting administrator rights (UAC prompt)..."
    Start-Process powershell.exe -Verb RunAs -ArgumentList @('-NoProfile','-ExecutionPolicy','Bypass','-File',('"' + $PSCommandPath + '"'))
    exit
}

$oldDir    = 'D:\othersoftware\weztermWin\WezTerm'
$backupDir = 'D:\othersoftware\weztermWin\WezTerm-20240203-backup'
$newDir    = 'D:\othersoftware\weztermWin\wezterm-nightly'
$installer = 'F:\BaiduwangpanDownload\Edgdownload\WezTerm-nightly-setup.exe'

Write-Host "=== WezTerm nightly upgrade ==="

if (-not (Test-Path $installer)) {
    Write-Host "ERROR: installer not found: $installer"
    Read-Host 'Press Enter to close'
    exit 1
}

# ---------- 1) close WezTerm ----------
$procs = Get-Process wezterm, wezterm-gui, wezterm-mux-server -ErrorAction SilentlyContinue
if ($procs) {
    Write-Host ("Closing WezTerm ({0} processes)..." -f $procs.Count)
    $procs | Stop-Process -Force
    Start-Sleep -Seconds 3
} else {
    Write-Host "WezTerm is not running."
}

# ---------- 2) backup old dir ----------
if (Test-Path $oldDir) {
    if (Test-Path $backupDir) {
        Write-Host "WARNING: backup already exists, skip rename: $backupDir"
    } else {
        Rename-Item -Path $oldDir -NewName $backupDir
        Write-Host "Old install backed up as: $backupDir"
    }
} else {
    Write-Host "Old dir not found (already backed up?): $oldDir"
}

# ---------- 3) silent install to new dir ----------
if (Test-Path "$newDir\wezterm.exe") {
    Write-Host "New install already present, skip installer: $newDir"
} else {
    Write-Host "Installing nightly (silent) to: $newDir ..."
    # NSIS: /S = silent; /D=<dir> must be the LAST argument, unquoted, no trailing backslash
    $p = Start-Process -FilePath $installer -ArgumentList @('/S', "/D=$newDir") -Wait -PassThru
    Write-Host "Installer exit code: $($p.ExitCode)"
    if ($p.ExitCode -ne 0) {
        Write-Host "ERROR: installer failed."
        Read-Host 'Press Enter to close'
        exit 1
    }
    if (-not (Test-Path "$newDir\wezterm.exe")) {
        Write-Host "ERROR: wezterm.exe not found after install."
        Read-Host 'Press Enter to close'
        exit 1
    }
    Write-Host "Install OK."
}

# ---------- 4) update system PATH (old entry -> new dir) ----------
$machinePath = [Environment]::GetEnvironmentVariable('Path', 'Machine')
$entries     = $machinePath -split ';'
$hasOld      = @($entries | Where-Object { $_ -ieq $oldDir }).Count
$hasNew      = @($entries | Where-Object { $_ -ieq $newDir }).Count

if ($hasOld -gt 0) {
    $newPath = ($entries | ForEach-Object { if ($_ -ieq $oldDir) { $newDir } else { $_ } }) -join ';'
    [Environment]::SetEnvironmentVariable('Path', $newPath, 'Machine')
    Write-Host "System PATH updated: '$oldDir' -> '$newDir'"
} elseif ($hasNew -gt 0) {
    Write-Host "System PATH already points to the new dir."
} else {
    Write-Host "NOTE: no wezterm entry found in system PATH; PATH unchanged."
}

# ---------- 5) verify ----------
Write-Host "=== Verifying ==="
& "$newDir\wezterm.exe" --version

Write-Host ""
Write-Host "Done. Your config (C:\Users\mawei\.config\wezterm) is untouched."
Write-Host "Start 'WezTerm' from the Start Menu, then run 'wezterm --version' in a NEW tab to confirm PATH."
Read-Host 'Press Enter to close'
