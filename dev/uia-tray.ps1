param([string]$Step = 'open', [string]$Tog = 'TogTray')
Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes
$A = [Windows.Automation.AutomationElement]; $T = [Windows.Automation.TreeScope]
$root = Split-Path -Parent $PSScriptRoot
$pidFile = Join-Path $PSScriptRoot 'quntur.pid'
function Get-Win {
  $p = [int](Get-Content $pidFile)
  for ($i = 0; $i -lt 40; $i++) {
    $c = [Windows.Automation.PropertyCondition]::new($A::ProcessIdProperty, $p)
    $w = $A::RootElement.FindFirst($T::Children, $c)
    if ($w) { return $w }
    Start-Sleep -Milliseconds 500
  }
  throw 'window not found'
}
function Find-Id($w, $id) { $w.FindFirst($T::Descendants, [Windows.Automation.PropertyCondition]::new($A::AutomationIdProperty, $id)) }
function Show-State {
  $c = Get-Content "$root\config.json" -Raw | ConvertFrom-Json
  $names = @(Get-ScheduledTask -ErrorAction SilentlyContinue | Where-Object { $_.TaskName -match '^(quntur|Quntur|Guardian de Windows)' } | ForEach-Object { $_.TaskName })
  $lnk = @(Get-ChildItem "$env:ProgramData\Microsoft\Windows\Start Menu\Programs" -Filter '?untur.lnk' | ForEach-Object Name)
  "config.tray=$($c.tray) tasks=[$($names -join ', ')] lnk=[$($lnk -join ', ')]"
}
switch ($Step) {
  'open' {
    $p = Start-Process powershell.exe -ArgumentList @('-NoProfile', '-STA', '-ExecutionPolicy', 'Bypass', '-File', "`"$root\ui\ui.ps1`"") -PassThru
    Set-Content $pidFile $p.Id
    $w = Get-Win; "window: $($w.Current.Name)"
    # go to Settings: the navigation button with that name
    $btns = $w.FindAll($T::Descendants, [Windows.Automation.Condition]::TrueCondition) | Where-Object { $_.Current.Name -match '^(Settings|Configuraci)' -and $_.Current.ControlType.ProgrammaticName -match 'Button|RadioButton|ListItem' }
    $b = $btns | Select-Object -First 1
    "nav: $($b.Current.Name) [$($b.Current.ControlType.ProgrammaticName)]"
    $b.GetCurrentPattern([Windows.Automation.SelectionItemPattern]::Pattern).Select()
    Start-Sleep 1
    $tg = Find-Id $w 'TogTray'; "TogTray: $($tg.Current.Name) state=$($tg.GetCurrentPattern([Windows.Automation.TogglePattern]::Pattern).Current.ToggleState) enabled=$($tg.Current.IsEnabled)"
    Show-State
  }
  'toggle' {
    $w = Get-Win
    $tg = Find-Id $w $Tog
    for ($i = 0; $i -lt 30 -and -not $tg.Current.IsEnabled; $i++) { Start-Sleep -Milliseconds 500 }
    $tp = $tg.GetCurrentPattern([Windows.Automation.TogglePattern]::Pattern)
    "before=$($tp.Current.ToggleState)"; $tp.Toggle()
    Start-Sleep 1
    for ($i = 0; $i -lt 40 -and -not $tg.Current.IsEnabled; $i++) { Start-Sleep -Milliseconds 500 }
    "after=$($tp.Current.ToggleState) enabled=$($tg.Current.IsEnabled)"
    Show-State
    $err = Join-Path $env:TEMP 'quntur-ui-error.log'; if (Test-Path $err) { 'ui errors:'; Get-Content $err -Tail 3 }
  }
}


