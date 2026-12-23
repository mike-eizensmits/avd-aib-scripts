# ============================================================
# Install GitHub Desktop
# Azure VM Image Builder / Windows 11 Enterprise Multi-Session
# Installation Type: Machine-wide MSI deployment
# ============================================================

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

# ------------------------------------------------------------
# Configuration
# ------------------------------------------------------------

$AppName = "GitHub Desktop"
$AppVersion = "3.6.4"

$DownloadUrl = "https://desktop.githubusercontent.com/releases/3.6.4-28955b81/GitHubDesktopSetup-x64.msi"

$ExpectedSHA256 = "0AF2BEC6AD0E73B999EBD30B19C7042BEAA9B604B7A34839EC3E5975F11EC15B"

$TempFolder = "C:\Windows\Temp\GitHubDesktop"
$InstallerPath = Join-Path $TempFolder "GitHubDesktopSetup-x64.msi"
$LogPath = "C:\Windows\Temp\GitHubDesktop-Install.log"

# ------------------------------------------------------------
# Create temporary directory
# ------------------------------------------------------------

Write-Output "Preparing installation directory..."

New-Item `
    -Path $TempFolder `
    -ItemType Directory `
    -Force | Out-Null

# ------------------------------------------------------------
# Download installer
# ------------------------------------------------------------

Write-Output "Downloading $AppName version $AppVersion..."

Invoke-WebRequest `
    -Uri $DownloadUrl `
    -OutFile $InstallerPath `
    -UseBasicParsing

if (-not (Test-Path $InstallerPath)) {
    throw "GitHub Desktop installer download failed."
}

# ------------------------------------------------------------
# Validate installer checksum
# ------------------------------------------------------------

Write-Output "Validating installer SHA256..."

$ActualSHA256 = (Get-FileHash `
    -Path $InstallerPath `
    -Algorithm SHA256).Hash

if ($ActualSHA256 -ne $ExpectedSHA256) {
    throw "GitHub Desktop installer SHA256 mismatch."
}

Write-Output "Installer checksum validated."

# ------------------------------------------------------------
# Install GitHub Desktop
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

# ------------------------------------------------------------
# Validate installation
# ------------------------------------------------------------

if ($Process.ExitCode -notin @(0, 3010)) {
    throw "GitHub Desktop installation failed. Exit code: $($Process.ExitCode). Log: $LogPath"
}

Write-Output "GitHub Desktop MSI installation completed."

# ------------------------------------------------------------
# Cleanup
# ------------------------------------------------------------

Remove-Item `
    -Path $InstallerPath `
    -Force `
    -ErrorAction SilentlyContinue

Write-Output "GitHub Desktop installation script completed."