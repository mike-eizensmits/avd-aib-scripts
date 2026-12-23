# ============================================================
# Install Python - System Wide
# Azure Image Builder / Windows 11 Enterprise Multi-Session
# ============================================================

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

# ------------------------------------------------------------
# Configuration
# ------------------------------------------------------------

$PythonVersion = "3.15.3"
$PythonShortVersion = "315"

$InstallerName = "python-$PythonVersion-amd64.exe"

$InstallerUrl = "https://www.python.org/ftp/python/3.15.3/python-3.15.3-amd64.exe"

$InstallDirectory = "C:\Program Files\Python$PythonShortVersion"

$TempFolder = "C:\Windows\Temp\Python"
$InstallerPath = Join-Path $TempFolder $InstallerName

# ------------------------------------------------------------
# Create temporary directory
# ------------------------------------------------------------

New-Item `
    -Path $TempFolder `
    -ItemType Directory `
    -Force | Out-Null

# ------------------------------------------------------------
# Download Python
# ------------------------------------------------------------

Write-Output "Downloading Python $PythonVersion..."

Invoke-WebRequest `
    -Uri $InstallerUrl `
    -OutFile $InstallerPath `
    -UseBasicParsing

if (-not (Test-Path $InstallerPath)) {
    throw "Python installer download failed."
}

# ------------------------------------------------------------
# Install Python system-wide
# ------------------------------------------------------------

Write-Output "Installing Python system-wide..."

$Arguments = @(
    "/quiet"
    "InstallAllUsers=1"
    "TargetDir=`"$InstallDirectory`""
    "PrependPath=1"
    "Include_pip=1"
    "Include_launcher=1"
    "InstallLauncherAllUsers=1"
    "Include_test=0"
    "Include_doc=0"
    "Include_tcltk=1"
    "Shortcuts=0"
)

$Process = Start-Process `
    -FilePath $InstallerPath `
    -ArgumentList $Arguments `
    -Wait `
    -PassThru

if ($Process.ExitCode -notin @(0, 3010)) {
    throw "Python installation failed. Exit code: $($Process.ExitCode)"
}

# ------------------------------------------------------------
# Verify installation
# ------------------------------------------------------------

$PythonExe = Join-Path $InstallDirectory "python.exe"

if (-not (Test-Path $PythonExe)) {
    throw "Python executable not found: $PythonExe"
}

Write-Output "Python installation verified."

& $PythonExe --version

# ------------------------------------------------------------
# Verify pip
# ------------------------------------------------------------

Write-Output "Checking pip..."

& $PythonExe -m pip --version

if ($LASTEXITCODE -ne 0) {
    throw "pip verification failed."
}

# ------------------------------------------------------------
# Cleanup
# ------------------------------------------------------------

Remove-Item `
    -Path $InstallerPath `
    -Force `
    -ErrorAction SilentlyContinue

Write-Output "Python installation completed successfully."