$VSCodeCustomizer = New-AzImageBuilderCustomizerObject `
    -PowerShellCustomizer `
    -Name "InstallVSCode" `
    -RunElevated $true `
    -Inline @(
        '$ErrorActionPreference = "Stop"'
        '$url = "https://update.code.visualstudio.com/latest/win32-x64/stable"'
        '$installer = "C:\Windows\Temp\VSCodeSetup.exe"'
        'Invoke-WebRequest -Uri $url -OutFile $installer'
        '$p = Start-Process -FilePath $installer -ArgumentList "/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP- /MERGETASKS=!runcode" -Wait -PassThru'
        'if ($p.ExitCode -ne 0) { throw "VS Code installation failed: $($p.ExitCode)" }'
        'if (-not (Test-Path "C:\Program Files\Microsoft VS Code\Code.exe")) { throw "VS Code installation not found" }'
        'Remove-Item $installer -Force'
    )