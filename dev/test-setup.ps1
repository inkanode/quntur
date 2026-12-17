# End-to-end test of dist\Quntur-setup.exe (install, run the installed app, uninstall) with UI Automation.
# Runs the REAL installer: it writes %ProgramFiles%\Quntur, the HKLM Uninstall key, the scheduled tasks 'Quntur' and 'Quntur bandeja'
# and the Start Menu / Desktop shortcuts, then removes them again through the uninstaller window.
# It never applies a tweak: the uninstall step unchecks "Deshacer todos los ajustes" (undo-all).
# Needs an elevated PowerShell on an interactive desktop (UIA cannot drive an elevated window from a normal one).
# Safety: refuses to run when Quntur is already installed. Tasks and shortcuts that exist before the test (for example from a
# source checkout) are exported first and restored at the end, because the installer replaces them by design.
# Usage (elevated): powershell -NoProfile -ExecutionPolicy Bypass -File dev\test-setup.ps1
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes
$A = [Windows.Automation.AutomationElement]
$T = [Windows.Automation.TreeScope]
$CT = [Windows.Automation.ControlType]
$Proj = Split-Path -Parent $PSScriptRoot
$SetupExe = Join-Path $Proj 'dist\Quntur-setup.exe'
$InstDir = Join-Path $env:ProgramFiles 'Quntur'
$UnKey = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\Quntur'
$StartLnk = Join-Path $env:ProgramData 'Microsoft\Windows\Start Menu\Programs\Quntur.lnk'
$DesktopLnk = Join-Path ([Environment]::GetFolderPath('CommonDesktopDirectory')) 'Quntur.lnk'
$TaskNames = 'Quntur', 'Quntur bandeja'
$Backup = Join-Path $env:TEMP ('quntur-setup-test-' + [guid]::NewGuid().ToString('N'))

function Write-Step([string]$m) { Write-Host ('[test-setup] ' + $m) }

function Wait-StUntil([scriptblock]$Test, [int]$Seconds, [string]$What) {
  $end = [DateTime]::UtcNow.AddSeconds($Seconds)
  while ([DateTime]::UtcNow -lt $end) {
    $r = & $Test
    if ($r) { return $r }
    Start-Sleep -Milliseconds 400
  }
  throw "Timeout ($Seconds s) waiting for: $What"
}

# All localized values of one key in the project's lang\*.psd1 (the test works in any UI language)
function Get-StLangValues([string]$Key) {
  $vals = New-Object System.Collections.Generic.List[string]
  foreach ($f in Get-ChildItem (Join-Path $Proj 'lang') -Filter '*.psd1') {
    $txt = [IO.File]::ReadAllText($f.FullName, [Text.Encoding]::UTF8)
    $m = [regex]::Match($txt, "'" + [regex]::Escape($Key) + "'\s*=\s*'((?:[^']|'')*)'")
    if ($m.Success) { $vals.Add($m.Groups[1].Value.Replace("''", "'")) }
  }
  $vals.ToArray()
}

function Get-StPids([string]$Like) {
  $l = @(Get-CimInstance Win32_Process -Filter "Name = 'powershell.exe'" -ErrorAction SilentlyContinue | Where-Object { $_.CommandLine -and $_.CommandLine -like $Like })
  [int[]]@($l | ForEach-Object { $_.ProcessId })
}

# Top-level window of powershell processes whose command line matches $Like and whose title is one of $Titles
function Find-StWindow([string]$Like, [string[]]$Titles) {
  $ids = Get-StPids $Like
  if (-not $ids.Count) { return $null }
  foreach ($w in $A::RootElement.FindAll($T::Children, [Windows.Automation.Condition]::TrueCondition)) {
    try { if (($ids -contains $w.Current.ProcessId) -and ($Titles -contains $w.Current.Name)) { return $w } } catch { }
  }
  return $null
}

function Get-StAll($root, $type) {
  $c = [Windows.Automation.PropertyCondition]::new($A::ControlTypeProperty, $type)
  $root.FindAll($T::Descendants, $c)
}
function Find-StByName($root, $type, [string[]]$Names) {
  # Collapsed WPF elements stay in the UIA tree; only on-screen ones count.
  foreach ($e in (Get-StAll $root $type)) { if ($Names -contains $e.Current.Name -and -not $e.Current.IsOffscreen) { return $e } }
  return $null
}
function Get-StToggle($box) { "$($box.GetCurrentPattern([Windows.Automation.TogglePattern]::Pattern).Current.ToggleState)" }
function Invoke-StButton($btn) { $btn.GetCurrentPattern([Windows.Automation.InvokePattern]::Pattern).Invoke() }

# Fails fast when the window shows the error state instead of waiting for the full timeout
function Wait-StDone($win, [string[]]$DoneNames, [string[]]$ErrTitles, [int]$Seconds, [string]$What) {
  $end = [DateTime]::UtcNow.AddSeconds($Seconds)
  while ([DateTime]::UtcNow -lt $end) {
    try {
      if (Find-StByName $win $CT::Text $DoneNames) { return }
      if (Find-StByName $win $CT::Text $ErrTitles) {
        $txt = @(Get-StAll $win $CT::Text | ForEach-Object { $_.Current.Name } | Where-Object { $_ }) -join ' | '
        throw "The window reports an error during ${What}: $txt"
      }
    } catch [System.Windows.Automation.ElementNotAvailableException] { }
    Start-Sleep -Milliseconds 400
  }
  throw "Timeout ($Seconds s) waiting for: $What"
}

function Get-StTask([string]$Name) {
  $svc = New-Object -ComObject Schedule.Service; $svc.Connect()
  try { $svc.GetFolder('\').GetTask($Name) } catch { $null }
}
function Assert-St([bool]$Cond, [string]$Msg) { if (-not $Cond) { throw "Assertion failed: $Msg" } }

function Show-StTree($w) {
  try {
    Write-Host '--- UIA elements (type: name) ---'
    $w.FindAll($T::Descendants, [Windows.Automation.Condition]::TrueCondition) | Where-Object { $_.Current.Name } | Select-Object -First 60 | ForEach-Object { Write-Host ('  ' + $_.Current.ControlType.ProgrammaticName + ': ' + $_.Current.Name) }
  } catch { }
}

$titlesInstall = @(Get-StLangValues 'setup.title.install')
$titlesUpdate = @(Get-StLangValues 'setup.title.update')
$titlesUninst = @(Get-StLangValues 'setup.title.uninstall')
$btnInstall = @(Get-StLangValues 'setup.btn.install')
$btnUninst = @(Get-StLangValues 'setup.btn.uninstall')
$btnOpen = @(Get-StLangValues 'setup.btn.open')
$btnClose = @(Get-StLangValues 'win.close')
$doneInstall = @(Get-StLangValues 'setup.done.install')
$doneUninst = @(Get-StLangValues 'setup.done.uninstall')
$errTitles = @(Get-StLangValues 'setup.err.title')
$undoNames = @(Get-StLangValues 'setup.opt.undo.t')
$mainTitles = @('Quntur')

$ok = $false
$fail = ''
$restore = @{ Tasks = @{}; Links = @{} }
$touched = $false
try {
  # ---- 0. preconditions
  $isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
  if (-not $isAdmin) { throw 'Run this test from an elevated PowerShell (UI Automation cannot drive an elevated window from a normal one).' }
  if (-not (Test-Path -LiteralPath $SetupExe)) { throw "Missing $SetupExe (run dev\build-exe.ps1)" }
  if ((Test-Path -LiteralPath $InstDir) -or (Test-Path -Path $UnKey)) { throw "Quntur is already installed ($InstDir or the Uninstall key exists). Uninstall it first; the test only covers a fresh install." }
  $m = $null
  if ([Threading.Mutex]::TryOpenExisting('Local\Quntur.UI', [ref]$m)) { $m.Dispose(); throw 'Another Quntur UI is running (single-instance mutex held). Close it and run the test again.' }
  if ([Threading.Mutex]::TryOpenExisting('Local\Quntur.Setup', [ref]$m)) { $m.Dispose(); throw 'Another Quntur setup window is open. Close it and run the test again.' }

  # Back up what the installer replaces by design (tasks and shortcuts from a source checkout), restored in finally
  New-Item -ItemType Directory -Path $Backup | Out-Null
  foreach ($n in $TaskNames) {
    if (Get-StTask $n) { $restore.Tasks[$n] = (Export-ScheduledTask -TaskName $n); Write-Step "backed up task '$n'" }
  }
  foreach ($l in $StartLnk, $DesktopLnk) {
    if (Test-Path -LiteralPath $l) { $c = Join-Path $Backup (([guid]::NewGuid().ToString('N')) + '.lnk'); Copy-Item -LiteralPath $l -Destination $c; $restore.Links[$l] = $c; Write-Step "backed up $l" }
  }

  # ---- 1. install with the default options
  $touched = $true
  Write-Step "start $SetupExe"
  Start-Process -FilePath $SetupExe -WorkingDirectory $env:TEMP | Out-Null
  $win = Wait-StUntil { Find-StWindow '*Quntur-setup-*' ($titlesInstall + $titlesUpdate) } 60 'the installer window'
  Write-Step ("window: '" + $win.Current.Name + "'")
  Assert-St ($titlesInstall -contains $win.Current.Name) 'a fresh install must say Install, not Update'
  $chkTask = Find-StByName $win $CT::CheckBox @(Get-StLangValues 'opt.task.t')
  $chkTray = Find-StByName $win $CT::CheckBox @(Get-StLangValues 'opt.tray.t')
  $chkLinks = Find-StByName $win $CT::CheckBox @(Get-StLangValues 'setup.opt.links.t')
  Assert-St ([bool]($chkTask -and $chkTray -and $chkLinks)) 'the three option checkboxes are present'
  foreach ($c in $chkTask, $chkTray, $chkLinks) { Assert-St ((Get-StToggle $c) -eq 'On') ("default option '" + $c.Current.Name + "' is checked") }
  Write-Step 'options: task, tray, shortcuts are checked by default'
  $btn = Find-StByName $win $CT::Button $btnInstall
  Assert-St ([bool]$btn) 'the Install button exists'
  Invoke-StButton $btn
  Write-Step 'installing...'
  Wait-StDone $win $doneInstall $errTitles 180 'the install to finish'
  $open = Find-StByName $win $CT::Button $btnOpen
  Assert-St ([bool]$open) 'the Open Quntur button is shown when the install is done'
  Write-Step 'install finished'

  # ---- 2. assert the result
  foreach ($r in 'Quntur.exe', 'guardian.ps1', 'tweaks.psd1', 'edition.txt', 'ui\ui.ps1', 'ui\ui.xaml', 'ui\setup.ps1', 'ui\setup.xaml', 'ui\theme.xaml', 'ui\common.ps1', 'lang\es.psd1', 'lang\en.psd1', 'brand\quntur.ico') {
    Assert-St (Test-Path -LiteralPath (Join-Path $InstDir $r)) "installed file missing: $r"
  }
  Assert-St (([IO.File]::ReadAllText((Join-Path $InstDir 'edition.txt'))).Trim() -eq 'installed') 'edition.txt says installed'
  foreach ($n in $TaskNames) { Assert-St ([bool](Get-StTask $n)) "scheduled task '$n' exists" }
  $task = Get-StTask 'Quntur'
  Assert-St ($task.Definition.Actions.Item(1).Arguments -like "*$InstDir*guardian.ps1*") "task 'Quntur' points into $InstDir"
  $sh = New-Object -ComObject WScript.Shell
  foreach ($l in $StartLnk, $DesktopLnk) {
    Assert-St (Test-Path -LiteralPath $l) "shortcut exists: $l"
    Assert-St ($sh.CreateShortcut($l).TargetPath -eq (Join-Path $InstDir 'Quntur.exe')) "shortcut targets <dir>\Quntur.exe: $l"
  }
  $k = Get-ItemProperty -Path $UnKey
  $ver = (Get-Item -LiteralPath (Join-Path $InstDir 'Quntur.exe')).VersionInfo.ProductVersion
  Assert-St ($k.DisplayName -eq 'Quntur') 'DisplayName'
  Assert-St ($k.DisplayVersion -eq $ver -and $ver) "DisplayVersion equals the exe product version ($ver)"
  Assert-St ($k.Publisher -eq 'InkaNode') 'Publisher'
  Assert-St ($k.DisplayIcon -eq ((Join-Path $InstDir 'Quntur.exe') + ',0')) 'DisplayIcon'
  Assert-St ($k.UninstallString -eq ('"' + (Join-Path $InstDir 'Quntur.exe') + '" /uninstall')) 'UninstallString'
  Assert-St ($k.InstallLocation -eq $InstDir) 'InstallLocation'
  Assert-St ([int]$k.EstimatedSize -gt 0) 'EstimatedSize (KB) is positive'
  Assert-St ([int]$k.NoModify -eq 1 -and [int]$k.NoRepair -eq 1) 'NoModify and NoRepair are 1'
  Write-Step 'install assertions passed (files, edition, tasks, shortcuts, Uninstall key)'

  # ---- 3. close the installer window
  Invoke-StButton (Find-StByName $win $CT::Button $btnClose)
  Wait-StUntil { -not (Find-StWindow '*Quntur-setup-*' ($titlesInstall + $titlesUpdate)) } 15 'the installer window to close' | Out-Null

  # ---- 4. the installed app opens its main window
  Write-Step 'launch the installed Quntur.exe'
  Start-Process -FilePath (Join-Path $InstDir 'Quntur.exe') -WorkingDirectory $InstDir | Out-Null
  $main = Wait-StUntil { Find-StWindow ('*' + (Join-Path $InstDir 'guardian.ps1') + '*') $mainTitles } 60 'the Quntur main window of the installed copy'
  Write-Step ("main window: '" + $main.Current.Name + "' pid " + $main.Current.ProcessId)
  $mainPid = $main.Current.ProcessId
  $main.GetCurrentPattern([Windows.Automation.WindowPattern]::Pattern).Close()
  # With the tray option on, closing hides the window to the tray instead of exiting (expected); then end the process.
  Wait-StUntil { $p = Get-Process -Id $mainPid -ErrorAction SilentlyContinue; -not $p -or $p.MainWindowHandle -eq [IntPtr]::Zero } 20 'the main window to close or hide' | Out-Null
  Stop-Process -Id $mainPid -Force -ErrorAction SilentlyContinue
  Write-Step 'main window appeared and closed'

  # ---- 5. update: user data survives, and unchecking the tray option removes only the tray task
  Write-Step 'update phase: put user data into the install dir'
  $utf8 = New-Object Text.UTF8Encoding($false)
  $userFiles = 'config.json', 'estado.json', 'revision.json', 'guardian.log'
  foreach ($f in 'config.json', 'estado.json', 'revision.json') {
    $src = Join-Path $Proj $f
    if (Test-Path -LiteralPath $src) { [IO.File]::WriteAllBytes((Join-Path $InstDir $f), [IO.File]::ReadAllBytes($src)) }
    else { [IO.File]::WriteAllText((Join-Path $InstDir $f), '{}', $utf8) }
  }
  [IO.File]::WriteAllText((Join-Path $InstDir 'guardian.log'), "test-setup sentinel line`r`n", $utf8)
  $hashes = @{}
  foreach ($f in $userFiles) { $hashes[$f] = (Get-FileHash -LiteralPath (Join-Path $InstDir $f) -Algorithm SHA256).Hash }

  Write-Step "start $SetupExe again (update)"
  Start-Process -FilePath $SetupExe -WorkingDirectory $env:TEMP | Out-Null
  $win = Wait-StUntil { Find-StWindow '*Quntur-setup-*' ($titlesInstall + $titlesUpdate) } 60 'the installer window (update)'
  Write-Step ("window: '" + $win.Current.Name + "'")
  Assert-St ($titlesUpdate -contains $win.Current.Name) 'an existing install must say Update, not Install'
  $chkTask = Find-StByName $win $CT::CheckBox @(Get-StLangValues 'opt.task.t')
  $chkTray = Find-StByName $win $CT::CheckBox @(Get-StLangValues 'opt.tray.t')
  $chkLinks = Find-StByName $win $CT::CheckBox @(Get-StLangValues 'setup.opt.links.t')
  Assert-St ([bool]($chkTask -and $chkTray -and $chkLinks)) 'update: the three option checkboxes are present'
  foreach ($c in $chkTask, $chkTray, $chkLinks) { Assert-St ((Get-StToggle $c) -eq 'On') ("update: option '" + $c.Current.Name + "' reflects the current state (checked)") }
  $chkTray.GetCurrentPattern([Windows.Automation.TogglePattern]::Pattern).Toggle()
  Assert-St ((Get-StToggle $chkTray) -eq 'Off') 'update: tray option is unchecked now'
  Assert-St (((Get-StToggle $chkTask) -eq 'On') -and ((Get-StToggle $chkLinks) -eq 'On')) 'update: task and shortcuts options stay checked'
  $btn = Find-StByName $win $CT::Button @(Get-StLangValues 'setup.btn.update')
  Assert-St ([bool]$btn) 'the Update button exists'
  Invoke-StButton $btn
  Write-Step 'updating...'
  Wait-StDone $win @(Get-StLangValues 'setup.done.update') $errTitles 180 'the update to finish'
  Invoke-StButton (Find-StByName $win $CT::Button $btnClose)
  Wait-StUntil { -not (Find-StWindow '*Quntur-setup-*' ($titlesInstall + $titlesUpdate)) } 15 'the installer window to close (update)' | Out-Null

  foreach ($f in $userFiles) {
    Assert-St ((Get-FileHash -LiteralPath (Join-Path $InstDir $f) -Algorithm SHA256).Hash -eq $hashes[$f]) "update kept $f unchanged"
  }
  Assert-St (([IO.File]::ReadAllText((Join-Path $InstDir 'edition.txt'))).Trim() -eq 'installed') 'update: edition.txt still says installed'
  Assert-St (Test-Path -LiteralPath (Join-Path $InstDir 'Quntur.exe')) 'update: Quntur.exe exists'
  $task = Get-StTask 'Quntur'
  Assert-St ([bool]$task) "update: scheduled task 'Quntur' still exists"
  Assert-St ($task.Definition.Actions.Item(1).Arguments -like "*$InstDir*guardian.ps1*") "update: task 'Quntur' points into $InstDir"
  Assert-St (-not (Get-StTask 'Quntur bandeja')) "update: scheduled task 'Quntur bandeja' was removed"
  foreach ($l in $StartLnk, $DesktopLnk) { Assert-St (Test-Path -LiteralPath $l) "update: shortcut still exists: $l" }
  Assert-St (Test-Path -Path $UnKey) 'update: the Uninstall key is still present'
  Write-Step 'update assertions passed (user data kept, tray task removed, rest intact)'

  # ---- 6. uninstall without undoing tweaks
  Write-Step 'run <dir>\Quntur.exe /uninstall'
  Start-Process -FilePath (Join-Path $InstDir 'Quntur.exe') -ArgumentList '/uninstall' -WorkingDirectory $env:TEMP | Out-Null
  $uw = Wait-StUntil { Find-StWindow '*Quntur-uninstall-*' $titlesUninst } 60 'the uninstaller window'
  Write-Step ("window: '" + $uw.Current.Name + "'")
  $undo = Find-StByName $uw $CT::CheckBox $undoNames
  Assert-St ([bool]$undo) 'the undo-all checkbox is present'
  Assert-St ((Get-StToggle $undo) -eq 'On') 'undo-all is checked by default'
  $undo.GetCurrentPattern([Windows.Automation.TogglePattern]::Pattern).Toggle()
  Assert-St ((Get-StToggle $undo) -eq 'Off') 'undo-all is unchecked now (the test never undoes tweaks)'
  $ub = Find-StByName $uw $CT::Button $btnUninst
  Assert-St ([bool]$ub) 'the Uninstall button exists'
  Invoke-StButton $ub
  Write-Step 'uninstalling...'
  Wait-StDone $uw $doneUninst $errTitles 120 'the uninstall to finish'
  Invoke-StButton (Find-StByName $uw $CT::Button $btnClose)
  Wait-StUntil { -not (Find-StWindow '*Quntur-uninstall-*' $titlesUninst) } 15 'the uninstaller window to close' | Out-Null

  # ---- 7. everything is gone
  Wait-StUntil { -not (Test-Path -LiteralPath $InstDir) } 20 "the install folder $InstDir to be removed" | Out-Null
  Assert-St (-not (Test-Path -Path $UnKey)) 'the Uninstall key is removed'
  foreach ($n in $TaskNames) { Assert-St (-not (Get-StTask $n)) "scheduled task '$n' is removed" }
  foreach ($l in $StartLnk, $DesktopLnk) { Assert-St (-not (Test-Path -LiteralPath $l)) "shortcut is removed: $l" }
  Wait-StUntil { @(Get-ChildItem -Path $env:TEMP -Directory -Filter 'Quntur-uninstall-*' -ErrorAction SilentlyContinue).Count -eq 0 } 20 'the uninstaller temp copy to delete itself' | Out-Null
  Write-Step 'uninstall assertions passed (folder, key, tasks, shortcuts, temp copy)'
  $ok = $true
}
catch {
  $fail = $_.Exception.Message
  foreach ($set in @(@('*Quntur-setup-*', ($titlesInstall + $titlesUpdate)), @('*Quntur-uninstall-*', $titlesUninst))) {
    try { $w = Find-StWindow $set[0] $set[1]; if ($w) { Show-StTree $w } } catch { }
  }
}
finally {
  # Leftovers: close any window we opened, stop installed-copy processes, remove what a failed run left behind
  foreach ($set in @(@('*Quntur-setup-*', ($titlesInstall + $titlesUpdate)), @('*Quntur-uninstall-*', $titlesUninst))) {
    try { $w = Find-StWindow $set[0] $set[1]; if ($w) { $w.GetCurrentPattern([Windows.Automation.WindowPattern]::Pattern).Close() } } catch { }
  }
  if ($touched -and -not $ok) {
    foreach ($id in (Get-StPids ('*' + $InstDir + '*'))) { Stop-Process -Id $id -Force -ErrorAction SilentlyContinue }
    if (Test-Path -Path $UnKey) { Write-Host "warning: the Uninstall key is still there; remove it with: Remove-Item '$UnKey' -Recurse" }
    if (Test-Path -LiteralPath $InstDir) { Write-Host "warning: $InstDir is still there; run '$InstDir\Quntur.exe /uninstall' or delete it" }
  }
  if ($touched) {
    # Put back what existed before the test (tasks and shortcuts of a source checkout)
    foreach ($n in $restore.Tasks.Keys) {
      try { Register-ScheduledTask -TaskName $n -Xml $restore.Tasks[$n] -Force | Out-Null; Write-Step "restored task '$n'" } catch { Write-Host "warning: could not restore task '$n': $($_.Exception.Message)" }
    }
    foreach ($l in $restore.Links.Keys) {
      try { Copy-Item -LiteralPath $restore.Links[$l] -Destination $l -Force; Write-Step "restored $l" } catch { Write-Host "warning: could not restore ${l}: $($_.Exception.Message)" }
    }
  }
  Remove-Item -LiteralPath $Backup -Recurse -Force -ErrorAction SilentlyContinue
}
if ($ok) { Write-Host 'OK setup'; exit 0 }
Write-Host ('FAIL: ' + $fail)
exit 1
