function Ax($name, $store = $null) { @{ Type = 'Appx'; Name = $name; State = 'Absent'; StoreId = $store } }
$none = @()
# Store IDs verified with winget msstore (2026-12-17). HEVC is left out: the manufacturer's free version is not in msstore and the other one is paid.
# Paint 3D and PicsArt are not in msstore: Reversible = $false and no profile.
function Tw($id, $cat, $risk, $src, $prof, $restart, $acts, $rev = $true) { @{ Id = $id; Category = $cat; Risk = $risk; Source = $src; Profiles = @($prof); Restart = $restart; Actions = @($acts); Reversible = $rev } }
@{
  Icons = @{ 'apps.basicas' = 0xE8A9; 'apps.codecs' = 0xE8B2; 'apps.paint3d' = 0xE790; 'apps.patrocinadas-extra' = 0xE7BF }
  Tweaks = @(
    Tw 'apps.basicas' 'apps' 'Medio' 'Win11Debloat, Velotic' $none 'None' @(
      Ax 'Microsoft.Windows.Photos' '9WZDNCRFJBH4'; Ax 'Microsoft.WindowsCalculator' '9WZDNCRFHVN5'; Ax 'Microsoft.Paint' '9PCFS5B6T72H'
      Ax 'Microsoft.WindowsNotepad' '9MSMLRH6LZF3'; Ax 'Microsoft.WindowsTerminal' '9N0DX20HK701')
    Tw 'apps.codecs' 'apps' 'Medio' 'Velotic' $none 'None' @(
      Ax 'Microsoft.HEIFImageExtension' '9PMMSR1CGPWG'; Ax 'Microsoft.AV1VideoExtension' '9MVZQVXJBQ9V'; Ax 'Microsoft.VP9VideoExtensions' '9N4D0MSMP0PT'
      Ax 'Microsoft.MPEG2VideoExtension' '9N95Q1ZZPMH4'; Ax 'Microsoft.WebpImageExtension' '9PG2DK419DRG'; Ax 'Microsoft.RawImageExtension' '9NCTDW2W1BH8'
      Ax 'Microsoft.WebMediaExtensions' '9N5TDP8VCMHS')
    Tw 'apps.paint3d' 'apps' 'Bajo' 'Win11Debloat, Velotic' $none 'None' @(
      Ax 'Microsoft.MSPaint') $false
    Tw 'apps.patrocinadas-extra' 'apps' 'Bajo' 'Win11Debloat' $none 'None' @(
      Ax 'AdobeSystemsIncorporated.AdobePhotoshopExpress' '9WZDNCRFJ27N'; Ax 'PicsArt-PhotoStudio') $false
  )
}
