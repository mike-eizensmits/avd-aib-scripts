# ============================================================
# Application: Notepad++
# Version:     8.9.9
# Architecture: x64
# Install Type: System-wide
# Environment: Azure Image Builder / Azure Virtual Desktop
# ============================================================

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

# Application configuration
$AppName = "Notepad++"
$Version = "8.9.9"

# Download configuration
$InstallerUrl = "https://github.com/notepad-plus-plus/notepad-plus-plus/releases/download/v8.9.9/npp.8.9.9.Installer.x64.msi"

# Local paths
$TempPath = "C:\Windows\Temp\AIB"
$LogFolder = "C:\Windows\Logs\AIB"
$InstallerPath = Join-Path $TempPath "npp.$Version.Installer.x64.msi"
$LogPath = Join-Path $LogFolder "NotepadPP-Installation.log"
$ApplicationPath = "C:\Program Files\Notepad++\notepad++.exe"

try {

    Write-Host "========================================"
    Write-Host "Installing $AppName version $Version"
    Write-Host "========================================"

    # Configure TLS 1.2
    [Net.ServicePointManager]::SecurityProtocol = `
        [Net.SecurityProtocolType]::Tls12

    # Create temporary and logging directories
    New-Item -Path $TempPath `
        -ItemType Directory -Force | Out-Null

    New-Item -Path $LogFolder `
        -ItemType Directory -Force | Out-Null

    # Download installer
    Write-Host "Downloading $AppName installer from GitHub..."

    Invoke-WebRequest `
        -Uri $InstallerUrl `
        -OutFile $InstallerPath `
        -UseBasicParsing `
        -TimeoutSec 300 `
        -ErrorAction Stop

    # Validate download
    if (!(Test-Path $InstallerPath)) {
        throw "Installer download failed."
    }

    if ((Get-Item $InstallerPath).Length -eq 0) {
        throw "Downloaded installer is empty."
    }

    Write-Host "Installer downloaded successfully."

    # Configure silent system-wide installation
    $Arguments = @(
        "/i"
        "`"$InstallerPath`""
        "/qn"
        "/norestart"
        "ALLUSERS=1"
        "/L*v"
        "`"$LogPath`""
    )

    # Install Notepad++
    Write-Host "Installing $AppName system-wide..."

    $Process = Start-Process `
        -FilePath "msiexec.exe" `
        -ArgumentList $Arguments `
        -Wait `
        -PassThru `
        -NoNewWindow

    # Validate installer exit code
    switch ($Process.ExitCode) {

        0 {
            Write-Host "Installation completed successfully."
        }

        3010 {
            Write-Host "Installation successful. Restart required."
        }

        default {
            throw "Installation failed with exit code $($Process.ExitCode). Review $LogPath."
        }
    }

    # Verify installed application
    if (!(Test-Path $ApplicationPath)) {
        throw "Installation validation failed. Executable not found."
    }

    # Retrieve installed version
    $InstalledVersion = (Get-Item $ApplicationPath).VersionInfo.ProductVersion

    Write-Host "Installed version: $InstalledVersion"
    Write-Host "Application path: $ApplicationPath"

    if ($InstalledVersion -notmatch "^8\.9\.9(\.0)?$") {
        throw "Installed version does not match expected version $Version."
    }

    # Remove downloaded installer
    Remove-Item -Path $InstallerPath -Force

    Write-Host "Temporary installer removed."
    Write-Host "$AppName installation completed successfully."

    exit 0
}
catch {

    Write-Error "FAILED: $AppName installation." -ErrorAction Continue
    Write-Error $_.Exception.Message -ErrorAction Continue

    exit 1
}
