$ErrorActionPreference = 'Stop'
$r = Split-Path -Parent $PSScriptRoot
& (Join-Path $PSScriptRoot 'check-catalog.ps1')
if ($LASTEXITCODE) { throw 'catalog check failed' }
$skip = '.log', '.jsonl', '.png', '.ico'
# README.md explains the name (a variant of kuntur), so it is not scanned.
$bad = Get-ChildItem $r -Recurse -File | Where-Object { $_.Extension -notin $skip -and $_.Name -notin 'estado.json', 'revision.json', 'config.json', 'README.md' -and $_.FullName -notmatch '\\(\.git|\.claude|dev)\\' } |
  Select-String -Pattern 'kuntur' | Where-Object { $_.Line -notmatch '#\s*legacy' }
if ($bad) { $bad | Select-Object -First 8 | ForEach-Object { "$($_.Path):$($_.LineNumber): $($_.Line.Trim())" }; throw 'Kuntur left outside # legacy lines' }
$files = Get-ChildItem $r -Recurse -File -Filter '*kuntur*'
if ($files) { throw "files still named kuntur: $($files.Name -join ', ')" }
foreach ($f in 'brand\quntur.ico', 'brand\quntur-16.png', 'brand\quntur.svg') { if (-not (Test-Path (Join-Path $r $f))) { throw "missing $f" } }
'OK brand'
