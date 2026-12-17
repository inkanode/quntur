# Quntur: updater logic (dot-sourced by ui.ps1 and by the background workers below). ASCII only.
# Only the UI checks for updates; guardian.ps1 (the background task) never touches the network.
# Pure helpers first (versions, assets, URLs, SHA256SUMS.txt), then the worker functions and scriptblocks that do network and file work.
# Exes are unsigned: the SHA256 check against SHA256SUMS.txt of the same release is the integrity gate. Nothing runs before it passes.

$QunturReleasePrefix = 'https://github.com/InkaNode/quntur/releases/download/'
$QunturApiUrl = 'https://api.github.com/repos/InkaNode/quntur/releases/latest'
$QunturAssets = @{ installed = 'Quntur-setup.exe'; portable = 'Quntur-portable.exe' }
$QunturSumsName = 'SHA256SUMS.txt'

# ---------- Pure helpers ----------
# "v1.2.3" / "1.2" / "1.2.3.4" -> [version] padded to four parts (0.1.0 equals 0.1.0.0). Anything else (pre-release tags, junk) -> $null.
function ConvertTo-QunturVersion([string]$s) {
  if (-not $s) { return $null }
  $m = [regex]::Match($s.Trim(), '^[vV]?(\d{1,5})\.(\d{1,5})(?:\.(\d{1,5}))?(?:\.(\d{1,5}))?$')
  if (-not $m.Success) { return $null }
  $p = @(1..4 | ForEach-Object { if ($m.Groups[$_].Success) { [int]$m.Groups[$_].Value } else { 0 } })
  [version]::new($p[0], $p[1], $p[2], $p[3])
}
# "0.1.0" for [version] 0.1.0.0; the fourth part only when it is not zero.
function Format-QunturVersion($v) {
  if ($null -eq $v) { return '' }
  $v = [version]$v
  if ($v.Revision -gt 0) { return $v.ToString(4) }
  '{0}.{1}.{2}' -f $v.Major, [math]::Max(0, $v.Minor), [math]::Max(0, $v.Build)
}
# $true when $candidate is a valid version strictly newer than $current. An unreadable current version counts as 0.0.0.
function Test-QunturNewer([string]$candidate, [string]$current) {
  $c = ConvertTo-QunturVersion $candidate
  if (-not $c) { return $false }
  $cur = ConvertTo-QunturVersion $current
  if (-not $cur) { $cur = [version]::new(0, 0, 0, 0) }
  $c -gt $cur
}
# Installed edition updates through Quntur-setup.exe, portable by replacing Quntur-portable.exe. Anything else (running from source): no update.
function Get-QunturAssetName([string]$edition) {
  $k = ([string]$edition).Trim().ToLowerInvariant()
  if ($QunturAssets.ContainsKey($k)) { $QunturAssets[$k] } else { $null }
}
# Download URLs are accepted only when they start with the project's release path on github.com over https.
function Test-QunturUrl([string]$url) {
  if (-not $url -or -not $url.StartsWith($QunturReleasePrefix, [StringComparison]::Ordinal)) { return $false }
  if ($url -match '[\s\\@]' -or $url -match '%2e|%2f|%5c') { return $false }
  $u = $null
  if (-not [Uri]::TryCreate($url, [UriKind]::Absolute, [ref]$u)) { return $false }
  if ($u.Scheme -ne 'https' -or $u.Host -ne 'github.com' -or $u.Port -ne 443 -or $u.UserInfo) { return $false }
  $u.AbsolutePath.StartsWith('/InkaNode/quntur/releases/download/', [StringComparison]::Ordinal)
}
# Picks the edition's exe and SHA256SUMS.txt from a release's asset list (objects with name and browser_download_url).
# Returns @{ Exe; Sums } with both URLs checked, or $null when either is missing or not an allowed URL.
function Select-QunturAsset($assets, [string]$edition) {
  $want = Get-QunturAssetName $edition
  if (-not $want) { return $null }
  $exe = $null; $sums = $null
  foreach ($a in @($assets)) {
    $n = [string]$a.name; $u = [string]$a.browser_download_url
    if ($n -ceq $want) { $exe = $u } elseif ($n -ceq $QunturSumsName) { $sums = $u }
  }
  if (-not (Test-QunturUrl $exe) -or -not (Test-QunturUrl $sums)) { return $null }
  @{ Exe = $exe; Sums = $sums }
}
# sha256sum format: "<64 hex>  <name>" (text) or "<64 hex> *<name>" (binary). Returns name (lowercase) -> hash (lowercase). Bad lines are skipped.
function Read-QunturSums([string]$text) {
  $h = @{}
  foreach ($line in ([string]$text -split "`r?`n")) {
    $m = [regex]::Match($line, '^([0-9a-fA-F]{64}) [ *]([^\r\n]+?)\s*$')
    if ($m.Success) { $h[$m.Groups[2].Value.ToLowerInvariant()] = $m.Groups[1].Value.ToLowerInvariant() }
  }
  $h
}
function Get-QunturFileHash([string]$path) {
  $sha = [Security.Cryptography.SHA256]::Create()
  $fs = [IO.File]::OpenRead($path)
  try { ([BitConverter]::ToString($sha.ComputeHash($fs)) -replace '-', '').ToLowerInvariant() } finally { $fs.Dispose(); $sha.Dispose() }
}
# 'ok' when the file's hash equals the entry for $name in the sums text; 'nosum' when there is no entry; 'mismatch' otherwise.
function Test-QunturSums([string]$path, [string]$sumsText, [string]$name) {
  $sums = Read-QunturSums $sumsText
  $k = $name.ToLowerInvariant()
  if (-not $sums.ContainsKey($k)) { return 'nosum' }
  if ((Get-QunturFileHash $path) -eq $sums[$k]) { 'ok' } else { 'mismatch' }
}
# Version of the running app: the VERSION file at the app root (0.0.0 when it is missing).
function Get-QunturVersion([string]$root) {
  try { $v = ConvertTo-QunturVersion ([IO.File]::ReadAllText((Join-Path $root 'VERSION'))); if ($v) { return (Format-QunturVersion $v) } } catch { }
  '0.0.0'
}
# Compact UTC stamp for config.json. Not ISO-8601 on purpose: JSON readers that turn date strings into DateTime would re-write it differently.
function Format-QunturStamp([datetime]$d) { $d.ToUniversalTime().ToString("yyyyMMdd'T'HHmmss'Z'", [Globalization.CultureInfo]::InvariantCulture) }
function ConvertFrom-QunturStamp($s) {
  if ($s -is [datetime]) { return $s.ToUniversalTime() }
  $d = [datetime]::MinValue
  if ([datetime]::TryParseExact([string]$s, "yyyyMMdd'T'HHmmss'Z'", [Globalization.CultureInfo]::InvariantCulture, [Globalization.DateTimeStyles]::AssumeUniversal -bor [Globalization.DateTimeStyles]::AdjustToUniversal, [ref]$d)) { return $d }
  $null
}
# Auto-check runs at most once per 24 h: due when never checked, unreadable, in the future, or 24 h or more ago.
function Test-QunturDue($last, [datetime]$now) {
  $d = ConvertFrom-QunturStamp $last
  if (-not $d) { return $true }
  $age = $now.ToUniversalTime() - $d
  ($age -lt [TimeSpan]::Zero) -or ($age -ge [TimeSpan]::FromHours(24))
}
# config.json "update" section (PSCustomObject, hashtable or $null) -> { source; path; auto; last } with defaults for anything missing or invalid.
function ConvertTo-QunturUpdateCfg($o) {
  $c = @{ source = 'github'; path = ''; auto = $true; last = '' }
  if ($null -eq $o) { return $c }
  $get = { param($k) if ($o -is [System.Collections.IDictionary]) { $o[$k] } else { $o.PSObject.Properties[$k].Value } }
  try {
    $s = [string](& $get 'source'); if ($s -eq 'github' -or $s -eq 'local') { $c.source = $s }
    $p = & $get 'path'; if ($p -is [string]) { $c.path = $p }
    $a = & $get 'auto'; if ($a -is [bool]) { $c.auto = $a }
    $d = ConvertFrom-QunturStamp (& $get 'last'); if ($d) { $c.last = Format-QunturStamp $d }
  } catch { }
  $c
}
# Decides what a GitHub "latest release" answer means for this edition and version. $rel is the parsed JSON.
# Returns @{ State = 'new'|'current'|'error'; Version; Exe; Sums; Err } (Err is a lang key).
function Resolve-QunturRelease($rel, [string]$edition, [string]$current) {
  if (-not (Get-QunturAssetName $edition)) { return @{ State = 'error'; Err = 'upd.st.nosrc' } }
  if ($null -eq $rel -or $rel.draft -eq $true -or $rel.prerelease -eq $true) { return @{ State = 'error'; Err = 'upd.err.rel' } }
  $v = ConvertTo-QunturVersion ([string]$rel.tag_name)
  if (-not $v) { return @{ State = 'error'; Err = 'upd.err.rel' } }
  $ver = Format-QunturVersion $v
  if (-not (Test-QunturNewer $ver $current)) { return @{ State = 'current'; Version = $ver } }
  $a = Select-QunturAsset $rel.assets $edition
  if (-not $a) { return @{ State = 'error'; Err = 'upd.err.rel' } }
  @{ State = 'new'; Version = $ver; Exe = $a.Exe; Sums = $a.Sums }
}
# Local source: a .exe file, or a folder holding the edition's exe. Returns the full path or $null.
function Resolve-QunturLocalPath([string]$path, [string]$edition) {
  $name = Get-QunturAssetName $edition
  if (-not $name -or -not $path) { return $null }
  try {
    if (Test-Path -LiteralPath $path -PathType Container) { $f = Join-Path $path $name }
    else { $f = $path; if ([IO.Path]::GetExtension($f) -ne '.exe' -or -not ([IO.Path]::GetFileNameWithoutExtension($f) -like ([IO.Path]::GetFileNameWithoutExtension($name) + '*'))) { return $null } } # the other edition's exe is refused ("Quntur-setup (1).exe" passes)
    if (Test-Path -LiteralPath $f -PathType Leaf) { return (Get-Item -LiteralPath $f).FullName }
  } catch { }
  $null
}
# Local exe check: ProductName must be Quntur and its version newer than $current. Returns @{ State = 'new'|'current'|'error'; Version; Path; Err }.
function Test-QunturLocalExe([string]$file, [string]$current) {
  try { $vi = (Get-Item -LiteralPath $file).VersionInfo } catch { return @{ State = 'error'; Err = 'upd.err.local' } }
  if ([string]$vi.ProductName -ne 'Quntur') { return @{ State = 'error'; Err = 'upd.err.local' } }
  $raw = [string]$vi.ProductVersion; if (-not (ConvertTo-QunturVersion $raw)) { $raw = [string]$vi.FileVersion }
  $v = ConvertTo-QunturVersion $raw
  if (-not $v) { return @{ State = 'error'; Err = 'upd.err.local' } }
  $ver = Format-QunturVersion $v
  if (-not (Test-QunturNewer $ver $current)) { return @{ State = 'current'; Version = $ver } }
  @{ State = 'new'; Version = $ver; Path = $file }
}
# If a SHA256SUMS.txt sits next to the file, the file must match it. 'nofile' (no sums file: nothing to check) / 'ok' / 'nosum' (file without an entry) / 'mismatch'.
function Test-QunturLocalSums([string]$file) {
  $sf = Join-Path (Split-Path -Parent $file) $QunturSumsName
  if (-not (Test-Path -LiteralPath $sf -PathType Leaf)) { return 'nofile' }
  if ((Get-Item -LiteralPath $sf).Length -gt 1MB) { return 'mismatch' }
  Test-QunturSums $file ([IO.File]::ReadAllText($sf)) ([IO.Path]::GetFileName($file))
}

# ---------- Workers (network and file work; they run off the UI thread, see Start-Async in ui.ps1) ----------
# Check: GitHub (latest release) or the local path. Never installs anything.
function Invoke-QunturCheck($cfg, [string]$edition, [string]$current) {
  if (-not (Get-QunturAssetName $edition)) { return @{ State = 'error'; Err = 'upd.st.nosrc' } }
  if ($cfg.source -eq 'local') {
    $f = Resolve-QunturLocalPath ([string]$cfg.path) $edition
    if (-not $f) { return @{ State = 'error'; Err = $(if ([string]$cfg.path) { 'upd.err.local' } else { 'upd.err.nopath' }) } }
    $r = Test-QunturLocalExe $f $current
    if ($r.State -eq 'new') {
      $s = Test-QunturLocalSums $f
      if ($s -eq 'mismatch') { return @{ State = 'error'; Err = 'upd.err.hash' } }
      if ($s -eq 'nosum') { return @{ State = 'error'; Err = 'upd.err.nosum' } }
      $r.Kind = 'local'; $r.Exe = $f
    }
    return $r
  }
  try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $ProgressPreference = 'SilentlyContinue'
    $rel = Invoke-RestMethod -Uri $QunturApiUrl -Headers @{ Accept = 'application/vnd.github+json' } -UserAgent ('Quntur/' + $current) -TimeoutSec 15
  } catch { return @{ State = 'error'; Err = 'upd.err.net'; Detail = $_.Exception.Message } }
  $r = Resolve-QunturRelease $rel $edition $current
  if ($r.State -eq 'new') { $r.Kind = 'github'; $r.Tag = [string]$rel.tag_name }
  $r
}
function Save-QunturUrl([string]$url, [string]$dest, [long]$maxBytes, [string]$current) {
  if (-not (Test-QunturUrl $url)) { throw 'download URL not allowed' }
  [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
  $ProgressPreference = 'SilentlyContinue'
  $r = Invoke-WebRequest -Uri $url -OutFile $dest -PassThru -UseBasicParsing -UserAgent ('Quntur/' + $current) -TimeoutSec 60
  if ($r.BaseResponse.ResponseUri.Scheme -ne 'https') { throw 'download was redirected away from https' }
  if ((Get-Item -LiteralPath $dest).Length -gt $maxBytes) { throw 'download is too large' }
}
# Verified copy of the update in a fresh temp folder: GitHub = download exe + SHA256SUMS.txt of the same release; local = copy.
# Refuses (and deletes the folder) on a mismatch or a missing sum for GitHub; local verifies against SHA256SUMS.txt only when it exists.
# Returns @{ Ok; Path; Hash; Err; Detail }.
function Get-QunturVerifiedFile($info, [string]$edition, [string]$current) {
  $name = Get-QunturAssetName $edition
  $dir = Join-Path ([IO.Path]::GetTempPath()) ('Quntur-update-' + [guid]::NewGuid().ToString('N'))
  $dst = Join-Path $dir $name
  try {
    if (-not $name) { return @{ Ok = $false; Err = 'upd.st.nosrc' } }
    [void](New-Item -ItemType Directory -Path $dir)
    if ($info.Kind -eq 'local') {
      $src = [string]$info.Exe
      $pre = Test-QunturLocalSums $src
      if ($pre -eq 'mismatch') { throw 'upd.err.hash' }
      if ($pre -eq 'nosum') { throw 'upd.err.nosum' }
      Copy-Item -LiteralPath $src -Destination $dst
      $chk = Test-QunturLocalExe $dst $current
      if ($chk.State -ne 'new') { throw 'upd.err.local' }
      if ($pre -eq 'ok') {
        $sf = Join-Path (Split-Path -Parent $src) $QunturSumsName
        if ((Test-QunturSums $dst ([IO.File]::ReadAllText($sf)) ([IO.Path]::GetFileName($src))) -ne 'ok') { throw 'upd.err.hash' }
      }
    }
    else {
      if (-not (Test-QunturUrl ([string]$info.Exe)) -or -not (Test-QunturUrl ([string]$info.Sums))) { throw 'upd.err.rel' }
      $sumsFile = Join-Path $dir $QunturSumsName
      Save-QunturUrl ([string]$info.Sums) $sumsFile 1MB $current
      Save-QunturUrl ([string]$info.Exe) $dst 200MB $current
      $res = Test-QunturSums $dst ([IO.File]::ReadAllText($sumsFile)) $name
      if ($res -eq 'nosum') { throw 'upd.err.nosum' }
      if ($res -ne 'ok') { throw 'upd.err.hash' }
    }
    return @{ Ok = $true; Path = $dst; Hash = (Get-QunturFileHash $dst) }
  }
  catch {
    Remove-Item -LiteralPath $dir -Recurse -Force -ErrorAction SilentlyContinue
    $k = if ($_.Exception.Message -match '^upd\.err\.[a-z]+$') { $_.Exception.Message } else { 'upd.err.net' }
    return @{ Ok = $false; Err = $k; Detail = $_.Exception.Message }
  }
}
# Portable: rename the (possibly running) exe to <name>.old, copy the new one in its place; undo the rename if the copy fails.
function Install-QunturPortable([string]$newExe, [string]$target) {
  $old = $target + '.old'
  $tmp = $target + '.new'
  Copy-Item -LiteralPath $newExe -Destination $tmp -Force
  try {
    if (Test-Path -LiteralPath $old) { Remove-Item -LiteralPath $old -Force }
    Move-Item -LiteralPath $target -Destination $old -Force
    try { Move-Item -LiteralPath $tmp -Destination $target -Force }
    catch { Move-Item -LiteralPath $old -Destination $target -Force; throw }
  } finally { Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue }
}
# Starts $exe once process $waitPid has exited (the UI holds a single-instance mutex until it is gone).
function Start-QunturAfterExit([string]$exe, [int]$waitPid) {
  $q = $exe.Replace("'", "''")
  $s = "try { Wait-Process -Id $waitPid -Timeout 60 -ErrorAction SilentlyContinue } catch { }; Start-Process -FilePath '$q'"
  $enc = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($s))
  Start-Process -FilePath (Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe') -WindowStyle Hidden -ArgumentList @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-WindowStyle', 'Hidden', '-EncodedCommand', $enc)
}
# Apply: verified download/copy, hash re-checked right before use, then installed -> run Quntur-setup.exe, portable -> replace the exe and restart it.
# The caller closes the UI when this returns Ok. Returns @{ Ok; Err; Detail }.
function Invoke-QunturUpdate($info, [string]$edition, [string]$current, [string]$portableExe) {
  $target = $null
  if ($edition -eq 'portable') {
    $target = $portableExe
    if (-not $target -and $env:QUNTUR_EXE) { $target = $env:QUNTUR_EXE }
    if (-not $target -or -not (Test-Path -LiteralPath $target -PathType Leaf) -or [IO.Path]::GetExtension($target) -ne '.exe') { return @{ Ok = $false; Err = 'upd.err.exe' } }
  }
  $v = Get-QunturVerifiedFile $info $edition $current
  if (-not $v.Ok) { return $v }
  try {
    if ((Get-QunturFileHash $v.Path) -ne $v.Hash) { throw 'upd.err.hash' }
    if ($edition -eq 'installed') { Start-Process -FilePath $v.Path }
    else { Install-QunturPortable $v.Path $target; Start-QunturAfterExit $target $PID }
    return @{ Ok = $true }
  }
  catch {
    Remove-Item -LiteralPath (Split-Path -Parent $v.Path) -Recurse -Force -ErrorAction SilentlyContinue
    $k = if ($_.Exception.Message -match '^upd\.err\.[a-z]+$') { $_.Exception.Message } else { 'upd.err.apply' }
    return @{ Ok = $false; Err = $k; Detail = $_.Exception.Message }
  }
}
# Start-up housekeeping: delete <exe>.old left by a portable update and update folders in %TEMP% older than a day.
function Clear-QunturLeftovers([string]$portableExe) {
  try { if ($portableExe -and (Test-Path -LiteralPath ($portableExe + '.old'))) { Remove-Item -LiteralPath ($portableExe + '.old') -Force } } catch { }
  try {
    foreach ($d in @(Get-ChildItem -LiteralPath ([IO.Path]::GetTempPath()) -Directory -Filter 'Quntur-update-*' -ErrorAction SilentlyContinue)) {
      if ($d.LastWriteTime -lt (Get-Date).AddDays(-1)) { Remove-Item -LiteralPath $d.FullName -Recurse -Force -ErrorAction SilentlyContinue }
    }
  } catch { }
}

# Scriptblocks for Start-Async: each runs in a fresh runspace, so it dot-sources this file first ($lib).
$UpdCheckSb = { param($lib, $cfg, $edition, $current) . $lib; Invoke-QunturCheck $cfg $edition $current }
$UpdApplySb = { param($lib, $info, $edition, $current, $exe) . $lib; Invoke-QunturUpdate $info $edition $current $exe }
$UpdCleanSb = { param($lib, $exe) . $lib; Clear-QunturLeftovers $exe }
