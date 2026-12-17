# Offline unit tests for ui\update.ps1 (versions, assets, URL allowlist, SHA256SUMS, config, portable swap, refusals).
# No network, no installer, no guardian.ps1. Usage: powershell -NoProfile -ExecutionPolicy Bypass -File dev\test-update.ps1  (exit 1 on any failure)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
. (Join-Path $root 'ui\update.ps1')
$script:fail = 0; $script:n = 0
function Assert-Eq($actual, $expected, [string]$what) {
  $script:n++
  if ("$actual" -ne "$expected") { $script:fail++; Write-Host ("FAIL {0}: got [{1}] expected [{2}]" -f $what, $actual, $expected) }
}
function Assert-True($cond, [string]$what) { Assert-Eq ([bool]$cond) $true $what }
$tmp = Join-Path ([IO.Path]::GetTempPath()) ('quntur-test-update-' + [guid]::NewGuid().ToString('N'))
[void](New-Item -ItemType Directory -Path $tmp)
function New-TestFile([string]$name, [string]$text) { $p = Join-Path $tmp $name; [IO.File]::WriteAllText($p, $text); $p }
function Get-Sha([string]$text) { $b = [Text.Encoding]::UTF8.GetBytes($text); ([BitConverter]::ToString([Security.Cryptography.SHA256]::Create().ComputeHash($b)) -replace '-', '').ToLowerInvariant() }
function Get-UpdDirs { @(Get-ChildItem -LiteralPath ([IO.Path]::GetTempPath()) -Directory -Filter 'Quntur-update-*' -ErrorAction SilentlyContinue).Count }
try {
  # ---- versions ----
  Assert-Eq (ConvertTo-QunturVersion 'v1.2.3') '1.2.3.0' 'parse v1.2.3'
  Assert-Eq (ConvertTo-QunturVersion 'V0.10.0') '0.10.0.0' 'parse V0.10.0'
  Assert-Eq (ConvertTo-QunturVersion ' 1.2 ') '1.2.0.0' 'parse 1.2 trimmed'
  Assert-Eq (ConvertTo-QunturVersion '1.2.3.4') '1.2.3.4' 'parse 4 parts'
  foreach ($bad in '', 'abc', 'v1', 'v1.2.3-beta', '1.2.3.4.5', 'v1.2.x', '1..2') { Assert-True ($null -eq (ConvertTo-QunturVersion $bad)) "reject version [$bad]" }
  Assert-True (Test-QunturNewer 'v0.2.0' '0.1.0') 'newer minor'
  Assert-True (Test-QunturNewer '0.10.0' '0.9.0') 'newer is numeric, not text order'
  Assert-True (Test-QunturNewer '0.1.0.1' '0.1.0') 'newer 4th part'
  Assert-True (-not (Test-QunturNewer 'v0.1.0' '0.1.0')) 'equal with v prefix is not newer'
  Assert-True (-not (Test-QunturNewer '0.1.0' 'v0.1.0.0')) 'equal 3 vs 4 parts is not newer'
  Assert-True (-not (Test-QunturNewer 'v0.0.9' '0.1.0')) 'older is not newer'
  Assert-True (-not (Test-QunturNewer 'junk' '0.1.0')) 'junk candidate is not newer'
  Assert-True (Test-QunturNewer '0.0.1' 'junk') 'junk current counts as 0.0.0'
  Assert-Eq (Format-QunturVersion ([version]'0.1.0.0')) '0.1.0' 'format drops zero revision'
  Assert-Eq (Format-QunturVersion ([version]'1.2.3.4')) '1.2.3.4' 'format keeps revision'
  $lp = New-TestFile 'Quntur-setup.exe' 'x'; $ld = New-TestFile 'Quntur-setup (1).exe' 'x'
  Assert-True ($null -eq (Resolve-QunturLocalPath $lp 'portable')) 'portable refuses the setup exe'
  Assert-Eq (Resolve-QunturLocalPath $lp 'installed') $lp 'installed takes the setup exe'
  Assert-Eq (Resolve-QunturLocalPath $ld 'installed') $ld 'browser-renamed download accepted'
  $ver = ([IO.File]::ReadAllText((Join-Path $root 'VERSION'))).Trim()
  Assert-True ($ver -match '^\d+\.\d+\.\d+$') 'VERSION file is x.y.z'
  Assert-Eq (Get-QunturVersion $root) $ver 'Get-QunturVersion reads VERSION'
  Assert-Eq (Get-QunturVersion $tmp) '0.0.0' 'Get-QunturVersion fallback'

  # ---- asset per edition ----
  Assert-Eq (Get-QunturAssetName 'installed') 'Quntur-setup.exe' 'asset installed'
  Assert-Eq (Get-QunturAssetName 'portable') 'Quntur-portable.exe' 'asset portable'
  Assert-Eq (Get-QunturAssetName 'PORTABLE') 'Quntur-portable.exe' 'asset edition is case-insensitive'
  Assert-True ($null -eq (Get-QunturAssetName '')) 'no asset without edition'
  Assert-True ($null -eq (Get-QunturAssetName 'other')) 'no asset for unknown edition'
  $base = 'https://github.com/InkaNode/quntur/releases/download/v0.2.0/'
  $assets = @(
    [pscustomobject]@{ name = 'Quntur-portable.exe'; browser_download_url = $base + 'Quntur-portable.exe' },
    [pscustomobject]@{ name = 'Quntur-setup.exe'; browser_download_url = $base + 'Quntur-setup.exe' },
    [pscustomobject]@{ name = 'SHA256SUMS.txt'; browser_download_url = $base + 'SHA256SUMS.txt' },
    [pscustomobject]@{ name = 'notes.txt'; browser_download_url = $base + 'notes.txt' })
  $a = Select-QunturAsset $assets 'installed'
  Assert-Eq $a.Exe ($base + 'Quntur-setup.exe') 'pick setup for installed'
  Assert-Eq $a.Sums ($base + 'SHA256SUMS.txt') 'pick sums for installed'
  Assert-Eq (Select-QunturAsset $assets 'portable').Exe ($base + 'Quntur-portable.exe') 'pick portable exe'
  Assert-True ($null -eq (Select-QunturAsset $assets '')) 'no pick without edition'
  Assert-True ($null -eq (Select-QunturAsset @($assets[0], $assets[3]) 'portable')) 'no pick without SHA256SUMS.txt'
  Assert-True ($null -eq (Select-QunturAsset @($assets[1], $assets[2]) 'portable')) 'no pick without the edition exe'
  $evil = @([pscustomobject]@{ name = 'Quntur-setup.exe'; browser_download_url = 'https://evil.example/Quntur-setup.exe' }, $assets[2])
  Assert-True ($null -eq (Select-QunturAsset $evil 'installed')) 'no pick when the exe URL is off-list'

  # ---- URL allowlist ----
  Assert-True (Test-QunturUrl ($base + 'Quntur-setup.exe')) 'release URL allowed'
  foreach ($bad in 'http://github.com/InkaNode/quntur/releases/download/v1/a.exe',
    'https://evil.example/InkaNode/quntur/releases/download/v1/a.exe',
    'https://github.com.evil.example/InkaNode/quntur/releases/download/v1/a.exe',
    'https://github.com@evil.example/InkaNode/quntur/releases/download/v1/a.exe',
    'https://github.com/InkaNode/other/releases/download/v1/a.exe',
    'https://github.com/OtherUser/quntur/releases/download/v1/a.exe',
    'https://github.com/InkaNode/quntur2/releases/download/v1/a.exe',
    'https://github.com/InkaNode/quntur/releases/latest',
    'https://github.com/InkaNode/quntur/releases/download/../../../evil/a.exe',
    'https://github.com/InkaNode/quntur/releases/download/%2e%2e/a.exe',
    'https://api.github.com/repos/InkaNode/quntur/releases/latest',
    'ftp://github.com/InkaNode/quntur/releases/download/v1/a.exe',
    'file:///C:/InkaNode/quntur/releases/download/a.exe', '', 'Quntur-setup.exe') {
    Assert-True (-not (Test-QunturUrl $bad)) "URL rejected [$bad]"
  }

  # ---- SHA256SUMS.txt ----
  $h1 = Get-Sha 'portable body'; $h2 = Get-Sha 'setup body'
  $sumsText = "$h1  Quntur-portable.exe`r`n$($h2.ToUpperInvariant()) *Quntur-setup.exe`r`nnot a sum line`r`n" + ('z' * 64) + "  bad.exe`r`n"
  $sums = Read-QunturSums $sumsText
  Assert-Eq $sums.Count 2 'sums: two valid entries'
  Assert-Eq $sums['quntur-portable.exe'] $h1 'sums: text mode entry'
  Assert-Eq $sums['quntur-setup.exe'] $h2 'sums: binary mode entry, hash lowercased'
  Assert-Eq (Read-QunturSums '').Count 0 'sums: empty text'
  $pf = New-TestFile 'Quntur-portable.exe' 'portable body'
  Assert-Eq (Get-QunturFileHash $pf) $h1 'file hash is lowercase sha256'
  Assert-Eq (Test-QunturSums $pf $sumsText 'Quntur-portable.exe') 'ok' 'sums ok'
  Assert-Eq (Test-QunturSums $pf $sumsText 'quntur-portable.EXE') 'ok' 'sums name is case-insensitive'
  Assert-Eq (Test-QunturSums $pf $sumsText 'Quntur-setup.exe') 'mismatch' 'sums mismatch (other file entry)'
  Assert-Eq (Test-QunturSums $pf ("$h2  Quntur-portable.exe`n") 'Quntur-portable.exe') 'mismatch' 'sums mismatch (wrong hash)'
  Assert-Eq (Test-QunturSums $pf "$h1  other.exe`n" 'Quntur-portable.exe') 'nosum' 'sums: no entry for the file'
  Assert-Eq (Test-QunturSums $pf '' 'Quntur-portable.exe') 'nosum' 'sums: empty sums text'

  # ---- release answer from GitHub ----
  function New-Rel([string]$tag, [bool]$draft = $false, [bool]$pre = $false, $as = $assets) { [pscustomobject]@{ tag_name = $tag; draft = $draft; prerelease = $pre; assets = $as } }
  $r = Resolve-QunturRelease (New-Rel 'v0.2.0') 'installed' '0.1.0'
  Assert-Eq $r.State 'new' 'release newer'; Assert-Eq $r.Version '0.2.0' 'release version text'; Assert-Eq $r.Exe ($base + 'Quntur-setup.exe') 'release exe url'
  Assert-Eq (Resolve-QunturRelease (New-Rel 'v0.1.0') 'installed' '0.1.0').State 'current' 'release equal'
  Assert-Eq (Resolve-QunturRelease (New-Rel 'v0.0.5') 'portable' '0.1.0').State 'current' 'release older'
  Assert-Eq (Resolve-QunturRelease (New-Rel 'v0.2.0' $true) 'installed' '0.1.0').State 'error' 'draft skipped'
  Assert-Eq (Resolve-QunturRelease (New-Rel 'v0.2.0' $false $true) 'installed' '0.1.0').State 'error' 'prerelease skipped'
  Assert-Eq (Resolve-QunturRelease (New-Rel 'nightly') 'installed' '0.1.0').State 'error' 'bad tag'
  Assert-Eq (Resolve-QunturRelease (New-Rel 'v0.2.0' $false $false @($assets[1])) 'installed' '0.1.0').Err 'upd.err.rel' 'release without sums'
  Assert-Eq (Resolve-QunturRelease (New-Rel 'v0.2.0') '' '0.1.0').Err 'upd.st.nosrc' 'release without edition'
  Assert-Eq (Resolve-QunturRelease $null 'installed' '0.1.0').State 'error' 'null release'
  $json = '{"tag_name":"v0.3.0","draft":false,"prerelease":false,"assets":[{"name":"Quntur-portable.exe","browser_download_url":"' + $base + 'Quntur-portable.exe"},{"name":"SHA256SUMS.txt","browser_download_url":"' + $base + 'SHA256SUMS.txt"}]}'
  $rj = Resolve-QunturRelease ($json | ConvertFrom-Json) 'portable' '0.1.0'
  Assert-Eq $rj.Version '0.3.0' 'release parsed from JSON text'

  # ---- config.json "update" section ----
  $d = ConvertTo-QunturUpdateCfg $null
  Assert-Eq $d.source 'github' 'cfg default source'; Assert-Eq $d.auto $true 'cfg default auto'; Assert-Eq $d.path '' 'cfg default path'; Assert-Eq $d.last '' 'cfg default last'
  $c = ConvertTo-QunturUpdateCfg ('{"source":"local","path":"C:\\x\\y","auto":false,"last":"20260101T120000Z"}' | ConvertFrom-Json)
  Assert-Eq $c.source 'local' 'cfg source'; Assert-Eq $c.path 'C:\x\y' 'cfg path'; Assert-Eq $c.auto $false 'cfg auto'; Assert-Eq $c.last '20260101T120000Z' 'cfg last'
  $c = ConvertTo-QunturUpdateCfg @{ source = 'ftp'; path = 5; auto = 'yes'; last = 'garbage' }
  Assert-Eq $c.source 'github' 'cfg bad source falls back'; Assert-Eq $c.path '' 'cfg bad path'; Assert-Eq $c.auto $true 'cfg bad auto'; Assert-Eq $c.last '' 'cfg bad last'
  $c = ConvertTo-QunturUpdateCfg @{ last = [datetime]::new(2026, 1, 1, 12, 0, 0, [DateTimeKind]::Utc) }
  Assert-Eq $c.last '20260101T120000Z' 'cfg last given as DateTime becomes the compact stamp'
  Assert-Eq (Format-QunturStamp ([datetime]::new(2026, 5, 6, 7, 8, 9, [DateTimeKind]::Utc))) '20260506T070809Z' 'stamp format'
  $now = [datetime]::new(2026, 6, 1, 12, 0, 0, [DateTimeKind]::Utc)
  Assert-True (Test-QunturDue '' $now) 'due: never checked'
  Assert-True (Test-QunturDue 'garbage' $now) 'due: unreadable stamp'
  Assert-True (-not (Test-QunturDue (Format-QunturStamp $now.AddHours(-23)) $now)) 'not due after 23 h'
  Assert-True (Test-QunturDue (Format-QunturStamp $now.AddHours(-24)) $now) 'due after 24 h'
  Assert-True (Test-QunturDue (Format-QunturStamp $now.AddDays(-3)) $now) 'due after 3 days'
  Assert-True (Test-QunturDue (Format-QunturStamp $now.AddHours(5)) $now) 'due when the stamp is in the future'

  # ---- local source ----
  $ld = Join-Path $tmp 'local'; [void](New-Item -ItemType Directory -Path $ld)
  $setupFile = Join-Path $ld 'Quntur-setup.exe'; [IO.File]::WriteAllText($setupFile, 'setup body')
  Assert-Eq (Resolve-QunturLocalPath $ld 'installed') $setupFile 'local folder -> edition exe'
  Assert-True ($null -eq (Resolve-QunturLocalPath $ld 'portable')) 'local folder without the edition exe'
  Assert-Eq (Resolve-QunturLocalPath $setupFile 'installed') $setupFile 'local exe file is taken as is'
  Assert-True ($null -eq (Resolve-QunturLocalPath (New-TestFile 'notes.txt' 'x') 'installed')) 'local non-exe rejected'
  Assert-True ($null -eq (Resolve-QunturLocalPath (Join-Path $tmp 'missing.exe') 'installed')) 'local missing file'
  Assert-True ($null -eq (Resolve-QunturLocalPath $ld '')) 'local without edition'
  $lv = Test-QunturLocalExe (Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe') '0.1.0'
  Assert-Eq $lv.Err 'upd.err.local' 'local exe with another ProductName rejected'
  Assert-Eq (Test-QunturLocalExe $setupFile '0.1.0').Err 'upd.err.local' 'local file without version info rejected'
  Assert-Eq (Test-QunturLocalExe (Join-Path $tmp 'nope.exe') '0.1.0').Err 'upd.err.local' 'local missing exe rejected'
  $distExe = Join-Path $root 'dist\Quntur-portable.exe'
  if (Test-Path -LiteralPath $distExe) {
    Assert-Eq (Test-QunturLocalExe $distExe '0.0.1').State 'new' 'built Quntur exe is newer than 0.0.1'
    Assert-Eq (Test-QunturLocalExe $distExe '999.0.0').State 'current' 'built Quntur exe is not newer than 999.0.0'
  }
  Assert-Eq (Test-QunturLocalSums $setupFile) 'nofile' 'local sums: none next to the file'
  [IO.File]::WriteAllText((Join-Path $ld 'SHA256SUMS.txt'), ((Get-Sha 'setup body') + "  Quntur-setup.exe`n"))
  Assert-Eq (Test-QunturLocalSums $setupFile) 'ok' 'local sums: ok'
  [IO.File]::WriteAllText((Join-Path $ld 'SHA256SUMS.txt'), ((Get-Sha 'other') + "  Quntur-setup.exe`n"))
  Assert-Eq (Test-QunturLocalSums $setupFile) 'mismatch' 'local sums: mismatch'
  [IO.File]::WriteAllText((Join-Path $ld 'SHA256SUMS.txt'), ((Get-Sha 'setup body') + "  other.exe`n"))
  Assert-Eq (Test-QunturLocalSums $setupFile) 'nosum' 'local sums: file lists other names only'

  # ---- refusals delete what was fetched and never return a path ----
  $before = Get-UpdDirs
  $rf = Get-QunturVerifiedFile @{ Kind = 'github'; Exe = 'https://evil.example/Quntur-setup.exe'; Sums = ($base + 'SHA256SUMS.txt') } 'installed' '0.1.0'
  Assert-True (-not $rf.Ok) 'github download from an off-list URL is refused'; Assert-Eq $rf.Err 'upd.err.rel' 'off-list URL error key'
  Assert-Eq (Get-UpdDirs) $before 'refused download leaves no temp folder'
  [IO.File]::WriteAllText((Join-Path $ld 'SHA256SUMS.txt'), ((Get-Sha 'other') + "  Quntur-setup.exe`n"))
  $rf = Get-QunturVerifiedFile @{ Kind = 'local'; Exe = $setupFile } 'installed' '0.1.0'
  Assert-True (-not $rf.Ok) 'local file that fails its SHA256SUMS.txt is refused'; Assert-Eq $rf.Err 'upd.err.hash' 'mismatch error key'
  Assert-Eq (Get-UpdDirs) $before 'refused local copy leaves no temp folder'
  [IO.File]::WriteAllText((Join-Path $ld 'SHA256SUMS.txt'), ((Get-Sha 'setup body') + "  other.exe`n"))
  $rf = Get-QunturVerifiedFile @{ Kind = 'local'; Exe = $setupFile } 'installed' '0.1.0'
  Assert-Eq $rf.Err 'upd.err.nosum' 'local sums file without an entry is refused'
  Assert-Eq (Get-UpdDirs) $before 'no-entry refusal leaves no temp folder'
  $rf = Invoke-QunturUpdate @{ Kind = 'local'; Exe = $setupFile } 'portable' '0.1.0' (Join-Path $tmp 'missing-portable.exe')
  Assert-Eq $rf.Err 'upd.err.exe' 'portable apply without a real exe path is refused'
  Assert-Eq (Invoke-QunturCheck @{ source = 'github'; path = '' } '' '0.1.0').Err 'upd.st.nosrc' 'check without edition: no updates'
  Assert-Eq (Invoke-QunturCheck @{ source = 'local'; path = '' } 'portable' '0.1.0').Err 'upd.err.nopath' 'local check without a path'
  Assert-Eq (Invoke-QunturCheck @{ source = 'local'; path = (Join-Path $tmp 'missing.exe') } 'portable' '0.1.0').Err 'upd.err.local' 'local check with a missing file'

  # ---- portable swap: running exe renamed to .old, new exe copied in place ----
  $pd = Join-Path $tmp 'portable'; [void](New-Item -ItemType Directory -Path $pd)
  $target = Join-Path $pd 'Quntur-portable.exe'; [IO.File]::WriteAllText($target, 'old exe')
  $newExe = New-TestFile 'new.exe' 'new exe'
  Install-QunturPortable $newExe $target
  Assert-Eq ([IO.File]::ReadAllText($target)) 'new exe' 'portable: new exe in place'
  Assert-Eq ([IO.File]::ReadAllText($target + '.old')) 'old exe' 'portable: previous exe kept as .old'
  Assert-True (-not (Test-Path -LiteralPath ($target + '.new'))) 'portable: no .new left'
  $threw = $false; try { Install-QunturPortable (Join-Path $tmp 'gone.exe') $target } catch { $threw = $true }
  Assert-True $threw 'portable: missing source throws'
  Assert-Eq ([IO.File]::ReadAllText($target)) 'new exe' 'portable: exe untouched when the copy fails'
  Clear-QunturLeftovers $target
  Assert-True (-not (Test-Path -LiteralPath ($target + '.old'))) 'leftover .old deleted on next start'
  Assert-True (Test-Path -LiteralPath $target) 'cleanup keeps the exe'

  # ---- the file stays ASCII ----
  Assert-True (-not ([IO.File]::ReadAllText((Join-Path $root 'ui\update.ps1')) -match '[^\x00-\x7F]')) 'update.ps1 is ASCII'
}
finally { Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue }
if ($script:fail) { Write-Host ("{0} of {1} checks FAILED" -f $script:fail, $script:n); exit 1 }
Write-Host ("OK: {0} checks passed" -f $script:n)
exit 0
