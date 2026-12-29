# ============================================================
# Azure Image Builder - Install DAX Studio
# Windows 11 Enterprise Multi-Session
# Installation Context: Local SYSTEM
# ============================================================

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

# Configuration
$AppName = "DAX Studio"
$Version = "3.6.1"
$InstallerName = "DaxStudio_3_6_1_setup.exe"

$TempDir = "C:\Windows\Temp\AIB\DAXStudio"
$LogDir = "C:\Windows\Logs\AIB"

$InstallerPath = Join-Path $TempDir $InstallerName
$LogPath = Join-Path $LogDir "DAXStudio-Install.log"

$InstallDir = "C:\Program Files\DAX Studio"
$Executable = Join-Path $InstallDir "DaxStudio.exe"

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

    # Locate requested version in GitHub releases
    Write-Host "AIB: Locating DAX Studio version $Version"

    $Releases = Invoke-RestMethod `
        -Uri "https://api.github.com/repos/DaxStudio/DaxStudio/releases?per_page=100" `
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
        throw "DAX Studio installer download failed."
    }

    # Validate installer SHA256 when provided by GitHub
    if ($Asset.digest -match '^sha256:(.+)$') {

        $ExpectedHash = $Matches[1]

        $ActualHash = (Get-FileHash `
            -Path $InstallerPath `
            -Algorithm SHA256).Hash

        if ($ActualHash -ne $ExpectedHash) {
            throw "DAX Studio installer SHA256 mismatch."
        }

        Write-Host "AIB: SHA256 validation successful"
    }

    # Validate digital signature
    $Signature = Get-AuthenticodeSignature `
        -FilePath $InstallerPath

    if ($Signature.Status -ne "Valid") {
        throw "Invalid installer signature: $($Signature.Status)"
    }

    Write-Host "AIB: Installer signature is valid"

    # Silent installation arguments
    $Arguments = @(
        "/SP-"
        "/VERYSILENT"
        "/SUPPRESSMSGBOXES"
        "/NOCANCEL"
        "/NORESTART"
        "/NORESTARTAPPLICATIONS"
        "/ALLUSERS"
        "/DIR=`"$InstallDir`""
        "/LOG=`"$LogPath`""
    )

    # Install DAX Studio
    Write-Host "AIB: Installing DAX Studio silently"

    $Process = Start-Process `
        -FilePath $InstallerPath `
        -ArgumentList $Arguments `
        -Wait `
        -PassThru

    # Validate installer exit code
    if ($Process.ExitCode -ne 0) {
        throw "DAX Studio installation failed. Exit code: $($Process.ExitCode)"
    }

    # Validate installed executable
    if (-not (Test-Path $Executable)) {
        throw "DAX Studio executable was not found after installation."
    }

    # Retrieve installed version
    $InstalledVersion = (Get-Item $Executable).VersionInfo.ProductVersion

    Write-Host "AIB: DAX Studio installed successfully"
    Write-Host "AIB: Installed version: $InstalledVersion"
    Write-Host "AIB: Installation path: $InstallDir"

    # Remove temporary installation files
    Remove-Item `
        -Path $TempDir `
        -Recurse `
        -Force `
        -ErrorAction SilentlyContinue

    Write-Host "AIB: DAX Studio customization completed successfully"

    exit 0
}
catch {

    Write-Host "AIB ERROR: $($_.Exception.Message)"
    Write-Host "AIB: Review installer log at $LogPath"

    exit 1
}
