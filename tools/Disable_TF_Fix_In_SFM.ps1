param([Parameter(Mandatory = $true)] [string] $SfmRoot)
$ErrorActionPreference = 'Stop'
$sfm = $SfmRoot.TrimEnd('\', '/')
$gameInfo = Join-Path $sfm 'game\usermod\gameinfo.txt'
if (-not (Test-Path -LiteralPath $gameInfo -PathType Leaf)) { throw "SFM gameinfo was not found at $gameInfo" }
$text = [IO.File]::ReadAllText($gameInfo)
$pattern = '(?im)^[ \t]*"?Game"?[ \t]+"?tf_fix"?[ \t]*(?:\r?\n|$)'
if ($text -notmatch $pattern) { Write-Host 'The tf_fix search path is already disabled.'; exit 0 }
$stamp = Get-Date -Format 'yyyyMMdd_HHmmss'
$backup = "$gameInfo.tf_fix-disable-backup-$stamp"
Copy-Item -LiteralPath $gameInfo -Destination $backup
$updated = [regex]::Replace($text, $pattern, '')
$utf8NoBom = New-Object Text.UTF8Encoding($false)
[IO.File]::WriteAllText($gameInfo, $updated, $utf8NoBom)
Write-Host 'Removed the tf_fix search path from SFM gameinfo.txt.'
Write-Host "Backup: $backup"
Write-Host 'The extracted tf_fix folder was retained but SFM will no longer load it.'
