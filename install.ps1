param([string]$Destination = (Join-Path $HOME '.config\yasb'))
$ErrorActionPreference = 'Stop'
$compiler = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
if (!(Test-Path -LiteralPath $compiler)) { throw 'The .NET Framework C# compiler is required.' }
$target = [IO.Path]::GetFullPath($Destination)
if ((Test-Path -LiteralPath $target) -and (Get-ChildItem -LiteralPath $target -Force)) {
    throw "Destination is not empty. Back it up or choose a new -Destination. No files were replaced."
}
New-Item -ItemType Directory -Path $target -Force | Out-Null
foreach ($name in 'config.yaml','manifest.json','layouts','themes','widgets','OrreryTaskbar.ps1','OrreryWatcher.cs') {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot $name) -Destination $target -Recurse
}
foreach ($helper in 'OrreryWatcher','widgets\OrreryTasks\RestoreWindow','widgets\OrreryTray\WeChatMenu','widgets\amnweb.controlcenter\GatewayLatency') {
    $path = Join-Path $target $helper
    $kind = if ($helper.EndsWith('GatewayLatency')) { 'exe' } else { 'winexe' }
    & $compiler /nologo /optimize+ "/target:$kind" "/out:$path.exe" "$path.cs"
    if ($LASTEXITCODE -ne 0) { throw "Could not compile $helper" }
}
Write-Host "Installed in $target. Reload YASB to activate."
