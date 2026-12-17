# Writes the release notes of the version in VERSION: its CHANGELOG.md section (relative links made absolute),
# then the downloads with the SHA256 from dist\SHA256SUMS.txt when it exists, and the full changelog link.
# Usage: powershell -File dev\release-notes.ps1 -Out notes.md
param([Parameter(Mandatory)][string]$Out, [string]$Repo = 'InkaNode/quntur')
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$ver = ([IO.File]::ReadAllText((Join-Path $root 'VERSION'))).Trim()
if ($ver -notmatch '^\d+\.\d+\.\d+$') { throw "bad version in VERSION: $ver" }
$tag = "v$ver"
$lines = [IO.File]::ReadAllLines((Join-Path $root 'CHANGELOG.md'))
$start = -1
for ($i = 0; $i -lt $lines.Count; $i++) { if ($lines[$i] -match ('^## ' + [regex]::Escape($ver) + '(\s|$)')) { $start = $i; break } }
if ($start -lt 0) { throw "CHANGELOG.md has no section for $ver" }
$end = $lines.Count
for ($i = $start + 1; $i -lt $lines.Count; $i++) { if ($lines[$i] -match '^## ') { $end = $i; break } }
$section = ($lines[($start + 1)..($end - 1)] -join "`n").Trim()
if (-not $section) { throw "the CHANGELOG.md section for $ver is empty" }
# Links like (docs/x.md) point at the repo at this tag; absolute URLs and anchors stay as they are.
$section = [regex]::Replace($section, '\]\((?!https?:|#|mailto:)([^)\s]+)\)', { param($m) "](https://github.com/$Repo/blob/$tag/$($m.Groups[1].Value))" })

$sums = @{}
$sumFile = Join-Path $root 'dist\SHA256SUMS.txt'
if (Test-Path -LiteralPath $sumFile) {
  foreach ($l in [IO.File]::ReadAllLines($sumFile)) { if ($l -match '^([0-9a-f]{64})\s+\*?(\S+)$') { $sums[$Matches[2]] = $Matches[1] } }
}
$dl = "https://github.com/$Repo/releases/download/$tag"
$rows = foreach ($f in @(
    @('Quntur-setup.exe', 'Installs to Program Files with the background check, tray icon, shortcuts and an uninstall entry. Updating keeps your data.'),
    @('Quntur-portable.exe', 'Runs without installing: no scheduled task, tray icon or shortcuts.'))) {
  $h = if ($sums.ContainsKey($f[0])) { '`' + $sums[$f[0]] + '`' } else { 'see SHA256SUMS.txt' }
  "| [$($f[0])]($dl/$($f[0])) | $($f[1]) | $h |"
}

$prev = @(git -C $root tag --list 'v*' --sort=-v:refname) | Where-Object {
  $_ -match '^v(\d+\.\d+\.\d+)$' -and [version]$Matches[1] -lt [version]$ver } | Select-Object -First 1
$full = if ($prev) { "https://github.com/$Repo/compare/$prev...$tag" } else { "https://github.com/$Repo/commits/$tag" }

$notes = @(
  $section, '',
  '## Download', '',
  '| File | What it is | SHA256 |', '|---|---|---|'
) + @($rows) + @(
  '',
  ("The exes are not code-signed yet, so Windows SmartScreen may warn on first run (More info, then Run anyway). Check the file first: ``Get-FileHash .\Quntur-setup.exe`` must match the hash above and [SHA256SUMS.txt]($dl/SHA256SUMS.txt)."),
  'Quntur updates itself from Settings: it checks this repo''s releases and verifies the SHA256 before it installs anything.', '',
  "**Full changelog**: $full"
)
[IO.File]::WriteAllText($Out, (($notes -join "`n") + "`n"), [Text.UTF8Encoding]::new($false))
