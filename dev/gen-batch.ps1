# Adds tweaks to the Quntur catalog: tweaks.psd1, lang/*.psd1 and icons in ui.ps1. Usage: gen-batch.ps1 <defs.ps1> <texts.json>
param([string]$Defs, [string]$Texts)
$ErrorActionPreference = 'Stop'
$r = Split-Path -Parent $PSScriptRoot
$utf8 = New-Object Text.UTF8Encoding $false
$bom = New-Object Text.UTF8Encoding $true
$new = . $Defs                       # returns @{ Tweaks = @(...); Icons = @{id=glyph}; Categories = @(...) }
$tx = Get-Content $Texts -Raw -Encoding UTF8 | ConvertFrom-Json
$cat = & { $sb = [scriptblock]::Create([IO.File]::ReadAllText("$r\tweaks.psd1")); $sb.CheckRestrictedLanguage([string[]]@(), [string[]]@('null', 'true', 'false'), $false); & $sb }
function Get-Key($a) { switch ($a.Type) { 'Reg' { "Reg|$($a.Path)|$($a.Name)".ToLowerInvariant() } 'Service' { "Service|$($a.Name)".ToLowerInvariant() } 'Task' { "Task|$($a.Path)$($a.Name)".ToLowerInvariant() } 'Appx' { "Appx|$($a.Name)".ToLowerInvariant() } default { "Custom|$($a.Handler)" } } }
$taken = @{}
foreach ($t in $cat.Tweaks) { if ($t.Group) { continue }; foreach ($a in $t.Actions) { $taken[(Get-Key $a)] = $t.Id } }
$ids = @{}; foreach ($t in $cat.Tweaks) { $ids[$t.Id] = 1 }
function Q($s) { "'" + ([regex]::Replace([string]$s, "['\u2018\u2019\u201A\u201B]", { param($m) $m.Value + $m.Value })) + "'" }
function V($v) {
  if ($null -eq $v) { return '$null' }
  if ($v -is [bool]) { return $(if ($v) { '$true' } else { '$false' }) }
  if ($v -is [int] -or $v -is [long]) { return [string]$v }
  Q $v
}
$blocks = New-Object Collections.Generic.List[string]
$added = @()
foreach ($t in $new.Tweaks) {
  if ($ids.ContainsKey($t.Id)) { "skip (exists): $($t.Id)"; continue }
  $acts = @(foreach ($a in $t.Actions) { $k = Get-Key $a; if ($taken.ContainsKey($k)) { "  drop $($t.Id): $k (in $($taken[$k]))" | Write-Host; continue }; $taken[$k] = $t.Id; $a })
  if (-not $acts.Count) { "skip (no actions left): $($t.Id)"; continue }
  $es = $tx.($t.Id).es
  if (-not $es) { throw "no texts for $($t.Id)" }
  $lines = @('    @{', "      Id = $(Q $t.Id); Category = $(Q $t.Category)", "      Name = $(Q $es[0])", "      Detail = $(Q $es[1])")
  $prof = '@(' + (($t.Profiles | ForEach-Object { Q $_ }) -join ', ') + ')'
  $lines += "      Risk = $(Q $t.Risk); Source = $(Q $t.Source); Profiles = $prof; Group = `$null; Restart = $(Q $t.Restart); Reversible = $(V ($t.Reversible -ne $false))"
  $lines += '      Actions = @('
  foreach ($a in $acts) {
    $order = 'Type', 'Path', 'Name', 'Kind', 'Value', 'Start', 'State', 'StoreId', 'Image', 'Handler', 'Default'
    $parts = foreach ($f in $order) { if ($a.ContainsKey($f)) { "$f = $(V $a[$f])" } }
    $lines += '        @{ ' + ($parts -join '; ') + ' }'
  }
  $lines += '      )', '    }'
  $blocks.Add(($lines -join "`r`n")); $added += $t
}
if (-not $added.Count) { 'nothing to add'; return }
# tweaks.psd1: before the end of Tweaks (the last lines '  )' and '}')
$f = "$r\tweaks.psd1"; $txt = [IO.File]::ReadAllText($f)
$m = [regex]::Match($txt, '\r?\n  \)\r?\n\}\s*$')
if (-not $m.Success) { throw 'tweaks.psd1 end not found' }
$txt = $txt.Substring(0, $m.Index) + "`r`n" + ($blocks -join "`r`n") + $txt.Substring($m.Index)
if ($new.Categories) {
  foreach ($c in $new.Categories) {
    if ($cat.Categories.Id -contains $c.Id) { continue }
    $cm = [regex]::Match($txt, '(?m)^(    @\{ Id = ''hardware''.*\})\r?$')
    if (-not $cm.Success) { throw 'hardware category line not found' }
    $line = "    @{ Id = $(Q $c.Id); Name = $(Q $c.Name); Icon = 0x$('{0:X4}' -f $c.Icon) }"
    $txt = $txt.Insert($cm.Index + $cm.Length, "`r`n" + $line)
  }
}
[IO.File]::WriteAllText($f, ($txt -replace "`r`n", "`n"), $bom)
# lang
foreach ($l in 'es', 'en', 'pt', 'qu', 'fr', 'de', 'it') {
  $p = "$r\lang\$l.psd1"; $s = [IO.File]::ReadAllText($p, [Text.Encoding]::UTF8)
  $add = foreach ($t in $added) { $v = $tx.($t.Id).$l; if (-not $v) { throw "no $l text for $($t.Id)" }; "  $(Q "tw.$($t.Id).name") = $(Q $v[0])"; "  $(Q "tw.$($t.Id).desc") = $(Q $v[1])" }
  $add = @($add) + @(if ($new.Categories) { foreach ($c in $new.Categories) { $ct = $tx.("cat.$($c.Id)").$l; if ($ct) { "  $(Q "cat.$($c.Id).name") = $(Q $ct[0])"; "  $(Q "cat.$($c.Id).desc") = $(Q $ct[1])" } } })
  $i = $s.LastIndexOf('}')
  $s = $s.Substring(0, $i).TrimEnd() + "`r`n" + ($add -join "`r`n") + "`r`n}`r`n"
  [IO.File]::WriteAllText($p, $s, $bom)
}
# ui.ps1: icons in $TwIcon (before the end of the table)
$u = "$r\ui\ui.ps1"; $us = [IO.File]::ReadAllText($u)
$um = [regex]::Match($us, '(?s)\$TwIcon = @\{.*?\r?\n\}')
if (-not $um.Success) { throw 'TwIcon not found' }
$pairs = ($added | ForEach-Object { "'$($_.Id)' = 0x$('{0:X4}' -f $new.Icons[$_.Id])" }) -join '; '
$us = $us.Substring(0, $um.Index) + ($um.Value -replace '\r?\n\}$', "`r`n  $pairs`r`n}") + $us.Substring($um.Index + $um.Length)
if ($new.Categories) {
  foreach ($c in $new.Categories) {
    if ($us -notmatch "\`$CatIcon = @\{[^\r\n]*\b$($c.Id) =") { $us = [regex]::Replace($us, '(\$CatIcon = @\{[^\r\n]*?)( \})', "`$1; $($c.Id) = 0x$('{0:X4}' -f $c.Icon)`$2") }
  }
}
[IO.File]::WriteAllText($u, ($us -replace "`r`n", "`n"), $utf8)
"added $($added.Count): $($added.Id -join ', ')"
