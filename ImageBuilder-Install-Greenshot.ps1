# ============================================================
# Azure Image Builder - Install Greenshot
# Windows 11 Enterprise Multi-Session
# Installation Context: Local SYSTEM
# ============================================================

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

# Configuration
$AppName = "Greenshot"
$Version = "1.3.328"
$InstallerName = "Greenshot-INSTALLER-$Version-RELEASE.exe"

$TempDir = "C:\Windows\Temp\AIB\Greenshot"
$LogDir = "C:\Windows\Logs\AIB"

$InstallerPath = Join-Path $TempDir $InstallerName
$LogPath = Join-Path $LogDir "Greenshot-Install.log"

$InstallDir = "C:\Program Files\Greenshot"
$Executable = Join-Path $InstallDir "Greenshot.exe"

try {

    Write-Host "AIB: Starting $AppName installation"

    # Create required directories
    New-Item -Path $TempDir -ItemType Directory -Force |
        Out-Null

    New-Item -Path $LogDir -ItemType Directory -Force |
        Out-Null

    # Enable TLS 1.2
    [Net.ServicePointManager]::SecurityProtocol = `
        [Net.SecurityProtocolType]::Tls12

    # Locate the requested installer in GitHub releases
    Write-Host "AIB: Locating Greenshot version $Version"

    $Releases = Invoke-RestMethod `
        -Uri "https://api.github.com/repos/greenshot/greenshot/releases?per_page=100" `
        -Headers @{
            "User-Agent" = "Azure-Image-Builder"
        }

    $Asset = $Releases |
        ForEach-Object { $_.assets } |
        Where-Object { $_.name -eq $InstallerName } |
        Select-Object -First 1

    if (-not $Asset) {
        throw "Unable to locate installer: $InstallerName"
    }

    $DownloadUrl = $Asset.browser_download_url

    # Download installer
    Write-Host "AIB: Downloading $InstallerName"

    Invoke-WebRequest `
        -Uri $DownloadUrl `
        -OutFile $InstallerPath `
        -UseBasicParsing

    if (-not (Test-Path $InstallerPath)) {
        throw "Greenshot installer download failed."
    }

    # Verify installer hash when provided by GitHub
    if ($Asset.digest -match '^sha256:(.+)$') {

        $ExpectedHash = $Matches[1]

        $ActualHash = (Get-FileHash `
            -Path $InstallerPath `
            -Algorithm SHA256).Hash

          if ($ActualHash -ne $ExpectedHash) {
            throw "Greenshot installer SHA256 mismatch."
        }
    }

    # Silent installation arguments
    $Arguments = @(
        "/SP-"
        "/VERYSILENT"
        "/SUPPRESSMSGBOXES"
        "/NORESTART"
        "/ALLUSERS"
        '/TASKS="!desktopicon,!startup"'
        "/DIR=`"$InstallDir`""
        "/LOG=`"$LogPath`""
        "/NORUN"
    )

    # Install Greenshot
    Write-Host "AIB: Installing Greenshot silently"

    $Process = Start-Process `
        -FilePath $InstallerPath `
        -ArgumentList $Arguments `
        -Wait `
        -PassThru

    # Validate installer exit code
    if ($Process.ExitCode -ne 0) {
        throw "Greenshot installation failed. Exit code: $($Process.ExitCode)"
    }

    # Validate installed executable
    if (-not (Test-Path $Executable)) {
        throw "Greenshot executable was not found after installation."
    }

    $InstalledVersion = (Get-Item $Executable).VersionInfo.ProductVersion

    Write-Host "AIB: Greenshot installed successfully"
    Write-Host "AIB: Installed version: $InstalledVersion"
    Write-Host "AIB: Installation path: $InstallDir"

    # Remove temporary installation files
    Remove-Item -Path $TempDir `
        -Recurse `
        -Force `
        -ErrorAction SilentlyContinue

    Write-Host "AIB: Greenshot customization completed successfully"

    exit 0
}
catch {

    Write-Host "AIB ERROR: $($_.Exception.Message)"
    Write-Host "AIB: Review installer log at $LogPath"

    exit 1
}
