# ============================================================
# Install Notepad++ - System Wide
# Azure Image Builder / Windows 11 Enterprise Multi-Session
# ============================================================

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

# ------------------------------------------------------------
# Configuration
# ------------------------------------------------------------

$AppName = "Notepad++"
$AppVersion = "8.9.9"

$InstallerUrl = "https://<storageaccount>.blob.core.windows.net/installers/npp.8.9.9.Installer.x64.msi"

$TempFolder = "C:\Windows\Temp\NotepadPlusPlus"
$InstallerPath = Join-Path $TempFolder "npp.8.9.9.Installer.x64.msi"
$LogPath = "C:\Windows\Temp\NotepadPlusPlus-Install.log"

# ------------------------------------------------------------
# Create temporary directory
# ------------------------------------------------------------

New-Item `
    -Path $TempFolder `
    -ItemType Directory `
    -Force | Out-Null

# ------------------------------------------------------------
# Download installer
# ------------------------------------------------------------

Write-Output "Downloading $AppName version $AppVersion..."

Invoke-WebRequest `
    -Uri $InstallerUrl `
    -OutFile $InstallerPath `
    -UseBasicParsing

if (-not (Test-Path $InstallerPath)) {
    throw "Notepad++ installer download failed."
}

# ------------------------------------------------------------
# Install Notepad++ system-wide
# ------------------------------------------------------------

Write-Output "Installing $AppName..."

$Arguments = @(
    "/i"
    "`"$InstallerPath`""
    "/qn"
    "/norestart"
    "/L*v"
    "`"$LogPath`""
)

$Process = Start-Process `
    -FilePath "msiexec.exe" `
    -ArgumentList $Arguments `
    -Wait `
    -PassThru

if ($Process.ExitCode -notin @(0, 3010)) {
    throw "Notepad++ installation failed. Exit code: $($Process.ExitCode). Log: $LogPath"
}

# ------------------------------------------------------------
# Verify installation
# ------------------------------------------------------------

$Executable = "C:\Program Files\Notepad++\notepad++.exe"

if (-not (Test-Path $Executable)) {
    throw "Notepad++ executable not found: $Executable"
}

Write-Output "Notepad++ installed successfully."

# ------------------------------------------------------------
# Cleanup
# ------------------------------------------------------------

Remove-Item `
    -Path $InstallerPath `
    -Force `
    -ErrorAction SilentlyContinue

Write-Output "Notepad++ installation completed."
