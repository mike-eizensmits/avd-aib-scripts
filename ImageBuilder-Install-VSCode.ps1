Save the following as Install-VSCode.ps1:
$ErrorActionPreference = "Stop"
 
$InstallerUrl = "https://update.code.visualstudio.com/latest/win32-x64/stable"
$InstallerPath = "C:\Windows\Temp\VSCodeSetup.exe"
 
Write-Output "Downloading Visual Studio Code..."
 
Invoke-WebRequest `
    -Uri $InstallerUrl `
    -OutFile $InstallerPath
 
Write-Output "Installing Visual Studio Code..."
 
$Arguments = @(
    "/VERYSILENT"
    "/SUPPRESSMSGBOXES"
    "/NORESTART"
    "/SP-"
    "/MERGETASKS=!runcode"
)
 
$Process = Start-Process `
    -FilePath $InstallerPath `
    -ArgumentList $Arguments `
    -Wait `
    -PassThru
 
if ($Process.ExitCode -ne 0) {
    throw "VS Code installation failed. Exit code: $($Process.ExitCode)"
}
 
$CodePath = "C:\Program Files\Microsoft VS Code\Code.exe"
 
if (-not (Test-Path $CodePath)) {
    throw "VS Code executable was not found."
}
 
Write-Output "Visual Studio Code installed successfully."
 
Remove-Item $InstallerPath -Force

