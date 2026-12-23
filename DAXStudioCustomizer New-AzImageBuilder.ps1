$DAXStudioCustomizer = New-AzImageBuilderTemplateCustomizerObject `
    -PowerShellCustomizer `
    -Name "Install-DAXStudio-3.6.1" `
    -RunElevated $true `
    -RunAsSystem $true `
    -Inline @(
        '$url = "https://github.com/DaxStudio/DaxStudio/releases/download/v3.6.1/DaxStudio_3_6_1_setup.exe"'
        '$installer = "$env:TEMP\DaxStudio_3_6_1_setup.exe"'
        'Invoke-WebRequest -Uri $url -OutFile $installer'
        '$p = Start-Process -FilePath $installer -ArgumentList "/SP- /VERYSILENT /SUPPRESSMSGBOXES /NORESTART /ALLUSERS" -Wait -PassThru'
        'if ($p.ExitCode -ne 0) { throw "DAX Studio installation failed: $($p.ExitCode)" }'
        'if (!(Test-Path "C:\Program Files\DAX Studio\DaxStudio.exe")) { throw "DAX Studio verification failed" }'
        'Remove-Item $installer -Force'
    )