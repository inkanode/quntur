function Rg($path, $name, $value, $default = $null, $kind = $null) {
  $h = @{ Type = 'Reg'; Path = $path; Name = $name; Value = $value; Default = $default }
  if ($kind) { $h.Kind = $kind }
  $h
}
function Svc($name, $default) { @{ Type = 'Service'; Name = $name; Start = 'Disabled'; Default = $default } }
function Ax($name, $store = $null) { @{ Type = 'Appx'; Name = $name; State = 'Absent'; StoreId = $store } }
function Cu($handler) { @{ Type = 'Custom'; Handler = $handler } }
$P = 'HKLM:\SOFTWARE\Policies\Microsoft'
$CU = 'HKCU:\Software\Microsoft\Windows\CurrentVersion'
$pEA = 'Equilibrado', 'Agresivo'; $ag = @('Agresivo'); $none = @()
# Cortana (Microsoft.549981C3F5F10) is already in apps.extra: not repeated.
# Microsoft.Edge.GameAssist is not in msstore (winget, 2026-12-17): Reversible = $false and no profile.
function Tw($id, $cat, $risk, $src, $prof, $restart, $acts, $rev = $true) { @{ Id = $id; Category = $cat; Risk = $risk; Source = $src; Profiles = @($prof); Restart = $restart; Actions = @($acts); Reversible = $rev } }
@{
  Icons = @{
    'apps.servicios-sin-uso' = 0xE713; 'apps.fax' = 0xE749; 'edge.game-assist' = 0xE7FC; 'privacidad.portapapeles' = 0xE77F
    'hardware.hibernacion' = 0xE708; 'interfaz.explorer-inicio' = 0xE80F; 'interfaz.inicio-nube' = 0xE753
    'interfaz.unidades-duplicadas' = 0xE88E; 'interfaz.mouse-precision' = 0xE962; 'interfaz.sticky-keys' = 0xE765
  }
  Tweaks = @(
    Tw 'apps.servicios-sin-uso' 'apps' 'Bajo' 'AtlasOS, Quntur' $pEA 'None' @(
      Svc 'MapsBroker' 'Automatic'; Svc 'RetailDemo' 'Manual'; Svc 'WMPNetworkSvc' 'Manual')
    Tw 'apps.fax' 'apps' 'Medio' 'Quntur' $ag 'None' @(
      Svc 'Fax' 'Manual')
    Tw 'edge.game-assist' 'edge' 'Bajo' 'AtlasOS' $none 'None' @(
      Ax 'Microsoft.Edge.GameAssist') $false
    Tw 'privacidad.portapapeles' 'privacidad' 'Bajo' 'AtlasOS' $pEA 'None' @(
      Rg "$P\Windows\System" 'AllowCrossDeviceClipboard' 0)
    Tw 'hardware.hibernacion' 'hardware' 'Medio' 'AtlasOS' $none 'None' @(
      Cu 'Hibernate')
    Tw 'interfaz.explorer-inicio' 'interfaz' 'Bajo' 'Win11Debloat' $none 'Explorer' @(
      Rg 'HKCU:\Software\Classes\CLSID\{f874310e-b6b7-47dc-bc84-b9e6b38f5903}' 'System.IsPinnedToNameSpaceTree' 0)
    Tw 'interfaz.inicio-nube' 'interfaz' 'Bajo' 'AtlasOS' $none 'Explorer' @(
      Rg "$CU\Explorer" 'ShowCloudFilesInQuickAccess' 0 1)
    Tw 'interfaz.unidades-duplicadas' 'interfaz' 'Bajo' 'Win11Debloat' $none 'Explorer' @(
      Cu 'DupDrives')
    Tw 'interfaz.mouse-precision' 'interfaz' 'Bajo' 'Win11Debloat' $none 'Reboot' @(
      Rg 'HKCU:\Control Panel\Mouse' 'MouseSpeed' '0' '1' 'String'
      Rg 'HKCU:\Control Panel\Mouse' 'MouseThreshold1' '0' '6' 'String'
      Rg 'HKCU:\Control Panel\Mouse' 'MouseThreshold2' '0' '10' 'String')
    Tw 'interfaz.sticky-keys' 'interfaz' 'Bajo' 'Win11Debloat' $none 'Reboot' @(
      Rg 'HKCU:\Control Panel\Accessibility\StickyKeys' 'Flags' '506' '510' 'String')
  )
}
