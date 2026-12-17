# End-to-end test of the portable exe dist\Quntur-portable.exe (extraction + UI Automation on the per-app keep list).
# Only navigates, expands and toggles the keep checkbox of Microsoft.Paint (and back). Never clicks Apply/Undo/profiles/game mode.
# Everything runs in a copy under %TEMP%; the project's own config.json/estado.json/revision.json are never touched.
# Usage: powershell -NoProfile -ExecutionPolicy Bypass -File dev\test-exe.ps1
# Quntur is single-instance (mutex Local\Quntur.UI): if another Quntur UI is running (e.g. the tray), the exe copy cannot open a window.
# Default: fail with a message. With -ReplaceRunning the running UI process(es) are stopped for the test and started again afterwards
# with the same command line.
param([switch]$ReplaceRunning)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes
$A = [Windows.Automation.AutomationElement]
$T = [Windows.Automation.TreeScope]
$CT = [Windows.Automation.ControlType]
$Proj = Split-Path -Parent $PSScriptRoot
$ExeSrc = Join-Path $Proj 'dist\Quntur-portable.exe'
$Work = Join-Path $env:TEMP ('quntur-exe-test-' + [guid]::NewGuid().ToString('N'))
$AppDir = Join-Path $Work 'Quntur'
$Leaf = Split-Path -Leaf $Work
$Pkgs = @('Microsoft.Windows.Photos', 'Microsoft.WindowsCalculator', 'Microsoft.Paint', 'Microsoft.WindowsNotepad', 'Microsoft.WindowsTerminal')

function Write-Step([string]$m) { Write-Host ("[test-exe] " + $m) }

# PIDs of every process (powershell child) whose command line points into the temp copy
function Get-QtPids {
  $l = @(Get-CimInstance Win32_Process -Filter "Name = 'powershell.exe'" -ErrorAction SilentlyContinue | Where-Object { $_.CommandLine -and $_.CommandLine -like "*$Leaf*" })
  [int[]]@($l | ForEach-Object { $_.ProcessId })
}

# Top-level window of those processes whose title contains "Quntur"
function Find-QtWindow {
  $ids = Get-QtPids
  if (-not $ids.Count) { return $null }
  foreach ($w in $A::RootElement.FindAll($T::Children, [Windows.Automation.Condition]::TrueCondition)) {
    try { if (($ids -contains $w.Current.ProcessId) -and $w.Current.Name -like '*Quntur*') { return $w } } catch { }
  }
  return $null
}

function Wait-QtUntil([scriptblock]$Test, [int]$Seconds, [string]$What) {
  $end = [DateTime]::UtcNow.AddSeconds($Seconds)
  while ([DateTime]::UtcNow -lt $end) {
    $r = & $Test
    if ($r) { return $r }
    Start-Sleep -Milliseconds 400
  }
  throw "Timeout ($Seconds s) waiting for: $What"
}

# All localized values of one key in the project's lang\*.psd1 (so the test works in any UI language)
function Get-QtLangValues([string]$Key) {
  $vals = New-Object System.Collections.Generic.List[string]
  foreach ($f in Get-ChildItem (Join-Path $Proj 'lang') -Filter '*.psd1') {
    $txt = [IO.File]::ReadAllText($f.FullName, [Text.Encoding]::UTF8)
    $m = [regex]::Match($txt, "'" + [regex]::Escape($Key) + "'\s*=\s*'((?:[^']|'')*)'")
    if ($m.Success) { $vals.Add($m.Groups[1].Value.Replace("''", "'")) }
  }
  $vals.ToArray()
}

function Select-QtByName($list, [string[]]$Names) {
  foreach ($e in $list) { if ($Names -contains $e.Current.Name) { return $e } }
  return $null
}

function Get-QtAll($root, $type) {
  $c = [Windows.Automation.PropertyCondition]::new($A::ControlTypeProperty, $type)
  $root.FindAll($T::Descendants, $c)
}

# The 5 app checkboxes of the detail pane, in order
function Get-QtAppBoxes($win) { @(Get-QtAll $win $CT::CheckBox) }

function Read-QtKeep {
  $f = Join-Path $AppDir 'config.json'
  # the leading comma keeps an empty array from collapsing to $null; $null means "unreadable right now"
  if (-not (Test-Path -LiteralPath $f)) { return , @() }
  try { $o = [IO.File]::ReadAllText($f, [Text.Encoding]::UTF8) | ConvertFrom-Json } catch { return $null }
  if ($o -and $o.PSObject.Properties['keep']) { return , @($o.keep | Where-Object { $_ }) }
  return , @()
}

# Does a checkbox show the "not installed" caption? (text children are in the raw UIA tree)
function Get-QtAbsentFlag($box, [string[]]$AbsentTexts) {
  $txt = @(Get-QtAll $box $CT::Text | ForEach-Object { $_.Current.Name })
  [pscustomobject]@{ Texts = $txt; Absent = [bool](@($txt | Where-Object { $AbsentTexts -contains $_ }).Count) }
}

# Is another Quntur UI instance holding the single-instance mutex?
function Test-QtOtherInstance {
  $m = $null
  if ([Threading.Mutex]::TryOpenExisting('Local\Quntur.UI', [ref]$m)) { $m.Dispose(); return $true }
  return $false
}

$ok = $false
$fail = ''
$win = $null
$stopped = @()
try {
  if (-not (Test-Path -LiteralPath $ExeSrc)) { throw "Missing $ExeSrc" }
  if (Test-QtOtherInstance) {
    if (-not $ReplaceRunning) { throw 'Another Quntur UI is running (single-instance mutex held). Close it or rerun with -ReplaceRunning (it is restarted afterwards).' }
    $stopped = @(Get-CimInstance Win32_Process -Filter "Name = 'powershell.exe'" | Where-Object { $_.CommandLine -match '(guardian\.ps1|ui\.ps1)"? .*-UI|ui[\\/]ui\.ps1' -and $_.ProcessId -ne $PID })
    if (-not $stopped.Count) { throw 'Single-instance mutex held but no Quntur UI process found to replace' }
    foreach ($p in $stopped) { Write-Step ("stopping running UI pid " + $p.ProcessId); Stop-Process -Id $p.ProcessId -Force }
    Wait-QtUntil { -not (Test-QtOtherInstance) } 15 'running Quntur UI to release the mutex' | Out-Null
  }

  # ---- 1. copy and start
  New-Item -ItemType Directory -Path $Work | Out-Null
  $exe = Join-Path $Work 'Quntur.exe'
  Copy-Item -LiteralPath $ExeSrc -Destination $exe
  Write-Step "start $exe"
  Start-Process -FilePath $exe -WorkingDirectory $Work | Out-Null
  $win = Wait-QtUntil { Find-QtWindow } 60 'Quntur window of the powershell child'
  Write-Step ("window: '" + $win.Current.Name + "' pid " + $win.Current.ProcessId)

  # ---- 2. extraction
  foreach ($r in 'guardian.ps1', 'tweaks.psd1', 'ui\ui.ps1', 'lang\es.psd1') {
    if (-not (Test-Path -LiteralPath (Join-Path $AppDir $r))) { throw "Extraction: missing $r" }
  }
  $edFile = Join-Path $AppDir 'edition.txt'
  if (-not (Test-Path -LiteralPath $edFile) -or ([IO.File]::ReadAllText($edFile).Trim() -ne 'portable')) { throw 'Extraction: edition.txt missing or not portable' }
  $h1 = (Get-FileHash -LiteralPath (Join-Path $AppDir 'tweaks.psd1') -Algorithm SHA256).Hash
  $h2 = (Get-FileHash -LiteralPath (Join-Path $Proj 'tweaks.psd1') -Algorithm SHA256).Hash
  if ($h1 -ne $h2) { throw 'Extraction: tweaks.psd1 differs from the project copy' }
  $n = ([regex]::Matches([IO.File]::ReadAllText((Join-Path $Proj 'tweaks.psd1'), [Text.Encoding]::UTF8), "Id = '[^']+'; Category =")).Count
  Write-Step "extraction ok, tweaks.psd1 identical ($n tweaks)"
  if ($n -ne 190) { Write-Step "note: expected 190 tweaks, catalog has $n" }

  # ---- 3. navigate: category 'apps' -> tweak 'apps.basicas' -> per-app list
  $catNames = @(Get-QtLangValues 'cat.apps.name') + 'Apps innecesarias'
  $twNames = @(Get-QtLangValues 'tw.apps.basicas.name')
  $absentTexts = @(Get-QtLangValues 'app.absent')
  # Open (or re-open: the UI returns to Home after each engine run) the per-app sublist of apps.basicas
  $openApps = {
    $nav = Wait-QtUntil { Select-QtByName (Get-QtAll $win $CT::RadioButton) $catNames } 30 'navigation item of category apps'
    $nav.GetCurrentPattern([Windows.Automation.SelectionItemPattern]::Pattern).Select()
    $row = Wait-QtUntil { Select-QtByName (Get-QtAll $win $CT::Button) $twNames } 20 'row of tweak apps.basicas'
    $row.GetCurrentPattern([Windows.Automation.InvokePattern]::Pattern).Invoke()
    Wait-QtUntil { $b = Get-QtAppBoxes $win; if ($b.Count -ge 1) { $true } } 20 'per-app sublist' | Out-Null
    Write-Step ("opened: " + $nav.Current.Name + " > " + $row.Current.Name)
  }
  & $openApps

  # expected installed state on this machine
  $expect = @{}
  foreach ($p in $Pkgs) { $expect[$p] = [bool](@(Get-AppxPackage -AllUsers -Name $p -ErrorAction SilentlyContinue).Count) }

  # The app info loads asynchronously and rebuilds the list: wait until the UI agrees with the machine
  $script:seen = @()
  $state = {
    $b = Get-QtAppBoxes $win
    if ($b.Count -ne 5) { return $null }
    $rows = @()
    for ($i = 0; $i -lt 5; $i++) {
      $f = Get-QtAbsentFlag $b[$i] $absentTexts
      $rows += [pscustomobject]@{ Pkg = $Pkgs[$i]; UiName = $b[$i].Current.Name; Enabled = $b[$i].Current.IsEnabled; UiInstalled = (-not $f.Absent); Expected = $expect[$Pkgs[$i]]; Texts = ($f.Texts -join ' | ') }
    }
    $script:seen = $rows
    if (@($rows | Where-Object { $_.UiInstalled -ne $_.Expected }).Count -eq 0) { return $rows }
    return $null
  }
  try { $rows = Wait-QtUntil $state 45 'UI installed state to match Get-AppxPackage' }
  catch { $script:seen | Format-Table Pkg, UiName, Expected, UiInstalled, Texts -AutoSize | Out-String | Write-Host; throw }
  Start-Sleep -Seconds 3
  if (-not (& $state)) { throw 'UI installed state changed after settling' }
  $boxes = Get-QtAppBoxes $win
  if ($boxes.Count -ne 5) { throw "Sublist shows $($boxes.Count) apps, expected 5" }
  Write-Step 'sublist lists 5 apps; installed state (UI dim shown as caption text, Opacity itself is not exposed to UIA):'
  $rows | ForEach-Object { Write-Step ("  {0,-30} ui='{1}' installed(machine)={2} installed(ui)={3} enabled={4}" -f $_.Pkg, $_.UiName, $_.Expected, $_.UiInstalled, $_.Enabled) }
  $hasTextProof = (@($rows | Where-Object { -not $_.Expected }).Count -gt 0)
  if (-not $hasTextProof) { Write-Step 'note: all 5 apps are installed here, so the "not installed" caption could not be observed (only absence of it was asserted)' }

  # ---- 4. keep checkbox of Microsoft.Paint
  $idx = [array]::IndexOf($Pkgs, 'Microsoft.Paint')
  $getPaint = { $b = Get-QtAppBoxes $win; if ($b.Count -eq 5) { $b[$idx] } }
  $setPaint = {
    param([string]$want)   # 'On' = Quntur removes it (not kept), 'Off' = kept
    $deadline = [DateTime]::UtcNow.AddSeconds(60)
    while ([DateTime]::UtcNow -lt $deadline) {
      try {
        $b = & $getPaint
        if (-not $b) { & $openApps; $b = & $getPaint }
        if ($b -and $b.Current.IsEnabled) {
          $tp = $b.GetCurrentPattern([Windows.Automation.TogglePattern]::Pattern)
          Write-Step ("Paint checkbox is " + $tp.Current.ToggleState + ", wanted " + $want)
          if ("$($tp.Current.ToggleState)" -eq $want) { return }
          $tp.Toggle()
          return
        }
      } catch { Write-Step ("retry: " + $_.Exception.Message) }
      Start-Sleep -Milliseconds 400
    }
    throw 'Paint checkbox not available/enabled'
  }
  $before = & $getPaint
  $st0 = "$($before.GetCurrentPattern([Windows.Automation.TogglePattern]::Pattern).Current.ToggleState)"
  Write-Step "Paint checkbox initial state: $st0 (On = Quntur removes it)"
  if ($st0 -ne 'On') { throw "Paint checkbox initial state is $st0, expected On (not kept)" }
  if (@(Read-QtKeep) -contains 'Microsoft.Paint') { throw 'Paint already in keep before the test' }

  & $setPaint 'Off'    # un-tick = keep
  Wait-QtUntil { $k = Read-QtKeep; if ($null -ne $k -and $k -contains 'Microsoft.Paint') { $true } } 10 'config.json keep to contain Microsoft.Paint' | Out-Null
  Write-Step 'keep contains Microsoft.Paint'

  # the engine runs -Conservar then -Check; setPaint waits for the checkbox to be enabled again (re-opening the list if needed)
  Start-Sleep -Seconds 2
  & $setPaint 'On'     # tick again = Quntur removes it
  Wait-QtUntil { $k = Read-QtKeep; if ($null -ne $k -and ($k -notcontains 'Microsoft.Paint')) { $true } } 45 'Microsoft.Paint to leave config.json keep' | Out-Null
  Write-Step 'keep no longer contains Microsoft.Paint'
  $ok = $true
}
catch {
  $fail = $_.Exception.Message
  # diagnostics: what UIA can see
  try {
    $w = Find-QtWindow
    if ($w) {
      Write-Host '--- UIA elements (type: name) ---'
      $w.FindAll($T::Descendants, [Windows.Automation.Condition]::TrueCondition) | Where-Object { $_.Current.Name } | Select-Object -First 80 | ForEach-Object { Write-Host ("  " + $_.Current.ControlType.ProgrammaticName + ": " + $_.Current.Name) }
    }
  } catch { }
}
finally {
  # ---- 5. close, kill leftovers, delete the temp copy
  try {
    $w = Find-QtWindow
    if ($w) { $w.GetCurrentPattern([Windows.Automation.WindowPattern]::Pattern).Close() }
    $end = [DateTime]::UtcNow.AddSeconds(10)
    while ([DateTime]::UtcNow -lt $end -and (Get-QtPids).Count) { Start-Sleep -Milliseconds 400 }
  } catch { }
  foreach ($id in (Get-QtPids)) { Stop-Process -Id $id -Force -ErrorAction SilentlyContinue }
  for ($i = 0; $i -lt 10 -and (Test-Path -LiteralPath $Work); $i++) {
    try { Remove-Item -LiteralPath $Work -Recurse -Force -ErrorAction Stop } catch { Start-Sleep -Milliseconds 500 }
  }
  if (Test-Path -LiteralPath $Work) { Write-Host "warning: could not delete $Work" }
  # restart what was stopped, with the same arguments
  foreach ($p in $stopped) {
    try {
      $args0 = $p.CommandLine -replace '^\s*("[^"]+"|\S+)\s*', ''
      Start-Process -FilePath (Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe') -ArgumentList $args0 -WindowStyle Hidden
      Write-Step "restarted: $args0"
    } catch { Write-Host ("warning: could not restart: " + $p.CommandLine) }
  }
}
if ($ok) { Write-Host 'OK exe'; exit 0 }
Write-Host ("FAIL: " + $fail)
exit 1
