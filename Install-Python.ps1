# ================================================
# Azure Image Builder - Install Python 3.15.3
# Windows 11 Enterprise Multi-Session
# ================================================

$ErrorActionPreference = "Stop"

# Configuration
$PythonVersion = "3.15.3"
$PythonInstaller = "python-$PythonVersion-amd64.exe"

$DownloadUrl = "https://www.python.org/ftp/python/$PythonVersion/$PythonInstaller"

$DownloadPath = "C:\Temp\$PythonInstaller"
$InstallPath = "C:\Program Files\Python315"

# Create temporary directory
New-Item -Path "C:\Temp" `
    -ItemType Directory `
    -Force | Out-Null

Write-Host "Downloading Python $PythonVersion..."

# Download Python
Invoke-WebRequest `
    -Uri $DownloadUrl `
    -OutFile $DownloadPath

# Verify installer signature
$Signature = Get-AuthenticodeSignature -FilePath $DownloadPath

if ($Signature.Status -ne "Valid") {
    throw "Python installer signature validation failed."
}

Write-Host "Installing Python $PythonVersion..."

# Silent installation
$Arguments = @(
    "/quiet"
    "InstallAllUsers=1"
    "PrependPath=1"
    "Include_pip=1"
    "Include_test=0"
    "TargetDir=`"$InstallPath`""
) -join " "

$Process = Start-Process `
    -FilePath $DownloadPath `
    -ArgumentList $Arguments `
    -Wait `
    -PassThru

if ($Process.ExitCode -notin @(0,3010)) {
    throw "Python installation failed. Exit code: $($Process.ExitCode)"
}

# Verify Python installation
$PythonExe = Join-Path $InstallPath "python.exe"

if (!(Test-Path $PythonExe)) {
    throw "Python executable was not found."
}

Write-Host "Verifying Python..."

& $PythonExe --version

# Verify pip
& $PythonExe -m pip --version

# Remove installer
Remove-Item $DownloadPath -Force

Write-Host "Python installation completed successfully."