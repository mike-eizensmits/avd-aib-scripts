$GitCustomizer = New-AzImageBuilderCustomizerObject `
    -PowerShellCustomizer `
    -Name "InstallGit" `
    -RunElevated $true `
    -Inline @(
        '$ErrorActionPreference = "Stop"'
        '$url = "https://github.com/git-for-windows/git/releases/latest/download/Git-64-bit.exe"'
        '$installer = "C:\Windows\Temp\GitSetup.exe"'
        'Invoke-WebRequest -Uri $url -OutFile $installer'
        '$arguments = "/VERYSILENT /NORESTART /NOCANCEL /SP-"'
        '$process = Start-Process -FilePath $installer -ArgumentList $arguments -Wait -PassThru'
        'if ($process.ExitCode -ne 0) { throw "Git installation failed: $($process.ExitCode)" }'
        'if (-not (Test-Path "C:\Program Files\Git\cmd\git.exe")) { throw "Git executable not found" }'
        'Remove-Item $installer -Force'