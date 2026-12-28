# Install Notepad++ system-wide for Azure Virtual Desktop
# Azure Image Builder PowerShell Customizer

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

# Configuration
$Version = "8.9.9"
$StorageAccount = "REPLACE_WITH_STORAGE_ACCOUNT_NAME"
$Container = "installers"
$InstallerName = "npp.$Version.Installer.x64.msi"

$InstallerUrl = "https://$StorageAccount.blob.core.windows.net/$Container/$InstallerName"

$TempPath = "C:\Windows\Temp\AIB"
$InstallerPath = Join-Path $TempPath $InstallerName
$LogPath = Join-Path $TempPath "NotepadPP-Install.log"

try {

    Write-Host "Installing Notepad++ version $Version"

    if ($StorageAccount -eq "REPLACE_WITH_STORAGE_ACCOUNT_NAME") {
        throw "Azure Storage account name has not been configured."
    }

    New-Item -Path $TempPath `
        -ItemType Directory -Force | Out-Null

    # Download installer
    Write-Host "Downloading Notepad++ installer..."

    Invoke-WebRequest `
        -Uri $InstallerUrl `
        -OutFile $InstallerPath `
        -UseBasicParsing `
        -ErrorAction Stop

    if (!(Test-Path $InstallerPath)) {
        throw "Notepad++ installer download failed."
    }

    # Install Notepad++ system-wide
    Write-Host "Installing Notepad++..."

    $Arguments = "/i `"$InstallerPath`" /qn /norestart ALLUSERS=1 /L*v `"$LogPath`""

    $Process = Start-Process `
        -FilePath "msiexec.exe" `
        -ArgumentList $Arguments `
        -Wait `
        -PassThru

    if ($Process.ExitCode -notin @(0, 3010)) {
        throw "Notepad++ installation failed. Exit code: $($Process.ExitCode)"
    }

    # Validate installation
    $ApplicationPath = "C:\Program Files\Notepad++\notepad++.exe"

    if (!(Test-Path $ApplicationPath)) {
        throw "Notepad++ installation validation failed."
    }

    Write-Host "Notepad++ installed successfully."

    if ($Process.ExitCode -eq 3010) {
        Write-Host "Installation successful. Restart required."
    }

    Remove-Item $InstallerPath -Force

    exit 0
}
catch {
    Write-Error $_ -ErrorAction Continue
    exit 1
}
