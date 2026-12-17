# Quntur: installer and uninstaller window (WPF), one window for both modes. ASCII only; every visible text comes from lang\*.psd1.
#   setup.ps1 -Mode Install   -Source "<path of Quntur-setup.exe>"   (started by the setup exe from its extracted copy)
#   setup.ps1 -Mode Uninstall -Dir "<install dir>"                    (started by "<dir>\Quntur.exe /uninstall" from a temp copy)
# Design, resources, language loader, task and shortcut code are shared with the main window: ui\common.ps1 and ui\theme.xaml.
# -Shot <png> renders the window states to PNG files (development only, no elevation, changes nothing).
param([string]$Mode = 'Install', [string]$Source = '', [string]$Dir = '', [string]$Shot = '')
$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
$IsShot = [bool]$Shot
if ($Mode -ne 'Install' -and $Mode -ne 'Uninstall') { exit 2 }
$Uninstalling = ($Mode -eq 'Uninstall')
$Source = $Source.TrimEnd('\'); $Dir = $Dir.TrimEnd('\')
try { Set-Location -LiteralPath $env:SystemRoot } catch { } # never keep the temp copy as working directory (it is deleted on close)

# ---------- Start: STA, administrator, single instance ----------
$ArgList = @('-Mode', $Mode)
if ($Source) { $ArgList += @('-Source', $Source) }
if ($Dir) { $ArgList += @('-Dir', $Dir) }
if ($Shot) { $ArgList += @('-Shot', $Shot) }
$ArgStr = (($ArgList | ForEach-Object { if ($_ -match '\s') { '"' + $_ + '"' } else { $_ } }) -join ' ')
if ([Threading.Thread]::CurrentThread.GetApartmentState() -ne 'STA') {
  & powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -File $PSCommandPath @ArgList
  return
}
$IsAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $IsShot -and -not $IsAdmin) {
  try { Start-Process powershell.exe -ArgumentList ('-NoProfile -STA -ExecutionPolicy Bypass -WindowStyle Hidden -File "{0}" {1}' -f $PSCommandPath, $ArgStr) -Verb RunAs } catch { }
  return
}
$Mutex = $null
if (-not $IsShot) {
  $created = $false
  $Mutex = New-Object Threading.Mutex($true, 'Local\Quntur.Setup', [ref]$created)
  if (-not $created) { return }
}

Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase, System.Xaml, System.Windows.Forms, System.Drawing
$AppId = 'InkaNode.Quntur'
. (Join-Path $PSScriptRoot 'common.ps1')
if (-not $IsShot) {
  [Quntur.Native]::HideConsole()
  [void][Quntur.Native]::SetProcessAppId($AppId)
}
$app = $null
if (-not $IsShot) {
  $app = [Windows.Application]::Current
  if (-not $app) { $app = New-Object Windows.Application }
  $app.ShutdownMode = 'OnExplicitShutdown'
}

# ---------- What we are working on ----------
$UninstallKey = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\Quntur'
$TargetDir = if ($Uninstalling) { $Dir } else { Join-Path $env:ProgramFiles 'Quntur' }
# Uninstall deletes the folder recursively: only a folder named Quntur that is an installed copy (or the registered InstallLocation of a broken one).
function Test-QunturDir([string]$d) {
  if (-not $d) { return $false }
  try { $full = [IO.Path]::GetFullPath($d).TrimEnd('\') } catch { return $false }
  if ($full.Length -lt 4 -or (Split-Path -Leaf $full) -ne 'Quntur') { return $false }
  if (Test-Path -LiteralPath (Join-Path $full 'guardian.ps1')) {
    $ed = ''
    try { $ed = ([IO.File]::ReadAllText((Join-Path $full 'edition.txt'))).Trim().ToLowerInvariant() } catch { }
    return ($ed -eq 'installed')
  }
  $loc = [string](Get-ItemProperty -Path $UninstallKey -ErrorAction SilentlyContinue).InstallLocation
  if (-not $loc) { return $false }
  try { return ([IO.Path]::GetFullPath($loc).TrimEnd('\') -eq $full) } catch { return $false }
}
$Existing = ($TargetDir -and (Test-Path -LiteralPath (Join-Path $TargetDir 'guardian.ps1'))) -or (Test-Path -Path $UninstallKey)
$Kind = if ($Uninstalling) { 'uninstall' } elseif ($Existing) { 'update' } else { 'install' }
$script:Lang = Get-SystemLang
try {
  $cf = Join-Path $TargetDir 'config.json'
  if ($TargetDir -and (Test-Path -LiteralPath $cf)) {
    $o = Get-Content -LiteralPath $cf -Raw -Encoding UTF8 | ConvertFrom-Json
    if ($o.lang -and ($LangCodes -contains [string]$o.lang)) { $script:Lang = [string]$o.lang }
  }
} catch { }
# Current state of the options (update: the checkboxes start as they are now; fresh install: all on)
$Was = @{ Task = $false; Tray = $false; Links = $false }
if ($Kind -eq 'update' -and -not $IsShot) {
  $r = & $ProbeSb
  if ($r) { $Was.Task = [bool]($r.Task -or $r.OldTask); $Was.Tray = [bool]($r.Tray -or $r.OldTray) }
  $Was.Links = [bool]((Test-Path -LiteralPath $StartLnk) -or (Test-Path -LiteralPath $DesktopLnk))
}

# ---------- Steps (each runs in its own runspace; scripts are self-contained and throw on failure) ----------
$StopSb = {
  param($dir, $selfPid)
  $ErrorActionPreference = 'Stop'
  $full = [IO.Path]::GetFullPath($dir).TrimEnd('\') + '\'
  $names = 'powershell.exe', 'pwsh.exe', 'Quntur.exe'
  $hit = @(Get-CimInstance Win32_Process -ErrorAction SilentlyContinue | Where-Object {
      $_.Name -in $names -and $_.ProcessId -ne $selfPid -and $_.ProcessId -ne $PID -and (
        ($_.ExecutablePath -and $_.ExecutablePath.StartsWith($full, [StringComparison]::OrdinalIgnoreCase)) -or
        ($_.CommandLine -and $_.CommandLine.IndexOf($full, [StringComparison]::OrdinalIgnoreCase) -ge 0 -and $_.CommandLine -match '(guardian|ui)\.ps1')) })
  foreach ($p in $hit) { try { Stop-Process -Id $p.ProcessId -Force -ErrorAction Stop } catch { } }
  $end = [DateTime]::UtcNow.AddSeconds(8)
  while ($hit.Count -and [DateTime]::UtcNow -lt $end -and @($hit | Where-Object { Get-Process -Id $_.ProcessId -ErrorAction SilentlyContinue }).Count) { Start-Sleep -Milliseconds 200 }
}
$CopySb = {
  param($srcRoot, $dir, $exe)
  $ErrorActionPreference = 'Stop'
  function Copy-Atomic([string]$from, [string]$to) {
    $tmp = $to + '.qnew'
    Copy-Item -LiteralPath $from -Destination $tmp -Force
    Move-Item -LiteralPath $tmp -Destination $to -Force
  }
  New-Item -ItemType Directory -Force -Path $dir | Out-Null
  $dirFull = [IO.Path]::GetFullPath($dir).TrimEnd('\')
  $srcFull = [IO.Path]::GetFullPath($srcRoot).TrimEnd('\')
  $target = Join-Path $dirFull 'Quntur.exe'
  if ([IO.Path]::GetFullPath($exe) -ne $target) { Copy-Atomic $exe $target }
  # Never overwritten: the app's own data. edition.txt is written last; the extraction stamp is not an app file.
  $userData = 'config.json', 'estado.json', 'revision.json', 'registro.jsonl', 'juegos.on', 'progreso.json', 'edition.txt', '.quntur-stamp'
  $rels = @(Get-ChildItem -LiteralPath $srcFull -File -Recurse -Force | ForEach-Object { $_.FullName.Substring($srcFull.Length + 1) } | Where-Object {
      $leaf = Split-Path -Leaf $_
      -not (($_ -notmatch '\\') -and ($userData -contains $leaf)) -and $leaf -notlike '*.log' -and $leaf -notlike '*.qnew' -and $leaf -notlike '*.tmp' })
  if (-not ($rels -contains 'guardian.ps1')) { throw 'the setup package has no guardian.ps1' }
  if ($srcFull -ne $dirFull) {
    foreach ($rel in $rels) {
      $to = Join-Path $dirFull $rel
      New-Item -ItemType Directory -Force -Path (Split-Path -Parent $to) | Out-Null
      Copy-Atomic (Join-Path $srcFull $rel) $to
    }
  }
  # Files of the app's own folders that this version no longer ships
  foreach ($d in 'ui', 'lang', 'brand') {
    $p = Join-Path $dirFull $d
    if (-not (Test-Path -LiteralPath $p)) { continue }
    foreach ($f in @(Get-ChildItem -LiteralPath $p -File -Recurse -Force)) {
      $rel = $f.FullName.Substring($dirFull.Length + 1)
      if ($rels -notcontains $rel) { Remove-Item -LiteralPath $f.FullName -Force -ErrorAction SilentlyContinue }
    }
  }
  [IO.File]::WriteAllText((Join-Path $dirFull 'edition.txt'), 'installed', [Text.Encoding]::ASCII)
}
# Engine task: guardian.ps1 -TaskOnly registers the same task as -Install, without the fix pass (the installer never applies tweaks).
$TaskSb = {
  param($dir)
  $ErrorActionPreference = 'Stop'
  $ps = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
  $psi = New-Object Diagnostics.ProcessStartInfo $ps, ('-NoProfile -NonInteractive -ExecutionPolicy Bypass -File "{0}" -TaskOnly' -f (Join-Path $dir 'guardian.ps1'))
  $psi.WorkingDirectory = $dir; $psi.UseShellExecute = $false; $psi.CreateNoWindow = $true
  $psi.RedirectStandardOutput = $true; $psi.RedirectStandardError = $true
  $p = [Diagnostics.Process]::Start($psi)
  $out = $p.StandardOutput.ReadToEndAsync(); $err = $p.StandardError.ReadToEnd(); $p.WaitForExit()
  if ($p.ExitCode -ne 0) { throw ('guardian.ps1 -TaskOnly exited with code {0}: {1} {2}' -f $p.ExitCode, $err.Trim(), $out.Result.Trim()) }
  $svc = New-Object -ComObject Schedule.Service; $svc.Connect()
  try { [void]$svc.GetFolder('\').GetTask('Quntur') } catch { throw 'the scheduled task Quntur was not created' }
}
$RegSb = {
  param($dir, $key)
  $ErrorActionPreference = 'Stop'
  $exe = Join-Path $dir 'Quntur.exe'
  $ver = ''
  # ProductVersion is the readable "0.1.0" (AssemblyInformationalVersion); FileVersion is the four-part "0.1.0.0".
  try { $vi = (Get-Item -LiteralPath $exe).VersionInfo; $ver = [string]$vi.ProductVersion; if (-not $ver) { $ver = [string]$vi.FileVersion } } catch { }
  if (-not $ver) { try { $ver = ([IO.File]::ReadAllText((Join-Path $dir 'VERSION'))).Trim() } catch { } }
  $bytes = [double](Get-ChildItem -LiteralPath $dir -Recurse -File -Force | Measure-Object -Property Length -Sum).Sum
  New-Item -Path $key -Force | Out-Null
  $str = [ordered]@{ DisplayName = 'Quntur'; DisplayVersion = $ver; Publisher = 'InkaNode'; DisplayIcon = ($exe + ',0'); UninstallString = ('"{0}" /uninstall' -f $exe); InstallLocation = $dir }
  foreach ($k in $str.Keys) { New-ItemProperty -Path $key -Name $k -Value $str[$k] -PropertyType String -Force | Out-Null }
  $dw = [ordered]@{ EstimatedSize = [int][math]::Ceiling($bytes / 1024); NoModify = 1; NoRepair = 1 }
  foreach ($k in $dw.Keys) { New-ItemProperty -Path $key -Name $k -Value $dw[$k] -PropertyType DWord -Force | Out-Null }
}
# Undo through the engine, like the main window does it: guardian.ps1 -Deshacer <id>. A chunk of ids per process (-Command keeps the id list an array).
$UndoSb = {
  param($dir, [string[]]$ids)
  $ErrorActionPreference = 'Stop'
  $ps = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
  $g = (Join-Path $dir 'guardian.ps1').Replace("'", "''")
  $list = (@($ids | Where-Object { $_ -match '^[A-Za-z0-9._\-]+$' } | ForEach-Object { "'" + $_ + "'" })) -join ','
  if (-not $list) { return }
  $p = Start-Process -FilePath $ps -ArgumentList ('-NoProfile -ExecutionPolicy Bypass -Command "& ''{0}'' -Deshacer {1}"' -f $g, $list) -WorkingDirectory $dir -WindowStyle Hidden -PassThru
  if (-not $p.WaitForExit(900000)) { try { $p.Kill() } catch { }; return @{ Warn = 'setup.warn.undo' } }
  if ($p.ExitCode -ne 0) { return @{ Warn = 'setup.warn.undo' } }
}
$RegOffSb = { param($key) Remove-Item -Path $key -Recurse -Force -ErrorAction SilentlyContinue }
$DirOffSb = {
  param($dir)
  for ($i = 0; $i -lt 6; $i++) {
    if (-not (Test-Path -LiteralPath $dir)) { return }
    try { Remove-Item -LiteralPath $dir -Recurse -Force -ErrorAction Stop; return } catch { Start-Sleep -Seconds 1 }
  }
  if (Test-Path -LiteralPath $dir) { return @{ Warn = 'setup.warn.left'; Left = $true } }
}

function New-Step([string]$key, [scriptblock]$work, [object[]]$params, $vars = $null) {
  @{ Key = $key; Work = $work; Params = $params; Vars = $vars }
}
# Ids to undo: what config.json lists as enabled plus what estado.json recorded as changed (same sources the engine uses).
function Get-AppliedIds {
  $ids = New-Object Collections.Generic.List[string]
  $cf = Join-Path $TargetDir 'config.json'
  if (Test-Path -LiteralPath $cf) {
    try { $o = Get-Content -LiteralPath $cf -Raw -Encoding UTF8 | ConvertFrom-Json; foreach ($i in @($o.enabled)) { $ids.Add([string]$i) } } catch { }
  }
  $sf = Join-Path $TargetDir 'estado.json'
  if (Test-Path -LiteralPath $sf) {
    try { $s = Get-Content -LiteralPath $sf -Raw -Encoding UTF8 | ConvertFrom-Json; foreach ($p in $s.PSObject.Properties) { $ids.Add([string]$p.Name) } } catch { }
  }
  @($ids | Where-Object { $_ -match '^[A-Za-z0-9._\-]+$' } | Select-Object -Unique)
}
function Get-InstallPlan {
  $exe = Join-Path $TargetDir 'Quntur.exe'
  $user = "$env:USERDOMAIN\$env:USERNAME"
  $on = @{ Task = [bool]$ui.ChkTask.IsChecked; Tray = [bool]$ui.ChkTray.IsChecked; Links = [bool]$ui.ChkLinks.IsChecked }
  $steps = @()
  $steps += New-Step 'setup.step.stop' $StopSb @($TargetDir, $PID)
  $steps += New-Step 'setup.step.copy' $CopySb @($Root, $TargetDir, $Source)
  if ($on.Task) { $steps += New-Step 'setup.step.task' $TaskSb @($TargetDir) }
  elseif ($Was.Task) { $steps += New-Step 'setup.step.task.off' $UnregSb @(, @('Quntur', 'Kuntur')) } # legacy names included
  if ($on.Tray) { $steps += New-Step 'setup.step.tray' $TrayTaskSb @((Join-Path $TargetDir 'guardian.ps1'), $user) }
  elseif ($Was.Tray) { $steps += New-Step 'setup.step.tray.off' $UnregSb @(, @('Quntur bandeja', 'Kuntur bandeja')) } # legacy names included
  if ($on.Links) {
    $steps += New-Step 'setup.step.links' $LinkSb @($StartLnk, $exe, '', ($exe + ',0'), $TargetDir)
    $steps += New-Step 'setup.step.links' $LinkSb @($DesktopLnk, $exe, '', ($exe + ',0'), $TargetDir)
  }
  elseif ($Was.Links) {
    $steps += New-Step 'setup.step.links.off' $UnlinkSb @($StartLnk)
    $steps += New-Step 'setup.step.links.off' $UnlinkSb @($DesktopLnk)
  }
  $steps += New-Step 'setup.step.reg' $RegSb @($TargetDir, $UninstallKey)
  $steps
}
function Get-UninstallPlan {
  $steps = @()
  $guardian = Join-Path $TargetDir 'guardian.ps1'
  $steps += New-Step 'setup.step.stop' $StopSb @($TargetDir, $PID)
  if ([bool]$ui.ChkUndo.IsChecked -and (Test-Path -LiteralPath $guardian)) {
    $ids = @(Get-AppliedIds)
    $size = 8
    for ($a = 0; $a -lt $ids.Count; $a += $size) {
      $chunk = [string[]]@($ids[$a..([math]::Min($a + $size, $ids.Count) - 1)])
      $steps += New-Step 'setup.step.undo' $UndoSb @($TargetDir, $chunk) @{ i = [math]::Min($a + $size, $ids.Count); n = $ids.Count }
    }
  }
  $steps += New-Step 'setup.step.tasks' $UnregSb @(, @('Quntur', 'Quntur bandeja', 'Kuntur', 'Kuntur bandeja', 'Guardian de Windows')) # legacy names included
  foreach ($l in $StartLnk, $DesktopLnk, $OldLnk) { $steps += New-Step 'setup.step.links.off' $UnlinkSb @($l) }
  $steps += New-Step 'setup.step.reg.off' $RegOffSb @($UninstallKey)
  $steps += New-Step 'setup.step.files' $DirOffSb @($TargetDir)
  $steps
}

# ---------- Window ----------
$VM = [Quntur.Bag]::new()
$win = Import-QunturXaml (Join-Path $PSScriptRoot 'setup.xaml')
$win.DataContext = $VM
$ui = @{}
foreach ($n in 'Root', 'BtnMin', 'BtnClose', 'ChkTask', 'ChkTray', 'ChkLinks', 'ChkUndo', 'BtnPrimary', 'BtnOpen', 'BtnDone') { $ui[$n] = $win.FindName($n) }
$IconOk = Set-WindowIcon $win @($Ico, (Join-Path $Root 'brand\quntur-256.png'))
$script:Dark = $true; $script:MicaOn = $false
function Set-Theme([bool]$dark) { $script:Dark = $dark; Set-ThemeResources $win $dark $script:MicaOn }
$script:Stage = 'opts'; $script:Warns = New-Object Collections.Generic.List[string]; $script:DirLeft = $false
$script:Q = New-Object 'System.Collections.Generic.Queue[object]'; $script:Cur = $null; $script:StepI = 0; $script:StepN = 0

function Update-Texts {
  $VM.Begin()
  foreach ($k in (Get-Dict 'es').Keys) { $VM["t.$k"] = T $k }
  $VM.End()
}
function Set-Stage([string]$s) {
  $script:Stage = $s
  $VM.Begin()
  $VM['OptsVis'] = (Vis ($s -eq 'opts')); $VM['PgVis'] = (Vis ($s -eq 'run')); $VM['DoneVis'] = (Vis ($s -eq 'done')); $VM['ErrVis'] = (Vis ($s -eq 'error'))
  $VM['WarnVis'] = (Vis ($s -eq 'done' -and $script:Warns.Count -gt 0))
  $VM['PrimaryVis'] = (Vis ($s -eq 'opts')); $VM['OpenVis'] = (Vis ($s -eq 'done' -and -not $Uninstalling))
  $VM['CloseText'] = T $(if ($s -eq 'opts') { 'dlg.cancel' } else { 'win.close' })
  $VM['CloseEn'] = ($s -ne 'run'); $VM['OptsEn'] = ($s -eq 'opts')
  $VM.End()
  $ui.BtnPrimary.IsDefault = ($s -eq 'opts'); $ui.BtnOpen.IsDefault = ($s -eq 'done' -and -not $Uninstalling)
}
function Set-Fail([string]$stepLabel, [string]$msg) {
  Write-UiLog ('setup {0}: {1}: {2}' -f $Kind, $stepLabel, $msg)
  $VM.Begin()
  $VM['ErrText'] = T 'setup.err.step' @{ step = $stepLabel; msg = $msg }
  $VM['ErrFix'] = T 'setup.err.fix' @{ dir = $TargetDir }
  $VM.End()
  Set-Stage 'error'
}
function Start-NextStep {
  if ($script:Q.Count -eq 0) { Complete-Plan; return }
  $s = $script:Q.Dequeue(); $script:StepI++
  $v = @{ dir = $TargetDir }
  if ($s.Vars) { foreach ($k in $s.Vars.Keys) { $v[$k] = $s.Vars[$k] } }
  $VM.Begin()
  $VM['PgText'] = T $s.Key $v
  $VM['PgValue'] = [double](($script:StepI - 1) / [math]::Max(1, $script:StepN))
  $VM.End()
  $ps = [powershell]::Create()
  [void]$ps.AddScript($s.Work.ToString())
  foreach ($a in $s.Params) { [void]$ps.AddArgument($a) }
  $script:Cur = @{ Ps = $ps; H = $ps.BeginInvoke(); Step = $s; Label = [string]$VM['PgText'] }
}
function Complete-Plan {
  $VM.Begin()
  $VM['PgValue'] = 1.0
  $VM['DoneTitle'] = T "setup.done.$Kind"; $VM['DoneText'] = T "setup.done.$Kind.d"
  $VM['WarnText'] = (@($script:Warns | Select-Object -Unique) -join ' ')
  $VM.End()
  Set-Stage 'done'
}
function Start-Plan($steps) {
  $script:Q.Clear(); foreach ($s in $steps) { $script:Q.Enqueue($s) }
  $script:StepN = $script:Q.Count; $script:StepI = 0
  Set-Stage 'run'
  Start-NextStep
}
function Step-Poll {
  if (-not $script:Cur -or -not $script:Cur.H.IsCompleted) { return }
  $c = $script:Cur; $script:Cur = $null
  $res = @(); $errs = @()
  try { $res = @($c.Ps.EndInvoke($c.H)); $errs = @($c.Ps.Streams.Error | ForEach-Object { $_.ToString() }) } catch { $errs = @($_.Exception.Message) }
  $c.Ps.Dispose()
  if ($errs.Count) { $script:Q.Clear(); Set-Fail $c.Label $errs[0]; return }
  foreach ($r in $res) {
    if ($r -is [hashtable]) {
      if ($r.ContainsKey('Warn')) { $script:Warns.Add((T ([string]$r.Warn) @{ dir = $TargetDir })) }
      if ($r.ContainsKey('Left') -and $r.Left) { $script:DirLeft = $true }
    }
  }
  Start-NextStep
}
# On close: delete this window's own temp copy (installer or uninstaller) and, after an uninstall, the install folder
# if something still held it; runs after this process has ended.
function Invoke-Cleanup {
  if ($IsShot) { return }
  $cmds = @()
  if ((Split-Path -Leaf $Root) -match '^Quntur-(uninstall|setup)-[0-9a-fA-F]+$') { $cmds += ('rd /s /q "{0}"' -f $Root) }
  if ($Uninstalling -and $script:DirLeft -and (Split-Path -Leaf $TargetDir) -eq 'Quntur') { $cmds += ('rd /s /q "{0}"' -f $TargetDir) }
  if (-not $cmds.Count) { return }
  try { Start-Process -FilePath (Join-Path $env:SystemRoot 'System32\cmd.exe') -ArgumentList ('/c ping -n 4 127.0.0.1 >nul & ' + ($cmds -join ' & ')) -WindowStyle Hidden } catch { }
}

# ---------- Initial state ----------
$VM['AdminVis'] = (Vis ($IsAdmin -or $IsShot))
$VM['Title'] = T "setup.title.$Kind"
$VM['Lead'] = T "setup.lead.$Kind" @{ dir = $TargetDir }
$VM['DirText'] = T 'setup.dir' @{ dir = $TargetDir }
$VM['InstallVis'] = (Vis (-not $Uninstalling)); $VM['UninstallVis'] = (Vis $Uninstalling)
$VM['PrimaryText'] = T "setup.btn.$Kind"
$VM['PgValue'] = 0.0; $VM['PgText'] = ''; $VM['WarnText'] = ''; $VM['ErrText'] = ''; $VM['ErrFix'] = ''
$win.Title = $VM['Title']
$ui.ChkTask.IsChecked = if ($Kind -eq 'update') { $Was.Task } else { $true }
$ui.ChkTray.IsChecked = if ($Kind -eq 'update') { $Was.Tray } else { $true }
$ui.ChkLinks.IsChecked = if ($Kind -eq 'update') { $Was.Links } else { $true }
Update-Texts
Set-Theme (Get-AppsDark)
Set-Stage 'opts'
# Problems found before anything is touched
$script:Blocked = $false
if (-not $IsShot) {
  if ($Uninstalling -and -not (Test-QunturDir $Dir)) {
    $script:Blocked = $true; $VM['ErrText'] = T 'setup.err.dir' @{ dir = $Dir }; $VM['ErrFix'] = ''; Set-Stage 'error'
  }
  elseif (-not $Uninstalling -and -not (Test-Path -LiteralPath $Source -PathType Leaf)) {
    $script:Blocked = $true; $VM['ErrText'] = T 'setup.err.source' @{ path = $Source }; $VM['ErrFix'] = ''; Set-Stage 'error'
  }
}

# ---------- Events ----------
$ui.BtnPrimary.add_Click({
    if ($script:Stage -ne 'opts' -or $script:Blocked) { return }
    Start-Plan $(if ($Uninstalling) { Get-UninstallPlan } else { Get-InstallPlan })
  })
$ui.BtnOpen.add_Click({
    $exe = Join-Path $TargetDir 'Quntur.exe'
    if (Test-Path -LiteralPath $exe) { try { Start-Process -FilePath $exe -WorkingDirectory $TargetDir } catch { Write-UiLog ('open: ' + $_.Exception.Message) } }
    $win.Close()
  })
$ui.BtnDone.add_Click({ $win.Close() })
$ui.BtnClose.add_Click({ $win.Close() })
$ui.BtnMin.add_Click({ $win.WindowState = 'Minimized' })
$win.add_PreviewKeyDown({ param($s, $e) if ($e.Key -eq 'Escape' -and $script:Stage -ne 'run') { $win.Close(); $e.Handled = $true } })
$win.add_Closing({ param($s, $e) if ($script:Stage -eq 'run') { $e.Cancel = $true } })
$win.add_Closed({
    if ($script:Watch) { $script:Watch.Stop() }
    Invoke-Cleanup
    if ([Windows.Application]::Current) { [Windows.Application]::Current.Shutdown() } })

# ---------- Screenshots (development only) ----------
function Save-Png([Windows.FrameworkElement]$el, [string]$path, [int]$w, [int]$h) {
  $el.Width = $w; $el.Height = $h
  $el.Dispatcher.Invoke([Action]{ }, [Windows.Threading.DispatcherPriority]::ContextIdle)
  $el.Measure([Windows.Size]::new($w, $h)); $el.Arrange([Windows.Rect]::new(0, 0, $w, $h))
  $el.Dispatcher.Invoke([Action]{ }, [Windows.Threading.DispatcherPriority]::ContextIdle)
  $el.UpdateLayout()
  $rtb = New-Object Windows.Media.Imaging.RenderTargetBitmap($w, $h, 96, 96, [Windows.Media.PixelFormats]::Pbgra32)
  $rtb.Render($el)
  $enc = New-Object Windows.Media.Imaging.PngBitmapEncoder
  $enc.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($rtb))
  $fs = [IO.File]::Create($path); try { $enc.Save($fs) } finally { $fs.Dispose() }
}
function Invoke-Shot {
  $base = [IO.Path]::Combine([IO.Path]::GetDirectoryName($Shot), [IO.Path]::GetFileNameWithoutExtension($Shot))
  $r = $ui.Root
  Save-Png $r $Shot 640 640
  Set-Stage 'run'; $VM['PgText'] = T 'setup.step.copy'; $VM['PgValue'] = 0.4
  Save-Png $r "$base-run.png" 640 640
  $script:Warns.Add((T 'setup.warn.undo'))
  $VM['DoneTitle'] = T "setup.done.$Kind"; $VM['DoneText'] = T "setup.done.$Kind.d"; $VM['WarnText'] = ($script:Warns -join ' ')
  Set-Stage 'done'; Save-Png $r "$base-done.png" 640 640
  $VM['ErrText'] = T 'setup.err.step' @{ step = (T 'setup.step.copy'); msg = 'Access to the path is denied.' }; $VM['ErrFix'] = T 'setup.err.fix' @{ dir = $TargetDir }
  Set-Stage 'error'; Save-Png $r "$base-error.png" 640 640
  Set-Stage 'opts'; Set-Theme (-not $script:Dark); Save-Png $r "$base-light.png" 640 640
}
if ($IsShot) {
  try { Invoke-Shot } catch { Write-Error $_; exit 1 }
  return
}

# ---------- Run ----------
$app.add_DispatcherUnhandledException({ param($s, $e) Write-UiLog $e.Exception.Message; $e.Handled = $true })
$Timer = New-Object Windows.Threading.DispatcherTimer
$Timer.Interval = [TimeSpan]::FromMilliseconds(150)
$Timer.add_Tick({ Step-Poll })
$script:MicaOn = Enable-Backdrop $win $script:Dark
Set-Theme $script:Dark
$script:Watch = New-Object Quntur.ThemeWatch $win.Dispatcher
$script:Watch.add_Changed([Action]{ $d = Get-AppsDark; if ($d -ne $script:Dark) { Set-Theme $d } })
$Timer.Start()
$win.Show()
[void]$win.Activate()
try { [void]$app.Run() } finally {
  $Timer.Stop()
  if ($Mutex) { try { $Mutex.ReleaseMutex() } catch { } }
}
