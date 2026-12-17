function Rg($path, $name, $value, $default = $null, $kind = $null) {
  $h = @{ Type = 'Reg'; Path = $path; Name = $name; Value = $value; Default = $default }
  if ($kind) { $h.Kind = $kind }
  $h
}
function Tsk($path, $name) { @{ Type = 'Task'; Path = $path; Name = $name; State = 'Disabled' } }
function Ax($name, $store = $null) { @{ Type = 'Appx'; Name = $name; State = 'Absent'; StoreId = $store } }
$P = 'HKLM:\SOFTWARE\Policies\Microsoft'
$CU = 'HKCU:\Software\Microsoft\Windows\CurrentVersion'
$EA = "$CU\Explorer\Advanced"
$all = 'Seguro', 'Equilibrado', 'Agresivo'; $pEA = 'Equilibrado', 'Agresivo'; $ag = @('Agresivo'); $none = @()
# StoreId only if winget msstore found it (verified 2026-12-17). An app without a StoreId: Reversible = $false and no profile.
function Tw($id, $cat, $risk, $src, $prof, $restart, $acts, $rev = $true) { @{ Id = $id; Category = $cat; Risk = $risk; Source = $src; Profiles = @($prof); Restart = $restart; Actions = @($acts); Reversible = $rev } }
@{
  Categories = @(@{ Id = 'interfaz'; Name = 'Interfaz'; Icon = 0xE771 })
  Icons = @{
    'apps.3d-realidad' = 0xF158; 'apps.bing-extra' = 0xE721; 'apps.skype-mensajes' = 0xE8BD; 'apps.notas-office-extra' = 0xE70B
    'apps.utilidades-extra' = 0xE722; 'apps.pcmanager-familia' = 0xE716; 'apps.windows365-rdp' = 0xE8AF; 'apps.patrocinadas' = 0xE7BF
    'apps.teams-bloqueo' = 0xE72E; 'xbox.dvr' = 0xE714; 'xbox.barra-avisos' = 0xE7E7; 'xbox.apps-extra' = 0xE7FC
    'hardware.inicio-rapido' = 0xE7E8; 'hardware.wpbt' = 0xE950; 'hardware.metadatos' = 0xE772; 'hardware.sleepstudy' = 0xE83F
    'interfaz.chat' = 0xE8F2; 'interfaz.barra-botones' = 0xE721; 'interfaz.barra-izquierda' = 0xE76B; 'interfaz.finalizar-tarea' = 0xE711
    'interfaz.explorer-vista' = 0xE8B7; 'interfaz.ventanas' = 0xE737; 'interfaz.transparencia' = 0xE790; 'interfaz.navegacion-explorer' = 0xE91B
    'interfaz.explorer-detalles' = 0xE8FD; 'interfaz.pantalla-bloqueo' = 0xE72E; 'interfaz.menu-clasico' = 0xE700
  }
  Tweaks = @(
    Tw 'apps.3d-realidad' 'apps' 'Bajo' 'Win11Debloat, tiny11' $none 'None' @(
      Ax 'Microsoft.3DBuilder'; Ax 'Microsoft.Microsoft3DViewer'; Ax 'Microsoft.Print3D'; Ax 'Microsoft.MixedReality.Portal' '9NG1H8B3ZC7M') $false
    Tw 'apps.bing-extra' 'apps' 'Bajo' 'Win11Debloat' $none 'None' @(
      Ax 'Microsoft.BingFinance' '9WZDNCRFHV4V'; Ax 'Microsoft.BingFoodAndDrink'; Ax 'Microsoft.BingHealthAndFitness'; Ax 'Microsoft.BingSports'; Ax 'Microsoft.BingTranslator'; Ax 'Microsoft.BingTravel') $false
    Tw 'apps.skype-mensajes' 'apps' 'Bajo' 'Win11Debloat, tiny11' $none 'None' @(
      Ax 'Microsoft.SkypeApp'; Ax 'Microsoft.Messaging'; Ax 'Microsoft.OneConnect'; Ax 'Microsoft.Wallet') $false
    Tw 'apps.notas-office-extra' 'apps' 'Medio' 'Win11Debloat, tiny11' $none 'None' @(
      Ax 'Microsoft.MicrosoftStickyNotes' '9NBLGGH4QGHW'; Ax 'Microsoft.MicrosoftJournal' '9N318R854RHH'; Ax 'Microsoft.Office.OneNote'; Ax 'Microsoft.Office.Sway'; Ax 'Microsoft.MicrosoftPowerBIForWindows'; Ax 'Microsoft.OfficePushNotificationUtility') $false
    Tw 'apps.utilidades-extra' 'apps' 'Medio' 'Win11Debloat, tiny11' $ag 'None' @(
      Ax 'Microsoft.WindowsAlarms' '9WZDNCRFJ3PR'; Ax 'Microsoft.WindowsSoundRecorder' '9WZDNCRFHWKN'; Ax 'Microsoft.WindowsCamera' '9WZDNCRFJBBG')
    Tw 'apps.pcmanager-familia' 'apps' 'Bajo' 'Win11Debloat' $none 'None' @(
      Ax 'Microsoft.PCManager' '9PM860492SZD'; Ax 'MicrosoftCorporationII.MicrosoftFamily' '9PDJDJS743XF'; Ax 'Microsoft.NetworkSpeedTest') $false
    Tw 'apps.windows365-rdp' 'apps' 'Medio' 'Win11Debloat' $none 'None' @(
      Ax 'MicrosoftCorporationII.Windows365' '9N1F85V9T8BN'; Ax 'Microsoft.RemoteDesktop'; Ax 'Microsoft.Whiteboard') $false
    Tw 'apps.patrocinadas' 'apps' 'Bajo' 'Win11Debloat' $none 'None' @(
      foreach ($n in 'Amazon.com.Amazon', 'AmazonVideo.PrimeVideo', '*Netflix*', 'SpotifyAB.SpotifyMusic', '*TikTok*', '*Instagram*', '*Facebook*', '*LinkedInforWindows*', '*Disney*', '*CandyCrush*', '*BubbleWitch3Saga*', '*Duolingo-LearnLanguagesforFree*', '*Flipboard*') { Ax $n }) $false
    Tw 'apps.teams-bloqueo' 'apps' 'Bajo' 'tiny11' $pEA 'None' @(
      Rg "$P\Teams" 'DisableInstallation' 1)
    Tw 'xbox.dvr' 'xbox' 'Bajo' 'Win11Debloat, AtlasOS' $pEA 'None' @(
      Rg 'HKCU:\System\GameConfigStore' 'GameDVR_Enabled' 0 1
      Rg "$CU\GameDVR" 'AppCaptureEnabled' 0 1
      Rg "$P\Windows\GameDVR" 'AllowGameDVR' 0)
    Tw 'xbox.barra-avisos' 'xbox' 'Bajo' 'Win11Debloat, AtlasOS' $pEA 'None' @(
      Rg 'HKCU:\Software\Microsoft\GameBar' 'ShowStartupPanel' 0 1
      Rg 'HKCU:\Software\Microsoft\GameBar' 'GamePanelStartupTipIndex' 3)
    Tw 'xbox.apps-extra' 'xbox' 'Bajo' 'tiny11, Win11Debloat' $none 'None' @(
      Ax 'Microsoft.XboxApp'; Ax 'Microsoft.XboxGameOverlay') $false
    Tw 'hardware.inicio-rapido' 'hardware' 'Medio' 'Win11Debloat' $none 'None' @(
      Rg 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power' 'HiberbootEnabled' 0 1)
    Tw 'hardware.wpbt' 'hardware' 'Medio' 'Win11Debloat, AtlasOS' $ag 'Reboot' @(
      Rg 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager' 'DisableWpbtExecution' 1)
    Tw 'hardware.metadatos' 'hardware' 'Bajo' 'Win11Debloat' $pEA 'None' @(
      Rg "$P\Windows\Device Metadata" 'PreventDeviceMetadataFromNetwork' 1)
    Tw 'hardware.sleepstudy' 'hardware' 'Bajo' 'AtlasOS' $ag 'None' @(
      Tsk '\Microsoft\Windows\Power Efficiency Diagnostics\' 'AnalyzeSystem')
    Tw 'interfaz.chat' 'interfaz' 'Bajo' 'Win11Debloat, tiny11, AtlasOS' $all 'Explorer' @(
      Rg $EA 'TaskbarMn' 0 1
      Rg "$CU\Policies\Explorer" 'HideSCAMeetNow' 1
      Rg "$P\Windows\Windows Chat" 'ChatIcon' 3)
    Tw 'interfaz.barra-botones' 'interfaz' 'Bajo' 'Win11Debloat, AtlasOS' $none 'Explorer' @(
      Rg "$CU\Search" 'SearchboxTaskbarMode' 0 1
      Rg $EA 'ShowTaskViewButton' 0 1)
    Tw 'interfaz.barra-izquierda' 'interfaz' 'Bajo' 'Win11Debloat, AtlasOS' $none 'Explorer' @(
      Rg $EA 'TaskbarAl' 0 1)
    Tw 'interfaz.finalizar-tarea' 'interfaz' 'Bajo' 'Win11Debloat, AtlasOS' $none 'Explorer' @(
      Rg "$EA\TaskbarDeveloperSettings" 'TaskbarEndTask' 1)
    Tw 'interfaz.explorer-vista' 'interfaz' 'Bajo' 'Win11Debloat, AtlasOS' $none 'Explorer' @(
      Rg $EA 'HideFileExt' 0 1
      Rg $EA 'Hidden' 1 2
      Rg $EA 'LaunchTo' 1 2)
    Tw 'interfaz.ventanas' 'interfaz' 'Bajo' 'Win11Debloat, AtlasOS' $none 'None' @(
      Rg $EA 'SnapAssist' 0 1
      Rg $EA 'DisallowShaking' 1)
    Tw 'interfaz.transparencia' 'interfaz' 'Bajo' 'Win11Debloat' $none 'None' @(
      Rg "$CU\Themes\Personalize" 'EnableTransparency' 0 1)
    Tw 'interfaz.navegacion-explorer' 'interfaz' 'Bajo' 'Win11Debloat, AtlasOS' $none 'Explorer' @(
      Rg 'HKCU:\Software\Classes\CLSID\{e88865ea-0e1c-4e20-9aa6-edcd0212c87c}' 'System.IsPinnedToNameSpaceTree' 0)
    Tw 'interfaz.explorer-detalles' 'interfaz' 'Bajo' 'AtlasOS' $none 'Explorer' @(
      Rg $EA 'UseCompactMode' 1
      Rg "$CU\Explorer\OperationStatusManager" 'EnthusiastMode' 1)
    Tw 'interfaz.pantalla-bloqueo' 'interfaz' 'Bajo' 'Win11Debloat, AtlasOS' $none 'None' @(
      Rg "$P\Windows\Personalization" 'NoLockScreen' 1)
    Tw 'interfaz.menu-clasico' 'interfaz' 'Bajo' 'Win11Debloat, AtlasOS' $none 'Explorer' @(
      Rg 'HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32' '(Default)' '' $null 'String')
  )
}
