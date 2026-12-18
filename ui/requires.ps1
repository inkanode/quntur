# Read-only app and component dependencies, shared by the engine and the UI.
$EdgeExe = 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe'
function Test-EdgePresent { Test-Path -LiteralPath $EdgeExe -PathType Leaf }
function Get-OneDriveExe {
  $paths = @("$env:LOCALAPPDATA\Microsoft\OneDrive\OneDrive.exe", "$env:ProgramFiles\Microsoft OneDrive\OneDrive.exe")
  if (${env:ProgramFiles(x86)}) { $paths += "${env:ProgramFiles(x86)}\Microsoft OneDrive\OneDrive.exe" }
  $paths | Where-Object { Test-Path -LiteralPath $_ -PathType Leaf }
}
function Test-OneDrivePresent { [bool](Get-OneDriveExe) }

function Test-BrowserPresent([string]$relativePath) {
  foreach ($base in $env:ProgramFiles, ${env:ProgramFiles(x86)}, $env:LOCALAPPDATA) {
    if ($base -and (Test-Path -LiteralPath (Join-Path $base $relativePath) -PathType Leaf)) { return $true }
  }
  $false
}
function Test-BravePresent { Test-BrowserPresent 'BraveSoftware\Brave-Browser\Application\brave.exe' }
function Test-ChromePresent { Test-BrowserPresent 'Google\Chrome\Application\chrome.exe' }
function Test-IsAdmin { ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator) }
# -AllUsers returns nothing without elevation, so only use it as administrator.
function Test-AppxPresent([string]$name) {
  if (Test-IsAdmin) { [bool](Get-AppxPackage -AllUsers -Name $name -ErrorAction SilentlyContinue) } # admin: all users
  else { [bool](Get-AppxPackage -Name $name -ErrorAction SilentlyContinue) }
}
function Test-PaintPresent { Test-AppxPresent 'Microsoft.Paint' }
function Test-NotepadPresent { Test-AppxPresent 'Microsoft.WindowsNotepad' }
function Test-GameBarPresent { [bool](Get-AppxPackage -Name 'Microsoft.XboxGamingOverlay' -ErrorAction SilentlyContinue) }
function Test-WidgetsPresent { [bool](Get-AppxPackage -Name 'MicrosoftWindows.Client.WebExperience' -ErrorAction SilentlyContinue) }
# Some components have no standalone app. Detect the services or tasks the tweak configures.
function Test-RequirementActionsPresent($t) {
  foreach ($a in $t.Actions) {
    if ($a.Type -eq 'Service' -and (Get-Service -Name $a.Name -ErrorAction SilentlyContinue)) { return $true }
    if ($a.Type -eq 'Task' -and (Get-ScheduledTask -TaskPath $a.Path -TaskName $a.Name -ErrorAction SilentlyContinue)) { return $true }
  }
  $false
}

$RequirementDefs = @{
  Edge = @{ App = 'Microsoft Edge'; Remover = 'edge.quitar'; Detect = 'Test-EdgePresent' }
  OneDrive = @{ App = 'OneDrive'; Remover = 'apps.onedrive'; Detect = 'Test-OneDrivePresent' }
  Brave = @{ App = 'Brave'; Detect = 'Test-BravePresent' }
  Chrome = @{ App = 'Google Chrome'; Detect = 'Test-ChromePresent' }
  Paint = @{ App = 'Paint'; Remover = 'apps.basicas'; Package = 'Microsoft.Paint'; Detect = 'Test-PaintPresent' }
  Notepad = @{ App = 'Notepad'; Remover = 'apps.basicas'; Package = 'Microsoft.WindowsNotepad'; Detect = 'Test-NotepadPresent' }
  GameBar = @{ App = 'Game Bar'; Remover = 'xbox.app'; Package = 'Microsoft.XboxGamingOverlay'; Detect = 'Test-GameBarPresent' }
  Widgets = @{ App = 'Widgets'; Remover = 'publicidad.widgets'; Detect = 'Test-WidgetsPresent' }
  OfficeTelemetry = @{ App = 'Office Telemetry Agent'; Detect = 'Test-RequirementActionsPresent' }
  NvidiaTelemetry = @{ App = 'NVIDIA Telemetry'; Detect = 'Test-RequirementActionsPresent' }
  XboxGameSave = @{ App = 'Xbox Game Save'; Detect = 'Test-RequirementActionsPresent' }
}
$script:ReqCache = @{}
function Get-UnmetRequirement($t, $ids, $keep) {
  $r = [string]$t.Requires
  if (-not $r) { return }
  $d = $RequirementDefs[$r]
  if (-not $d) { throw "Unknown requirement: $r" }
  if (-not $script:ReqCache.ContainsKey($r)) {
    $script:ReqCache[$r] = try { [bool](& $d.Detect $t) } catch { $false }
  }
  $key = if (-not $script:ReqCache[$r]) { 'note.requires' }
  elseif ($d.Remover -and $ids -contains $d.Remover -and (-not $d.Package -or $keep -cnotcontains $d.Package)) { 'note.requires.removal' }
  if ($key) { @{ Id = $r; Key = $key; App = $d.App } }
}
