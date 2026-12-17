$ErrorActionPreference = 'Stop'
$r = Split-Path -Parent $PSScriptRoot
foreach ($f in "$r\guardian.ps1", "$r\ui\ui.ps1") {
  $e = $null; [void][Management.Automation.Language.Parser]::ParseFile($f, [ref]$null, [ref]$e)
  if ($e.Count) { throw "parse: $f $($e[0])" }
  if ([IO.File]::ReadAllText($f) -match '[^\x00-\x7F]') { throw "non-ASCII: $f" }
}
$cat = & { $sb = [scriptblock]::Create([IO.File]::ReadAllText("$r\tweaks.psd1")); $sb.CheckRestrictedLanguage([string[]]@(), [string[]]@('null', 'true', 'false'), $false); & $sb }
$ids = @($cat.Tweaks | ForEach-Object { $_.Id })
if (($ids | Select-Object -Unique).Count -ne $ids.Count) { throw 'duplicate tweak ids' }
$es = & { $sb = [scriptblock]::Create([IO.File]::ReadAllText("$r\lang\es.psd1")); $sb.CheckRestrictedLanguage([string[]]@(), [string[]]@('null', 'true', 'false'), $false); & $sb }
foreach ($c in 'es', 'en', 'pt', 'qu', 'fr', 'de', 'it') {
  $p = "$r\lang\$c.psd1"
  $b = [IO.File]::ReadAllBytes($p); if ($b[0] -ne 0xEF -or $b[1] -ne 0xBB -or $b[2] -ne 0xBF) { throw "no BOM: $c" }
  $d = & { $sb = [scriptblock]::Create([IO.File]::ReadAllText($p)); $sb.CheckRestrictedLanguage([string[]]@(), [string[]]@('null', 'true', 'false'), $false); & $sb }
  $miss = @($es.Keys | Where-Object { -not $d.ContainsKey($_) }) + @($d.Keys | Where-Object { -not $es.ContainsKey($_) })
  if ($miss.Count) { throw "lang $c key mismatch: $($miss[0..4] -join ',')" }
  foreach ($i in $ids) { if (-not $d["tw.$i.name"] -or -not $d["tw.$i.desc"]) { throw "lang $c missing tw.$i" } }
}
$ui = [IO.File]::ReadAllText("$r\ui\ui.ps1")
foreach ($i in $ids) { if ($ui -notmatch [regex]::Escape("'$i'")) { throw "ui.ps1 has no icon for $i" } }
$shot = Join-Path $env:TEMP 'quntur-check-shot.png'
& powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -File "$r\ui\ui.ps1" -Shot $shot
if ($LASTEXITCODE) { throw "shot exit $LASTEXITCODE" }
"OK: $($ids.Count) tweaks, 7 langs, $($es.Count) keys"
