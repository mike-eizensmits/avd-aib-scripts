$GreenshotCustomizer = New-AzImageBuilderTemplateCustomizerObject `
    -PowerShellCustomizer `
    -Name "Install-Greenshot-1.3.328" `
    -RunElevated $true `
    -RunAsSystem $true `
    -Inline @(
        '$url = "https://github.com/greenshot/greenshot/releases/download/v1.3.328/Greenshot-INSTALLER-1.3.328-RELEASE.exe"'
        '$installer = "$env:TEMP\Greenshot-INSTALLER-1.3.328-RELEASE.exe"'
        'Invoke-WebRequest -Uri $url -OutFile $installer'
        '$p = Start-Process -FilePath $installer -ArgumentList "/SP- /VERYSILENT /SUPPRESSMSGBOXES /NORESTART /ALLUSERS" -Wait -PassThru'
        'if ($p.ExitCode -ne 0) { throw "Greenshot installation failed: $($p.ExitCode)" }'
        'if (!(Test-Path "C:\Program Files\Greenshot\Greenshot.exe")) { throw "Greenshot verification failed" }'
        'Remove-Item $installer -Force'
    )