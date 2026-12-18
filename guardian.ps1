# Quntur (formerly Guardian de Windows): turns off telemetry, advertising and sponsored apps without removing system components.
# The tweaks live in tweaks.psd1 (the catalog); this script is the engine that checks, applies and undoes them.
# Usage (PowerShell as administrator):
#   .\guardian.ps1 -Check              only reports what is out of place
#   .\guardian.ps1                     fixes it and logs to guardian.log
#   .\guardian.ps1 -Install            fixes it and creates the task that repeats this at sign-in and after every update
#   .\guardian.ps1 -TaskOnly           only creates the -Install task, fixes nothing (used by the installer)
#   .\guardian.ps1 -Juegos             keeps only the Xbox parts that Halo, Minecraft and others need (remembered)
#   .\guardian.ps1 -SinJuegos          removes all the Xbox parts again
#   .\guardian.ps1 -Deshacer id1,id2   undoes those tweaks and removes them from config.json (ids from tweaks.psd1)
#   .\guardian.ps1 -Conservar n1,n2    keeps those apps inside a tweak that removes several: adds them to "keep" in config.json
#                                      (names exactly as in the catalog, e.g. *Netflix*). If Quntur had already removed them, it reinstalls them
#                                      (Undo-AppxAction, or says it must be done by hand when there is no StoreId) and deletes their record in estado.json
#   .\guardian.ps1 -NoConservar n1,n2  takes them out of "keep": the next fix removes them (does not change the system by itself)
#                                      Only Appx apps with State 'Absent' of tweaks without a Group count; Group tweaks (xbox.*) ignore "keep".
#   .\guardian.ps1 -Solo id1,id2       fixes only those tweaks (the ones enabled in config.json); the rest are not touched and keep their state and revision.
#                                      With -Check it only checks those. Unknown or not enabled ids are ignored with a note in the journal.
#   .\guardian.ps1 -UI [-Tray]         opens the interface (ui\ui.ps1); -Tray leaves it in the tray
# Files next to the script: config.json v2 (version, profile, enabled, off, keep, lang, tray, update), estado.json (previous state, for undo),
# revision.json (date, mode and notes per tweak from the last check or fix; each note is { k, a }),
# registro.jsonl (journal: one JSON line per check, fix or undo; the interface shows it in its own language).
#   .\guardian.ps1 -Adopt              only records in config.json the tweaks that were already in place (fixes and reports nothing)
# Every run (also -Check and -Adopt) adopts the catalog tweaks that are already in place and missing from config.json:
# it is the only thing -Check writes. Tweaks of a Group, Custom ones and ids in "off" (turned off on purpose) are not adopted.
param([switch]$Check, [switch]$Install, [switch]$TaskOnly, [switch]$Juegos, [switch]$SinJuegos, [string[]]$Deshacer, [switch]$UI, [switch]$Tray, [switch]$Adopt, [string[]]$Conservar, [string[]]$NoConservar, [string[]]$Solo)
if ($UI) { & (Join-Path $PSScriptRoot 'ui\ui.ps1') -Tray:$Tray; return }
# Edition marker: edition.txt next to this script is generated into the exe package by dev\build-exe.ps1.
# Returns 'portable', 'installed' or '' (running from source = full features).
function Get-QunturEdition {
  $f = Join-Path $PSScriptRoot 'edition.txt'
  if (-not (Test-Path -LiteralPath $f)) { return '' }
  try { $e = ([IO.File]::ReadAllText($f)).Trim().ToLowerInvariant() } catch { return '' }
  if ($e -eq 'portable' -or $e -eq 'installed') { return $e }
  return ''
}
# The portable edition never registers scheduled tasks: refuse before any admin check or registration.
if (($Install -or $TaskOnly) -and (Get-QunturEdition) -eq 'portable') {
  $refuse = '-Install is not available in the portable edition of Quntur. Use the installed edition (Quntur-setup.exe) to register the scheduled task.'
  try { Add-Content -LiteralPath (Join-Path $PSScriptRoot 'guardian.log') -Value ('{0} {1}' -f (Get-Date -Format 's'), $refuse) } catch {}
  Write-Output $refuse
  exit 2
}
# Task registration is one function: -Install calls it after the fix pass, -TaskOnly calls it alone.
function Register-QunturTask([string]$taskScript) {
  $user = "$env:USERDOMAIN\$env:USERNAME"
  $xml = @"
<?xml version="1.0" encoding="UTF-16"?>
<Task version="1.4" xmlns="http://schemas.microsoft.com/windows/2004/02/mit/task">
  <Triggers>
    <LogonTrigger><Enabled>true</Enabled><UserId>$user</UserId><Delay>PT2M</Delay></LogonTrigger>
    <EventTrigger><Enabled>true</Enabled><Delay>PT5M</Delay>
      <Subscription>&lt;QueryList&gt;&lt;Query Id="0" Path="System"&gt;&lt;Select Path="System"&gt;*[System[Provider[@Name='Microsoft-Windows-WindowsUpdateClient'] and EventID=19]]&lt;/Select&gt;&lt;/Query&gt;&lt;/QueryList&gt;</Subscription>
    </EventTrigger>
  </Triggers>
  <Principals><Principal id="Author"><UserId>$user</UserId><LogonType>InteractiveToken</LogonType><RunLevel>HighestAvailable</RunLevel></Principal></Principals>
  <Settings>
    <MultipleInstancesPolicy>IgnoreNew</MultipleInstancesPolicy>
    <DisallowStartIfOnBatteries>false</DisallowStartIfOnBatteries>
    <StopIfGoingOnBatteries>false</StopIfGoingOnBatteries>
    <ExecutionTimeLimit>PT30M</ExecutionTimeLimit>
    <Hidden>true</Hidden>
  </Settings>
  <Actions Context="Author"><Exec><Command>conhost.exe</Command><Arguments>--headless powershell.exe -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "$taskScript"</Arguments></Exec></Actions>
</Task>
"@
  if (Get-ScheduledTask -TaskName 'Guardian de Windows' -ErrorAction SilentlyContinue) { Unregister-ScheduledTask -TaskName 'Guardian de Windows' -Confirm:$false }
  if (Get-ScheduledTask -TaskName 'Kuntur' -ErrorAction SilentlyContinue) { Unregister-ScheduledTask -TaskName 'Kuntur' -Confirm:$false } # legacy
  Register-ScheduledTask -TaskName 'Quntur' -Xml $xml -Force | Out-Null
  T 'task.done' @{ user = "$user" }
}

$JuegosFlag = Join-Path $PSScriptRoot 'juegos.on'
$CatalogFile = Join-Path $PSScriptRoot 'tweaks.psd1'
$ConfigFile = Join-Path $PSScriptRoot 'config.json'
$StateFile = Join-Path $PSScriptRoot 'estado.json'
$RevisionFile = Join-Path $PSScriptRoot 'revision.json'
if (-not $Check) {
  if ($Juegos) { New-Item $JuegosFlag -ItemType File -Force | Out-Null }
  if ($SinJuegos) { Remove-Item $JuegosFlag -ErrorAction SilentlyContinue }
}
$modoJuegos = $Juegos -or ((Test-Path $JuegosFlag) -and -not $SinJuegos)

$Log = Join-Path $PSScriptRoot 'guardian.log'
# Live progress for the UI: progreso.json { pid, mode (fix|check|undo), i = tweaks done, n = tweaks in this pass, id }. Atomic write, throttled, deleted when the pass ends.
$ProgressFile = Join-Path $PSScriptRoot 'progreso.json'
$script:PgWatch = [Diagnostics.Stopwatch]::StartNew(); $script:PgLast = -1000
function Set-RunProgress([string]$mode, [int]$i, [int]$n, [string]$id, [switch]$Force) {
  try {
    $now = $script:PgWatch.ElapsedMilliseconds
    if (-not $Force -and ($now - $script:PgLast) -lt 150) { return }
    $script:PgLast = $now
    $tmp = "$ProgressFile.tmp"
    [IO.File]::WriteAllText($tmp, (ConvertTo-Json -InputObject ([ordered]@{ pid = $PID; mode = $mode; i = $i; n = $n; id = $id }) -Compress), (New-Object Text.UTF8Encoding $false))
    Move-Item -LiteralPath $tmp -Destination $ProgressFile -Force
  } catch {}
}
function Clear-RunProgress { try { Remove-Item -LiteralPath $ProgressFile -Force -ErrorAction SilentlyContinue } catch {} }
$Journal = Join-Path $PSScriptRoot 'registro.jsonl'
# Entries of the run: @{ id; m = Msg; c = $true if it counts as a change }
$entries = New-Object System.Collections.Generic.List[object]

# ---------- JSON: read and write (atomic write: temp file + rename) ----------
function ConvertTo-Hash($o) {
  if ($o -is [System.Management.Automation.PSCustomObject]) {
    $h = @{}
    foreach ($p in $o.PSObject.Properties) { $h[$p.Name] = ConvertTo-Hash $p.Value }
    return $h
  }
  if ($o -is [array]) { return , @($o | ForEach-Object { ConvertTo-Hash $_ }) }
  return $o
}
function Read-Json($file) {
  if (Test-Path $file) { ConvertTo-Hash (Get-Content $file -Raw -Encoding UTF8 | ConvertFrom-Json) }
}
function Save-Json($file, $obj) {
  $tmp = "$file.$([guid]::NewGuid().ToString('N')).tmp"
  try {
    [IO.File]::WriteAllText($tmp, (ConvertTo-Json -InputObject $obj -Depth 10), (New-Object Text.UTF8Encoding $false))
    if ([IO.File]::Exists($file)) { [IO.File]::Replace($tmp, $file, [NullString]::Value) }
    else { [IO.File]::Move($tmp, $file) }
  }
  finally { Remove-Item -LiteralPath $tmp -ErrorAction SilentlyContinue }
}

# ---------- Language and texts (lang\<code>.psd1), same rules as the interface ----------
$LangDir = Join-Path $PSScriptRoot 'lang'
$LangCodes = 'es', 'en', 'pt', 'qu', 'fr', 'de', 'it'
function Get-LangCode {
  $c = $null
  try {
    $o = Read-Json $ConfigFile
    if ($o -and $o.ContainsKey('lang') -and ($LangCodes -contains [string]$o.lang)) { $c = [string]$o.lang }
  } catch { }
  if (-not $c) {
    $c = [Globalization.CultureInfo]::CurrentUICulture.TwoLetterISOLanguageName.ToLowerInvariant()
    if ($c -eq 'quz' -or $c -eq 'quy') { $c = 'qu' }
    if ($LangCodes -notcontains $c) { $c = 'en' }
  }
  $c
}
$Lang = Get-LangCode
$Dict = @{}
function Get-Dict([string]$c) {
  if (-not $Dict.ContainsKey($c)) {
    $f = Join-Path $LangDir "$c.psd1"
    $d = @{}
    if (Test-Path $f) { try { $d = & { $sb = [scriptblock]::Create([IO.File]::ReadAllText($f)); $sb.CheckRestrictedLanguage([string[]]@(), [string[]]@('null', 'true', 'false'), $false); & $sb } } catch { $d = @{} } }
    $Dict[$c] = $d
  }
  $Dict[$c]
}
# T(key, @{n=..}): plural 'one|other' when n is given (fr and pt: singular for n<2); missing key -> es -> the key
function T([string]$k, $v = $null) {
  $s = (Get-Dict $script:Lang)[$k]
  if ($s -isnot [string]) { $s = (Get-Dict 'es')[$k] }
  if ($s -isnot [string]) { return $k }
  if ($v -and $v.ContainsKey('n') -and $s.Contains('|')) {
    $p = $s.Split('|'); $n = [int]$v.n
    $one = if ($script:Lang -eq 'fr' -or $script:Lang -eq 'pt') { $n -lt 2 } else { $n -eq 1 }
    $s = if ($one) { $p[0] } else { $p[1] }
  }
  if ($v) { $s = [regex]::Replace($s, '\{(\w+)\}', { param($m) $x = $m.Groups[1].Value; if ($v.ContainsKey($x)) { [string]$v[$x] } else { $m.Value } }) }
  $s
}
# Notes are data (key + arguments); the text is built when they are shown, in the current language.
function Msg([string]$k, $a = $null) { @{ k = $k; a = $(if ($a) { $a } else { @{} }) } }
function Format-Msg($m) {
  $v = @{}
  if ($m.a) { foreach ($key in $m.a.Keys) { $v[$key] = $m.a[$key] } }
  if ($v.ContainsKey('id') -and $v.id) {
    $id = [string]$v.id
    $nk = "tw.$id.name"
    $nm = (Get-Dict $script:Lang)[$nk]
    if ($nm -isnot [string]) { $nm = (Get-Dict 'es')[$nk] }
    if ($nm -isnot [string]) { $nm = if ($byId -and $byId.ContainsKey($id)) { [string]$byId[$id].Name } else { $id } }
    $v['tw'] = $nm
  }
  T $m.k $v
}
# -TaskOnly: register the scheduled task and stop (no catalog load, no fix pass).
if ($TaskOnly) { Register-QunturTask $PSCommandPath; return }
# Report of a run: guardian.log (text in the current language) and registro.jsonl (data, one line per run).
# $items: list of @{ id; m = Msg; c = counts as a change; ind = extra indent }
function Write-Report([string]$mode, [int]$n, $items) {
  $enc = New-Object Text.UTF8Encoding $false
  $lines = New-Object System.Collections.Generic.List[string]
  $lines.Add("$(Get-Date -f s) " + (T "run.$mode" @{ n = $n }))
  foreach ($e in $items) { $lines.Add('   ' + $(if ($e.ind) { '  ' } else { '' }) + (Format-Msg $e.m)) }
  [IO.File]::AppendAllLines($Log, [string[]]$lines.ToArray(), $enc)
  $notes = @(foreach ($e in $items) { [ordered]@{ id = $e.id; k = $e.m.k; a = $e.m.a } })
  $rec = [ordered]@{ at = (Get-Date -f s); pid = $PID; mode = $mode; n = $n; notes = $notes }
  [IO.File]::AppendAllLines($Journal, [string[]]@(ConvertTo-Json -InputObject $rec -Depth 10 -Compress), $enc)
  # Trimming: past 512 KB only the last 300 lines are kept
  if ((Get-Item $Journal).Length -gt 524288) {
    $all = [IO.File]::ReadAllLines($Journal, $enc)
    $keep = @($all | Select-Object -Last 300)
    $tmp = "$Journal.tmp"
    [IO.File]::WriteAllLines($tmp, [string[]]$keep, $enc)
    Move-Item $tmp $Journal -Force
  }
}

# ---------- Catalog and selection ----------
# tweaks.psd1 goes over the node limit of Import-PowerShellDataFile in PS 5.1: it is loaded in restricted language (literals only).
function Get-Catalog { $sb = [scriptblock]::Create([IO.File]::ReadAllText($CatalogFile)); $sb.CheckRestrictedLanguage([string[]]@(), [string[]]@('null', 'true', 'false'), $false); & $sb }

function Get-Ordered($cat, $ids) { @($cat.Tweaks | Where-Object { $ids -contains $_.Id } | ForEach-Object { $_.Id }) }

# Without config.json: skip opt-in DISM actions and one of xbox.minimo / xbox.quitado (depending on juegos.on).
function Get-Selection($cat) {
  $cfg = Read-Json $ConfigFile
  if ($cfg) {
    # The user can edit config.json: ids that are not in the catalog are ignored.
    $known = @($cat.Tweaks | ForEach-Object { $_.Id })
    $want = @(@($cfg.enabled) | Where-Object { $known -contains $_ })
  }
  else {
    $skip = if ($modoJuegos) { 'xbox.quitado' } else { 'xbox.minimo' }
    $want = @(foreach ($t in $cat.Tweaks) {
        if ($t.Id -ne $skip -and -not @($t.Actions | Where-Object { $_.Type -in 'ReservedStorage', 'Capability' }).Count) { $t.Id }
      })
  }
  # Tweaks of the same Group exclude each other: the first one in the catalog stays.
  $seen = @{}
  $ids = foreach ($t in $cat.Tweaks) {
    if ($want -notcontains $t.Id) { continue }
    if ($t.Group) { if ($seen[$t.Group]) { continue }; $seen[$t.Group] = $true }
    $t.Id
  }
  @($ids)
}
# "off": ids the user turned off on purpose; they are never adopted by themselves (removed from here when turned on again).
function Get-OffIds {
  $o = Read-Json $ConfigFile
  if ($o -and $o.ContainsKey('off')) { @(@($o.off) | Where-Object { $_ }) } else { @() }
}
# "keep": apps the user keeps inside a tweak that removes several (name exactly as in the catalog). Read once per run;
# an old config.json without "keep" means none.
function Get-KeepNames {
  if ($null -eq $script:KeepCache) {
    $o = Read-Json $ConfigFile
    $script:KeepCache = if ($o -and $o.ContainsKey('keep')) { @(@($o.keep) | Where-Object { $_ -is [string] -and $_ }) } else { @() }
  }
  $script:KeepCache
}
# An Appx 'Absent' action whose name is in "keep" counts as done. Tweaks of a Group do not use it.
function Test-Kept($t, $a) {
  $a.Type -eq 'Appx' -and $a.State -eq 'Absent' -and -not $t.Group -and (@(Get-KeepNames) -ccontains [string]$a.Name)
}
# Profile whose set of tweaks matches $ids exactly ($null = custom).
function Get-ProfileOfIds($ids) {
  foreach ($p in 'Seguro', 'Equilibrado', 'Agresivo') {
    $want = @($cat.Tweaks | Where-Object { $_.Profiles -contains $p } | ForEach-Object { $_.Id })
    if ($want.Count -eq @($ids).Count -and -not @($want | Where-Object { @($ids) -notcontains $_ }).Count) { return $p }
  }
  $null
}
# config.json v2: keeps lang, tray, off, keep, profile and update from the current file (profile is recalculated if the list changes).
# $offIds $null = keep "off" as it is; ids that stay enabled are always removed from "off".
function Save-Config($ids, $offIds = $null) {
  $old = Read-Json $ConfigFile
  $new = @($ids)
  $lang = 'auto'; $tray = $true; $prof = $null
  $offList = if ($null -ne $offIds) { @($offIds) } else { @(Get-OffIds) }
  if ($old) {
    if ($old.ContainsKey('lang') -and $old.lang) { $lang = $old.lang }
    if ($old.ContainsKey('tray') -and $null -ne $old.tray) { $tray = [bool]$old.tray }
    if ($old.ContainsKey('profile')) { $prof = $old.profile }
    $prev = if ($old.ContainsKey('enabled')) { @($old.enabled) } else { @() }
    if (($prev -join '|') -ne ($new -join '|')) { $prof = Get-ProfileOfIds $new }
  }
  $offList = @($offList | Where-Object { $new -notcontains $_ } | Select-Object -Unique)
  $keepList = @(Get-KeepNames)
  $cfg = [ordered]@{ version = 2; profile = $prof; enabled = $new; off = $offList; keep = $keepList; lang = $lang; tray = $tray }
  # "update" (updater settings: source, path, auto, last) belongs to the UI: carried over untouched.
  if ($old -and $old.ContainsKey('update') -and $null -ne $old.update) { $cfg['update'] = $old.update }
  Save-Json $ConfigFile $cfg
}

# ---------- Previous state (estado.json): { tweakId: { actionKey: state } } ----------
$State = Read-Json $StateFile
if (-not $State) { $State = @{} }
function Get-Rec($t, $key) {
  if ($State.ContainsKey($t.Id) -and $State[$t.Id].ContainsKey($key)) { $State[$t.Id][$key] }
}
function Set-Rec($t, $key, $val) {
  if (-not $State.ContainsKey($t.Id)) { $State[$t.Id] = @{} }
  $State[$t.Id][$key] = $val
  Save-Json $StateFile $State
}
function Get-ActionKey($a) {
  switch ($a.Type) {
    'Reg' { "Reg|$($a.Path)|$($a.Name)" }
    'Service' { "Service|$($a.Name)" }
    'Task' { "Task|$($a.Path)$($a.Name)" }
    'Appx' { "Appx|$($a.Name)" }
    'ReservedStorage' { 'ReservedStorage' }
    'Capability' { "Capability|$($a.Name)" }
    'Custom' { "Custom|$($a.Handler)" }
  }
}
function Get-Kind($a) { if ($a.Type -eq 'Custom') { $a.Handler } else { $a.Type } }
# Processing order, with Windows servicing actions last.
$Phases = 'Reg', 'Service', 'Task', 'Appx', 'Group', 'IGpu', 'EdgeRemove', 'OneDriveRemove', 'Hibernate', 'DupDrives', 'CompactOS', 'ReservedStorage', 'Capability'
function Get-Phase($t, $a) {
  if ($a.Type -eq 'Custom') { return $a.Handler }
  if ($t.Group -and ($a.Type -eq 'Appx' -or $a.Type -eq 'Service')) { return 'Group' }
  return $a.Type
}
# Saves the real previous state of the tweak's actions that have no record yet.
function Save-Snapshot($t) {
  $before = $State[$t.Id]
  $next = if ($null -ne $before) { $before.Clone() } else { @{} }
  $dirty = $false
  foreach ($a in $t.Actions) {
    if ($a.Type -eq 'Custom') { continue }
    $k = Get-ActionKey $a
    if ($null -ne $next[$k]) { continue }
    $next[$k] = & "Get-$($a.Type)State" $a
    $dirty = $true
  }
  if (-not $dirty) { return }
  $State[$t.Id] = $next
  try { Save-Json $StateFile $State }
  catch {
    if ($null -eq $before) { $State.Remove($t.Id) } else { $State[$t.Id] = $before }
    throw
  }
}

# ---------- Reg handler ----------
# DWORD values (default) or String (Kind = 'String'). Name '(Default)' is the key's default value.
# The previous state stores Exists, Value and Kind; if the key did not exist, Created = the highest key that had to be created.
function Get-RegKind($a) { if ($a.Kind -eq 'String') { 'String' } else { 'DWord' } }
function Get-RegValueName($a) { if ($a.Name -eq '(Default)') { '' } else { [string]$a.Name } }
function Read-RegValue($a) {
  $k = Get-Item -LiteralPath $a.Path -ErrorAction SilentlyContinue
  if (-not $k) { return @{ Exists = $false } }
  try {
    $n = Get-RegValueName $a
    if ($k.GetValueNames() -notcontains $n) { return @{ Exists = $false } }
    @{ Exists = $true; Value = $k.GetValue($n, $null, 'DoNotExpandEnvironmentNames'); Kind = "$($k.GetValueKind($n))" }
  }
  finally { $k.Close() }
}
# Highest key of the path that does not exist yet ($null if the path already exists).
function Get-RegTopMissing([string]$p) {
  $top = $null
  while ($p -and -not (Test-Path -LiteralPath $p)) { $top = $p; $p = Split-Path -Path $p -Parent }
  $top
}
function Get-RegState($a) {
  $s = Read-RegValue $a
  $top = Get-RegTopMissing $a.Path
  if ($top) { $s.Created = $top }
  $s
}
function Test-RegAction($t, $a) {
  $r = Read-RegValue $a
  $cur = if ($r.Exists) { $r.Value }
  if ((Get-RegKind $a) -eq 'String') { $bad = ($cur -isnot [string]) -or ($cur -cne [string]$a.Value) }
  else { $bad = ($cur -ne $a.Value) }
  if ($bad) { Msg $(if ($r.Exists) { 'note.reg' } else { 'note.reg.new' }) @{ path = "$($a.Path)"; name = "$($a.Name)"; v = "$($a.Value)"; old = "$cur" } }
}
function Write-RegValue([string]$path, [string]$name, [string]$kind, $val) {
  if (-not (Test-Path -LiteralPath $path)) { New-Item -Path $path -Force | Out-Null }
  if ('String', 'ExpandString', 'MultiString', 'Binary', 'QWord', 'DWord' -notcontains $kind) { $kind = 'String' }
  $v = switch ($kind) {
    'String' { [string]$val }
    'ExpandString' { [string]$val }
    'MultiString' { [string[]]@($val) }
    'Binary' { [byte[]]@($val) }
    'QWord' { [int64]$val }
    default { $val }
  }
  New-ItemProperty -LiteralPath $path -Name $name -Value $v -PropertyType $kind -Force | Out-Null
}
# Remove-ItemProperty does not delete the default value ('(Default)'): the .NET key with write access is used.
function Remove-RegValue([string]$path, [string]$name) {
  $k = Get-Item -LiteralPath $path -ErrorAction SilentlyContinue
  if (-not $k) { return }
  $full = $k.Name; $k.Close()
  $hive = if ($full -like 'HKEY_LOCAL_MACHINE\*') { [Microsoft.Win32.Registry]::LocalMachine } else { [Microsoft.Win32.Registry]::CurrentUser }
  $w = $hive.OpenSubKey($full.Substring($full.IndexOf('\') + 1), $true)
  if ($w) { try { $w.DeleteValue($name, $false) } finally { $w.Close() } }
}
function Set-RegAction($t, $a) { Write-RegValue $a.Path $a.Name (Get-RegKind $a) $a.Value }
# Removes, from the final key upwards to $top, the keys Quntur created that are left with no values or subkeys.
function Remove-RegCreated([string]$leaf, [string]$top) {
  $p = $leaf
  while ($p -and $p.StartsWith($top, [StringComparison]::OrdinalIgnoreCase)) {
    $k = Get-Item -LiteralPath $p -ErrorAction SilentlyContinue
    if ($k) {
      $empty = ($k.ValueCount -eq 0 -and $k.SubKeyCount -eq 0)
      $k.Close()
      if (-not $empty) { return }
      Remove-Item -LiteralPath $p -ErrorAction SilentlyContinue
    }
    if ($p -eq $top) { return }
    $p = Split-Path -Path $p -Parent
  }
}
function Undo-RegAction($t, $a, $rec) {
  if ($null -ne $rec) { $exists = $rec.Exists; $val = $rec.Value; $kind = $(if ($rec.Kind) { [string]$rec.Kind } else { 'DWord' }) }
  else { $exists = ($null -ne $a.Default); $val = $a.Default; $kind = Get-RegKind $a }
  if ($exists) { Write-RegValue $a.Path $a.Name $kind $val }
  else { Remove-RegValue $a.Path (Get-RegValueName $a) }
  if ($null -ne $rec -and $rec.Created) { Remove-RegCreated $a.Path ([string]$rec.Created) }
}

# ---------- Service handler ----------
function Get-ServiceState($a) {
  $s = Get-Service -Name $a.Name -ErrorAction SilentlyContinue
  if ($s) { @{ Exists = $true; Start = "$($s.StartType)"; Running = ($s.Status -eq 'Running') } } else { @{ Exists = $false } }
}
function Test-ServiceAction($t, $a) {
  $n = $a.Name
  $s = Get-Service -Name $n -ErrorAction SilentlyContinue
  if (-not $s) { return }
  if ($a.Start -eq 'Disabled') {
    if ($s.StartType -ne 'Disabled' -or $s.Status -ne 'Stopped') { Msg 'note.svc.off' @{ name = "$n"; state = "$($s.Status)/$($s.StartType)" } }
  }
  elseif ($s.StartType -eq 'Disabled') { Msg 'note.svc.manual' @{ name = "$n" } }
}
function Set-ServiceAction($t, $a) {
  $n = $a.Name
  if ($a.Start -eq 'Disabled') { Stop-Service $n -Force -ErrorAction SilentlyContinue; Set-Service $n -StartupType Disabled }
  else { Set-Service $n -StartupType $a.Start }
}
function Undo-ServiceAction($t, $a, $rec) {
  if (-not (Get-Service -Name $a.Name -ErrorAction SilentlyContinue)) { return }
  if ($null -ne $rec) {
    if (-not $rec.Exists) { return }
    $start = $rec.Start; $run = $rec.Running
  }
  else { $start = $a.Default; $run = ($a.Default -eq 'Automatic') }
  if ('Automatic', 'Manual', 'Disabled' -contains $start) { Set-Service $a.Name -StartupType $start }
  if ($run -and $start -ne 'Disabled') { Start-Service $a.Name -ErrorAction SilentlyContinue }
}

# ---------- Task handler ----------
function Get-TaskState($a) {
  $k = Get-ScheduledTask -TaskPath $a.Path -TaskName $a.Name -ErrorAction SilentlyContinue
  if ($k) { @{ Exists = $true; Disabled = ($k.State -eq 'Disabled') } } else { @{ Exists = $false } }
}
function Test-TaskAction($t, $a) {
  $k = Get-ScheduledTask -TaskPath $a.Path -TaskName $a.Name -ErrorAction SilentlyContinue
  if ($k -and $k.State -ne 'Disabled') { Msg 'note.task' @{ name = "$($a.Path)$($a.Name)" } }
}
function Set-TaskAction($t, $a) { Disable-ScheduledTask -TaskPath $a.Path -TaskName $a.Name | Out-Null }
function Undo-TaskAction($t, $a, $rec) {
  if ($null -ne $rec -and (-not $rec.Exists -or $rec.Disabled)) { return }
  Enable-ScheduledTask -TaskPath $a.Path -TaskName $a.Name -ErrorAction SilentlyContinue | Out-Null
}

# ---------- Appx handler ----------
# Not touched: Store, Photos, Paint, Notepad, Calculator, Snipping Tool, WebView2.
# XboxGameCallableUI belongs to the system and cannot be removed.
# Microsoft.MicrosoftEdge.Stable is a protected system record (0x80070005); Edge is removed with its own uninstaller.
function Get-ProvPkg($name) {
  if ($null -eq $script:Prov) { $script:Prov = @(Get-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue) }
  $script:Prov | Where-Object DisplayName -like $name
}
function Install-StoreApp($id) {
  winget install --id $id -s msstore --silent --accept-package-agreements --accept-source-agreements | Out-Null
}
function Get-AppxState($a) {
  @{ Present = [bool](Get-AppxPackage -AllUsers -Name $a.Name -ErrorAction SilentlyContinue); Image = [bool](Get-ProvPkg $a.Name) }
}
# Packages installed for all users: read once per run (Set/Undo invalidate it).
function Get-AppxAll {
  if ($null -eq $script:AppxAll) { $script:AppxAll = @(Get-AppxPackage -AllUsers -ErrorAction SilentlyContinue) }
  $script:AppxAll
}
function Test-AppxAction($t, $a) {
  if (Test-Kept $t $a) { return }
  $n = $a.Name
  $pk = @(Get-AppxAll | Where-Object { $_.Name -like $n })
  if ($a.State -eq 'Present') {
    if (-not $pk) { Msg 'note.app.add' @{ name = "$n" } }
    return
  }
  if ($pk) { Msg 'note.app.del' @{ name = "$n" } }
  if ($a.Image -ne $false -and (Get-ProvPkg $n)) { Msg 'note.app.image' @{ name = "$n" } }
}
function Set-AppxAction($t, $a) {
  $script:AppxAll = $null
  if (Test-Kept $t $a) { return }
  if ($a.State -eq 'Present') {
    if ($a.StoreId) { Install-StoreApp $a.StoreId }
    return
  }
  $pk = Get-AppxPackage -AllUsers -Name $a.Name -ErrorAction SilentlyContinue
  if ($pk) { $pk | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue }
  if ($a.Image -ne $false) {
    $pp = Get-ProvPkg $a.Name
    if ($pp) { try { $pp | Remove-AppxProvisionedPackage -Online -AllUsers -ErrorAction Stop | Out-Null } catch {} }  # Remove-AppxPackage -AllUsers sometimes already deprovisioned it
  }
}
function Undo-AppxAction($t, $a, $rec) {
  $script:AppxAll = $null
  $pk = Get-AppxPackage -AllUsers -Name $a.Name -ErrorAction SilentlyContinue
  if ($a.State -eq 'Present') {
    if ($pk -and $null -ne $rec -and -not $rec.Present) { $pk | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue; Msg 'note.app.del' @{ name = "$($a.Name)" } }
    return
  }
  $was = if ($null -ne $rec) { $rec.Present } else { $true }
  if (-not $was -or $pk) { return }
  if ($a.StoreId) { Install-StoreApp $a.StoreId; Msg 'note.app.back' @{ name = "$($a.Name)" } }
  else { Msg 'note.app.manual' @{ name = "$($a.Name)" } }
}

# ---------- Custom handler IGpu ----------
# Integrated = from the same maker as the CPU. "Worse" = half or less of the video memory of the dedicated one.
# Never turned off if it has a monitor connected or if the dedicated one does not work.
function Get-VRam($id) {
  $drv = (Get-PnpDeviceProperty -InstanceId $id -KeyName DEVPKEY_Device_Driver -ErrorAction SilentlyContinue).Data
  if (-not $drv) { return [uint64]0 }
  $v = (Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\Class\$drv" -ErrorAction SilentlyContinue).'HardwareInformation.qwMemorySize'
  if ($v -is [byte[]]) { return [BitConverter]::ToUInt64($v, 0) }
  if ($v) { return [uint64]$v } else { return [uint64]0 }
}
function Get-IGpuTargets {
  $cpuVen = switch -Wildcard ((Get-CimInstance Win32_Processor | Select-Object -First 1).Manufacturer) { '*AMD*' { 'VEN_1002' } '*Intel*' { 'VEN_8086' } default { '' } }
  $gpus = Get-PnpDevice -Class Display -PresentOnly -ErrorAction SilentlyContinue | Where-Object { $_.InstanceId -like 'PCI\*' } |
    ForEach-Object { [pscustomobject]@{ Dev = $_; Mem = (Get-VRam $_.InstanceId) } }
  $best = $gpus | Where-Object { $_.Dev.Status -eq 'OK' } | Sort-Object Mem -Descending | Select-Object -First 1
  if ($cpuVen -and $best -and @($gpus).Count -ge 2) {
    $monParents = Get-PnpDevice -Class Monitor -PresentOnly -ErrorAction SilentlyContinue |
      ForEach-Object { (Get-PnpDeviceProperty -InstanceId $_.InstanceId -KeyName DEVPKEY_Device_Parent -ErrorAction SilentlyContinue).Data }
    foreach ($g in $gpus) {
      $id = $g.Dev.InstanceId
      if ($id -eq $best.Dev.InstanceId -or $g.Dev.Status -ne 'OK' -or $id -notlike "*$cpuVen*") { continue }
      if ($g.Mem * 2 -gt $best.Mem -or $monParents -contains $id) { continue }
      [pscustomobject]@{ Id = $id; Name = $g.Dev.FriendlyName; Best = $best.Dev.FriendlyName }
    }
  }
}
function Test-IGpuAction($t, $a) {
  foreach ($g in @(Get-IGpuTargets)) { Msg 'note.igpu.off' @{ name = "$($g.Name)"; best = "$($g.Best)" } }
}
# Custom handlers return their own notes and save their record (Set-Rec) when they act.
function Set-IGpuAction($t, $a) {
  $ids = @()
  $old = Get-Rec $t 'Custom|IGpu'
  if ($old) { $ids += @($old.Ids) }
  foreach ($g in @(Get-IGpuTargets)) {
    pnputil /disable-device "$($g.Id)" | Out-Null
    $ids += $g.Id
    Set-Rec $t 'Custom|IGpu' @{ Ids = @($ids) }
    Msg 'note.igpu.off' @{ name = "$($g.Name)"; best = "$($g.Best)" }
  }
}
function Undo-IGpuAction($t, $a, $rec) {
  if ($null -eq $rec) { return }
  foreach ($id in @($rec.Ids)) { pnputil /enable-device "$id" | Out-Null; Msg 'note.igpu.on' @{ name = "$id" } }
}

# ---------- Custom handler EdgeRemove (WebView2 is not touched) ----------
$EdgeDev = 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\EdgeUpdateDev'
$EdgeStub = 'C:\Windows\SystemApps\Microsoft.MicrosoftEdge_8wekyb3d8bbwe\MicrosoftEdge.exe'
# "Edge is still installed" goes to the run as an extra entry: it is logged but does not count as a change.
function Write-EdgeStill($t) { $entries.Add(@{ id = $t.Id; m = (Msg 'note.edge.still'); c = $false }) }
# With -Check there is no note (as before): only the extra entry if Edge is still installed.
function Test-EdgeRemoveAction($t, $a) { if (Test-EdgePresent) { Write-EdgeStill $t } }
function Set-EdgeRemoveAction($t, $a) {
  if (-not (Test-EdgePresent)) { return }
  $setup = Get-ChildItem 'C:\Program Files (x86)\Microsoft\Edge\Application\*\Installer\setup.exe' -ErrorAction SilentlyContinue | Select-Object -First 1
  if ($setup) {
    if ($null -eq (Get-Rec $t 'Custom|EdgeRemove')) {
      Set-Rec $t 'Custom|EdgeRemove' @{
        HadAllowUninstall = [bool](Get-ItemProperty $EdgeDev -Name AllowUninstall -ErrorAction SilentlyContinue)
        StubCreated       = (-not (Test-Path $EdgeStub))
      }
    }
    # Outside the EU the uninstaller refuses (code 93); the AllowUninstall mark and an empty MicrosoftEdge.exe unblock it.
    New-Item $EdgeDev -Force | Out-Null
    New-ItemProperty $EdgeDev -Name AllowUninstall -Value 1 -PropertyType DWord -Force | Out-Null
    if (-not (Test-Path $EdgeStub)) { New-Item -ItemType File -Path $EdgeStub -Force | Out-Null }
    Get-Process msedge -ErrorAction SilentlyContinue | Stop-Process -Force
    Start-Process $setup.FullName -ArgumentList '--uninstall', '--msedge', '--channel=stable', '--system-level', '--force-uninstall' -Wait
  }
  if (Test-EdgePresent) { Write-EdgeStill $t }
  else { Msg 'note.edge.del' }
}
function Undo-EdgeRemoveAction($t, $a, $rec) {
  Remove-ItemProperty -Path $EdgeDev -Name AllowUninstall -ErrorAction SilentlyContinue
  if ($null -ne $rec -and $rec.StubCreated -and (Test-Path $EdgeStub)) { Remove-Item $EdgeStub -Force -ErrorAction SilentlyContinue }
  Msg 'note.edge.undo'
}

# ---------- Custom handler OneDriveRemove (OneDrive is per user; OneDriveSetup.exe and the user folder are not touched) ----------
# Windows reinstalls it after cumulative updates: it is checked and removed on every run.
# Only acts with the user's interactive account (the interface and the -Install task run that way); as SYSTEM or without a session it is skipped.
function Test-OneDriveUser {
  $id = [Security.Principal.WindowsIdentity]::GetCurrent()
  (-not $id.IsSystem) -and [Environment]::UserInteractive -and $env:LOCALAPPDATA -and ($env:LOCALAPPDATA -notlike '*\systemprofile\*')
}
function Get-OneDriveSetup {
  @("$env:SystemRoot\System32\OneDriveSetup.exe", "$env:SystemRoot\SysWOW64\OneDriveSetup.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
}
# "Skipped" goes to the run as an extra entry: it is logged but does not count as a change.
function Write-OneDriveSkip($t) { $entries.Add(@{ id = $t.Id; m = (Msg 'note.onedrive.skip'); c = $false }) }
function Test-OneDriveRemoveAction($t, $a) {
  if (-not (Test-OneDriveUser)) { Write-OneDriveSkip $t; return }
  if (Get-OneDriveExe) { Msg 'note.onedrive.on' }
}
function Set-OneDriveRemoveAction($t, $a) {
  if (-not (Test-OneDriveUser)) { Write-OneDriveSkip $t; return }
  if (-not (Get-OneDriveExe)) { return }
  $setup = Get-OneDriveSetup
  if (-not $setup) { return (Msg 'note.onedrive.nosetup') }
  Set-Rec $t 'Custom|OneDriveRemove' @{ Removed = $true }
  $sid = (Get-Process -Id $PID).SessionId
  Get-Process OneDrive -ErrorAction SilentlyContinue | Where-Object { $_.SessionId -eq $sid } | Stop-Process -Force -ErrorAction SilentlyContinue
  $p = Start-Process $setup -ArgumentList '/uninstall' -WindowStyle Hidden -PassThru
  [void]$p.WaitForExit(180000)
  # Per-machine install: removed with /allusers
  if (@(Get-OneDriveExe | Where-Object { $_ -like "$env:ProgramFiles*" })) {
    $p = Start-Process $setup -ArgumentList '/uninstall', '/allusers' -WindowStyle Hidden -PassThru
    [void]$p.WaitForExit(180000)
  }
  for ($i = 0; $i -lt 15 -and (Get-OneDriveExe); $i++) { Start-Sleep -Seconds 1 }
  if (Get-OneDriveExe) { Msg 'note.onedrive.still' } else { Msg 'note.onedrive.del' }
}
function Undo-OneDriveRemoveAction($t, $a, $rec) {
  if ($null -eq $rec -or -not (Test-OneDriveUser)) { return }
  $setup = Get-OneDriveSetup
  if (-not $setup -or (Get-OneDriveExe)) { return }
  Start-Process $setup | Out-Null
  Msg 'note.onedrive.undo'
}

# ---------- Custom handler Hibernate (powercfg /hibernate off deletes hiberfil.sys and also turns off fast startup) ----------
# Only recorded if hibernation was on: undo turns it back on only in that case.
function Test-HibernateOn { (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Power' -Name HibernateEnabled -ErrorAction SilentlyContinue).HibernateEnabled -eq 1 }
function Test-HibernateAction($t, $a) { if (Test-HibernateOn) { Msg 'note.hiber.on' } }
function Set-HibernateAction($t, $a) {
  if (-not (Test-HibernateOn)) { return }
  Set-Rec $t 'Custom|Hibernate' @{ Enabled = $true }
  powercfg.exe /hibernate off | Out-Null
  if (Test-HibernateOn) { Msg 'note.hiber.on' } else { Msg 'note.hiber.off' }
}
function Undo-HibernateAction($t, $a, $rec) {
  if ($null -eq $rec -or -not $rec.Enabled) { return }
  powercfg.exe /hibernate on | Out-Null
  Msg 'note.hiber.undo'
}

# ---------- Custom handler DupDrives (like Win11Debloat: only the 64-bit view) ----------
# Deletes the key that repeats removable drives in the Explorer navigation pane; undo recreates it with its usual value.
$DupDrivesKey = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Desktop\NameSpace\DelegateFolders\{F5FB2C77-0E2F-4A16-A381-3E560C68BC83}'
function Test-DupDrivesAction($t, $a) { if (Test-Path $DupDrivesKey) { Msg 'note.dupdrives.on' } }
function Set-DupDrivesAction($t, $a) {
  if (-not (Test-Path $DupDrivesKey)) { return }
  Set-Rec $t 'Custom|DupDrives' @{ Existed = $true }
  Remove-Item $DupDrivesKey -Recurse -Force
  Msg 'note.dupdrives.off'
}
function Undo-DupDrivesAction($t, $a, $rec) {
  if ($null -eq $rec -or (Test-Path $DupDrivesKey)) { return }
  New-Item $DupDrivesKey -Value 'Removable Drives' -Force | Out-Null
  Msg 'note.dupdrives.undo'
}

# ---------- Custom handler CompactOS (compact.exe /compactos:always compresses the Windows system files) ----------
# State is read language-independently: WofIsExternalFile (wofutil.dll) on a system binary reports whether it is WOF-compressed.
# (compact /compactos:query prints localized text and its exit code does not tell the states apart.)
# Only recorded when Compact OS was off, so undo turns it off again only in that case. Applying takes minutes.
function Test-CompactOSOn {
  # Boot-critical files (ntoskrnl.exe) stay uncompressed, so look at files loaded after boot.
  if (-not ('Guardian.Wof' -as [type])) { Add-Type -Namespace Guardian -Name Wof -MemberDefinition '[DllImport("wofutil.dll", CharSet = CharSet.Unicode)] public static extern int WofIsExternalFile(string path, out bool isExternal, out uint provider, IntPtr info, ref uint len);' }
  foreach ($f in "$env:windir\System32\shell32.dll", "$env:windir\explorer.exe") {
    $ext = $false; $prov = [uint32]0; $len = [uint32]0
    if ([Guardian.Wof]::WofIsExternalFile($f, [ref]$ext, [ref]$prov, [IntPtr]::Zero, [ref]$len) -eq 0 -and $ext) { return $true }
  }
  $false
}
function Test-CompactOSAction($t, $a) { if (-not (Test-CompactOSOn)) { Msg 'note.compact.off' } }
function Set-CompactOSAction($t, $a) {
  if (Test-CompactOSOn) { return }
  Set-Rec $t 'Custom|CompactOS' @{ WasOff = $true }
  compact.exe /compactos:always | Out-Null
  if (Test-CompactOSOn) { Msg 'note.compact.on' } else { Msg 'note.compact.off' }
}
function Undo-CompactOSAction($t, $a, $rec) {
  if ($null -eq $rec -or -not $rec.WasOff) { return }
  compact.exe /compactos:never | Out-Null
  Msg 'note.compact.undo'
}

# ---------- Reserved storage handler ----------
function Get-ReservedStorageState($a) {
  $state = [string](Get-WindowsReservedStorageState -ErrorAction Stop).ReservedStorageState
  if ($state -notin 'Enabled', 'Disabled') { throw "Unexpected reserved storage state: $state" }
  @{ Enabled = ($state -eq 'Enabled') }
}
function Test-ReservedStorageAction($t, $a) {
  if ((Get-ReservedStorageState $a).Enabled) { Msg 'note.reserved-storage.enabled' }
}
function Set-ReservedStorage([string]$state) {
  $output = dism.exe /Online /Set-ReservedStorageState "/State:$state" 2>&1
  if ($LASTEXITCODE -notin 0, 3010) { throw "DISM ($LASTEXITCODE): $($output -join ' ')" }
}
function Set-ReservedStorageAction($t, $a) { Set-ReservedStorage 'Disabled' }
function Undo-ReservedStorageAction($t, $a, $rec) {
  if ($rec.Enabled -and -not (Get-ReservedStorageState $a).Enabled) { Set-ReservedStorage 'Enabled' }
}

# ---------- Windows capability handler ----------
# Match the complete unversioned name before the DISM identity separator (~~~~).
function Get-CapabilityState($a) {
  if ($null -eq $script:WindowsCapabilities) {
    $script:WindowsCapabilities = @(Get-WindowsCapability -Online -ErrorAction Stop)
  }
  $prefix = "$($a.Name)~~~~"
  $caps = @($script:WindowsCapabilities | Where-Object { $_.Name.StartsWith($prefix, [StringComparison]::OrdinalIgnoreCase) })
  if ($caps.Count -gt 1) { throw "Ambiguous Windows capability: $($a.Name)" }
  @{ Name = $caps.Name; Installed = ($caps.State -eq 'Installed') }
}
function Test-CapabilityAction($t, $a) {
  if ((Get-CapabilityState $a).Installed) { Msg 'note.capability.installed' @{ id = $t.Id } }
}
function Set-CapabilityAction($t, $a) {
  $cap = Get-CapabilityState $a
  if (-not $cap.Installed) { return }
  try { Remove-WindowsCapability -Online -Name $cap.Name -ErrorAction Stop | Out-Null }
  finally { $script:WindowsCapabilities = $null }
}
function Undo-CapabilityAction($t, $a, $rec) {
  if (-not $rec.Installed) { return }
  $cap = Get-CapabilityState $a
  if ($cap.Installed) { return }
  $name = if ($cap.Name) { $cap.Name } else { $rec.Name }
  try { Add-WindowsCapability -Online -Name $name -ErrorAction Stop | Out-Null }
  catch { throw (T 'note.capability.restore-failed' @{ name = $name; err = $_.Exception.Message }) }
  finally { $script:WindowsCapabilities = $null }
}

. (Join-Path $PSScriptRoot 'ui\requires.ps1')

# Filter before testing actions or saving snapshots. Report one skip per requirement.
function Get-RunIds($byId, $ids, $keep, $entries) {
  $seen = @{}
  foreach ($id in $ids) {
    $req = Get-UnmetRequirement $byId[$id] $ids $keep
    if (-not $req) { $id; continue }
    if ($seen[$req.Id]) { continue }
    $seen[$req.Id] = $true
    $entries.Add(@{ id = $null; m = (Msg $req.Key @{ app = $req.App }); c = $false; ind = $false })
  }
}

# ---------- Generic engine ----------
# Test-Tweak: notes about what is out of place (empty = all good). Read only.
function Test-Tweak($t, $phase) {
  foreach ($a in $t.Actions) {
    if ($phase -and (Get-Phase $t $a) -ne $phase) { continue }
    try { & "Test-$(Get-Kind $a)Action" $t $a }
    catch { Msg 'note.fail' @{ name = (Get-ActionKey $a); err = $_.Exception.Message } }
  }
}
# Invoke-Tweak: applies what is missing (saving the previous state first) and returns the notes.
function Invoke-Tweak($t, $phase) {
  foreach ($a in $t.Actions) {
    if ($phase -and (Get-Phase $t $a) -ne $phase) { continue }
    $kind = Get-Kind $a
    # One failing action (e.g. a task protected even from admins) is reported and the run goes on.
    try {
      if ($a.Type -eq 'Custom') { & "Set-${kind}Action" $t $a; continue }
      $n = @(& "Test-${kind}Action" $t $a)
      if (-not $n.Count) { continue }
      Save-Snapshot $t
      & "Set-${kind}Action" $t $a
      $n
    }
    catch { Msg 'note.fail' @{ name = (Get-ActionKey $a); err = $_.Exception.Message } }
  }
}
# Get-Adoptable: catalog ids that are NOT in $have and already meet all their actions (Test-Tweak with no notes).
# Skips groups, custom actions, opt-in DISM actions and ids in "off". Only reads the system.
function Get-Adoptable($cat, $have) {
  $offIds = @(Get-OffIds)
  $keep = @(Get-KeepNames)
  foreach ($t in $cat.Tweaks) {
    if ($have -contains $t.Id -or $offIds -contains $t.Id -or $t.Group) { continue }
    if (Get-UnmetRequirement $t $have $keep) { continue }
    $acts = @($t.Actions)
    if (-not $acts.Count -or @($acts | Where-Object { $_.Type -in 'Custom', 'ReservedStorage', 'Capability' }).Count) { continue }
    $ok = $true
    try {
      foreach ($a in $acts) {
        if (@(& "Test-$(Get-Kind $a)Action" $t $a | Where-Object { $_ }).Count) { $ok = $false; break }
      }
    }
    catch { $ok = $false }
    if ($ok) { $t.Id }
  }
}
# Undo-Tweak: restores the saved state (or the catalog Default) and deletes its record.
function Undo-Tweak($t) {
  foreach ($a in $t.Actions) {
    $rec = Get-Rec $t (Get-ActionKey $a)
    if ($null -eq $rec -and ((Test-Kept $t $a) -or (Get-UnmetRequirement $t @() @()))) { continue }
    & "Undo-$(Get-Kind $a)Action" $t $a $rec
  }
  if ($State.ContainsKey($t.Id)) {
    $previous = $State[$t.Id]
    $State.Remove($t.Id)
    try { Save-Json $StateFile $State }
    catch { $State[$t.Id] = $previous; throw }
  }
}

# ---------- Selection and flags ----------
$cat = Get-Catalog
$byId = @{}
foreach ($t in $cat.Tweaks) { $byId[$t.Id] = $t }
$sel = @(Get-Selection $cat)
if ((Test-Path $ConfigFile) -and ($Juegos -or $SinJuegos)) {
  $xb = if ($modoJuegos) { 'xbox.minimo' } else { 'xbox.quitado' }
  $sel = Get-Ordered $cat (@($sel | Where-Object { $_ -ne 'xbox.minimo' -and $_ -ne 'xbox.quitado' }) + $xb)
  if (-not $Check) { Save-Config $sel }
}

# ---------- Conservar / NoConservar: single apps of a tweak that removes several ----------
# Only Appx 'Absent' names from the catalog in tweaks without a Group count. -Conservar saves them in "keep" and, if Quntur had already removed the app
# (there is a record in estado.json), reinstalls it with Undo-AppxAction and deletes that record. -NoConservar only takes them out of "keep".
if (($Conservar -or $NoConservar) -and -not $Check) {
  $kpWant = @(@($Conservar) | ForEach-Object { "$_" -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ })
  $kpDrop = @(@($NoConservar) | ForEach-Object { "$_" -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ })
  $kpValid = @(foreach ($tw in $cat.Tweaks) { if ($tw.Group) { continue }; foreach ($ac in @($tw.Actions)) { if ($ac.Type -eq 'Appx' -and $ac.State -eq 'Absent') { [string]$ac.Name } } })
  $kpCur = @(Get-KeepNames)
  $kpAdd = @($kpWant | Where-Object { $kpValid -ccontains $_ -and $kpCur -cnotcontains $_ } | Select-Object -Unique)
  $kpOut = New-Object System.Collections.Generic.List[object]
  $script:KeepCache = @(@($kpCur | Where-Object { $kpDrop -cnotcontains $_ }) + $kpAdd)
  if ($kpAdd.Count -or @($kpCur | Where-Object { $kpDrop -ccontains $_ }).Count) { Save-Config $sel }
  foreach ($kn in $kpAdd) {
    foreach ($tw in $cat.Tweaks) {
      if ($tw.Group) { continue }
      foreach ($ac in @($tw.Actions)) {
        if ($ac.Type -ne 'Appx' -or $ac.State -ne 'Absent' -or $ac.Name -cne $kn) { continue }
        $kpKey = Get-ActionKey $ac
        $kpRec = Get-Rec $tw $kpKey
        if ($null -eq $kpRec) { continue }
        foreach ($m in @(Undo-AppxAction $tw $ac $kpRec)) { if ($m) { $kpOut.Add(@{ id = $tw.Id; m = $m; c = $true; ind = $false }) } }
        $State[$tw.Id].Remove($kpKey)
        if (-not $State[$tw.Id].Count) { $State.Remove($tw.Id) }
        Save-Json $StateFile $State
      }
    }
  }
  if ($kpOut.Count) {
    Write-Report 'fix' $kpOut.Count $kpOut
    $kpOut | ForEach-Object { Format-Msg $_.m }
  }
  return
}

# ---------- Adopt what was already in place (not on undo: there they are turned off on purpose) ----------
# Elevated only: without administrator Get-AppxPackage -AllUsers fails and every app would look absent.
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if ($isAdmin -and (Test-Path $ConfigFile) -and -not $Deshacer -and -not $PSBoundParameters.ContainsKey('Solo')) {
  $adopted = @(Get-Adoptable $cat $sel)
  if ($adopted.Count) {
    $sel = Get-Ordered $cat (@($sel) + $adopted)
    Save-Config $sel
  }
}
if ($Adopt) { return }

# ---------- Undo ----------
if ($Deshacer -and -not $Check) {
  $out = New-Object System.Collections.Generic.List[object]
  $pgI = 0; $pgN = @($Deshacer).Count
  $undone = @()
  foreach ($id in $Deshacer) {
    Set-RunProgress 'undo' $pgI $pgN "$id" -Force; $pgI++
    if (-not $byId.ContainsKey($id)) { $out.Add(@{ id = $null; m = (Msg 'note.unknown' @{ id = "$id" }); c = $true; ind = $false }); continue }
    try {
      $notes = @(Undo-Tweak $byId[$id])
      $undone += $id
      $out.Add(@{ id = $id; m = (Msg 'note.undone' @{ id = "$id" }); c = $true; ind = $false })
      foreach ($m in $notes) { if ($m) { $out.Add(@{ id = $id; m = $m; c = $true; ind = $true }) } }
    }
    catch {
      $out.Add(@{ id = $id; m = (Msg 'note.fail' @{ name = "$id"; err = $_.Exception.Message }); c = $false; ind = $false })
    }
  }
  Clear-RunProgress
  $offNow = @(Get-OffIds) + $undone
  $enabled = @($sel | Where-Object { $undone -notcontains $_ })
  Save-Config (Get-Ordered $cat $enabled) $offNow
  Write-Report 'undo' $undone.Count $out
  $out | ForEach-Object { $(if ($_.ind) { '  ' } else { '' }) + (Format-Msg $_.m) }
  if (@($out | Where-Object { -not $_.c }).Count) { exit 1 }
  return
}

# ---------- Check / apply ----------
$porAjuste = [ordered]@{}
# -Solo: limited pass. Only the listed ids that are enabled are checked or fixed; every other tweak keeps its state and revision as they were.
$isSolo = $PSBoundParameters.ContainsKey('Solo')
$passIds = $sel
if ($isSolo) {
  $soloIds = @(@($Solo) | ForEach-Object { "$_" -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ } | Select-Object -Unique)
  $passIds = @($sel | Where-Object { $soloIds -contains $_ })
  foreach ($id in $soloIds) {
    if ($sel -notcontains $id) { $entries.Add(@{ id = $null; m = (Msg 'note.unknown' @{ id = "$id" }); c = $false; ind = $false }) }
  }
}
# Progress counts tweaks: one is done when its last phase has run (tweaks without actions are done from the start).
$runIds = @(Get-RunIds $byId $passIds @(Get-KeepNames) $entries)
$pgMode = if ($Check) { 'check' } else { 'fix' }
$lastPh = @{}
foreach ($id in $runIds) {
  $mx = -1
  foreach ($a in $byId[$id].Actions) { $ix = [array]::IndexOf($Phases, (Get-Phase $byId[$id] $a)); if ($ix -gt $mx) { $mx = $ix } }
  $lastPh[$id] = $mx
}
$pgN = @($runIds).Count; $pgDone = @($runIds | Where-Object { $lastPh[$_] -lt 0 }).Count
Set-RunProgress $pgMode $pgDone $pgN '' -Force
foreach ($ph in $Phases) {
  $phIx = [array]::IndexOf($Phases, $ph)
  foreach ($id in $runIds) {
    $t = $byId[$id]
    $notes = if ($Check) { Test-Tweak $t $ph } else { Invoke-Tweak $t $ph }
    if ($lastPh[$id] -eq $phIx) { $pgDone++; Set-RunProgress $pgMode $pgDone $pgN "$id" }
    foreach ($m in $notes) {
      if (-not $m) { continue }
      $entries.Add(@{ id = $id; m = $m; c = $true; ind = $false })
      if (-not $porAjuste.Contains($id)) { $porAjuste[$id] = @() }
      $porAjuste[$id] += , $m
    }
  }
}

Clear-RunProgress

# ---------- Report ----------
$mode = if ($Check) { 'check' } else { 'fix' }
$nChanges = @($entries | Where-Object { $_.c }).Count
Write-Report $mode $nChanges $entries
if ($isSolo) {
  # Merge into the stored revision: other tweaks' notes, date and mode stay untouched; only the passed ids are replaced (a fix leaves them clean).
  $old = try { Read-Json $RevisionFile } catch { $null }
  if ($old -and $old.ContainsKey('notes') -and $old.notes -is [hashtable]) {
    $merged = [ordered]@{}
    foreach ($k in $old.notes.Keys) { if ($passIds -notcontains $k) { $merged[$k] = $old.notes[$k] } }
    if ($Check) { foreach ($k in $porAjuste.Keys) { $merged[$k] = $porAjuste[$k] } }
    Save-Json $RevisionFile ([ordered]@{ at = $old.at; mode = $old.mode; notes = $merged })
  }
}
else { Save-Json $RevisionFile ([ordered]@{ at = (Get-Date -f s); mode = $mode; notes = $porAjuste }) }
if ($Check) {
  $entries | Where-Object { $_.c -or $_.m.k -in 'note.requires', 'note.requires.removal' } | ForEach-Object { Format-Msg $_.m }
  T 'run.total' @{ n = $nChanges }
}
elseif ($nChanges -gt 0) {
  try {
    $appId = '{1AC14E77-02E7-4E5D-B744-2EB1AE5198B7}\WindowsPowerShell\v1.0\powershell.exe'
    if (Test-Path "$env:ProgramData\Microsoft\Windows\Start Menu\Programs\Quntur.lnk") { $appId = 'InkaNode.Quntur' }
    elseif (Test-Path "$env:ProgramData\Microsoft\Windows\Start Menu\Programs\Kuntur.lnk") { $appId = 'InkaNode.Kuntur' } # legacy
    [Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime] | Out-Null
    $x = [Windows.UI.Notifications.ToastNotificationManager]::GetTemplateContent([Windows.UI.Notifications.ToastTemplateType]::ToastText02)
    $t = $x.GetElementsByTagName('text')
    $t.Item(0).AppendChild($x.CreateTextNode('Quntur')) | Out-Null
    $t.Item(1).AppendChild($x.CreateTextNode((T 'toast.fixed' @{ n = $nChanges }))) | Out-Null
    [Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier($appId).Show([Windows.UI.Notifications.ToastNotification]::new($x))
  } catch {}
}

# ---------- Scheduled task: at sign-in and after every installed update ----------
if ($Install) { Register-QunturTask $PSCommandPath }
