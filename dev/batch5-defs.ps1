function Rg($path, $name, $value, $default = $null, $kind = $null) {
  $h = @{ Type = 'Reg'; Path = $path; Name = $name; Value = $value; Default = $default }
  if ($kind) { $h.Kind = $kind }
  $h
}
function Rs($path, $name, $value, $default = $null) { Rg $path $name $value $default 'String' }
function Svc($name, $default) { @{ Type = 'Service'; Name = $name; Start = 'Disabled'; Default = $default } }
function Tsk($path, $name) { @{ Type = 'Task'; Path = $path; Name = $name; State = 'Disabled' } }
function Ax($name, $store = $null) { @{ Type = 'Appx'; Name = $name; State = 'Absent'; StoreId = $store } }
function Cu($handler) { @{ Type = 'Custom'; Handler = $handler } }
function Tw($id, $cat, $risk, $src, $prof, $restart, $acts, $rev = $true) { @{ Id = $id; Category = $cat; Risk = $risk; Source = $src; Profiles = @($prof); Restart = $restart; Actions = @($acts); Reversible = $rev } }
$P = 'HKLM:\SOFTWARE\Policies\Microsoft'
$PU = 'HKCU:\Software\Policies\Microsoft'
$CU = 'HKCU:\Software\Microsoft\Windows\CurrentVersion'
$LM = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion'
$EA = "$CU\Explorer\Advanced"
$CCS = 'HKLM:\SYSTEM\CurrentControlSet'
$E = "$P\Edge"
$CS = "$LM\CapabilityAccessManager\ConsentStore"
$all = 'Seguro', 'Equilibrado', 'Agresivo'; $pEA = 'Equilibrado', 'Agresivo'; $ag = @('Agresivo'); $none = @()
# Batch 5: from dev/gap-report.md (7 sources) plus tinyOS ideas (svchost grouping, CompactOS).
# Left out on purpose:
# - SharedAccess (breaks Mobile Hotspot), File History maintenance task (backups), DisableSensors (auto-rotate, light sensor).
# - RotatingLockScreenEnabled (it is the Spotlight wallpaper itself, not an ad), MMTaskbarMode (not about grouping).
# - Library, file system, radios and Bluetooth consent stores (break Photos, media apps and quick settings).
# - SdbinstMergeDbTask (Access denied even as admin: it aborted the apply run).
# - DcpSvc, Wi-Fi Sense, MTCUVC classic volume (not on Windows 11), DisableGetStarted and SbEnable (unverified).
# All Store IDs below verified with winget -s msstore on 2026-12-17.
@{
  Categories = @(
    @{ Id = 'navegadores'; Name = 'Otros navegadores'; Icon = 0xE909 }
    @{ Id = 'sistema'; Name = 'Sistema'; Icon = 0xE770 }
  )
  Icons = @{
    'privacidad.telemetria-cv' = 0xE9D9; 'privacidad.ubicacion-acceso' = 0xE707; 'privacidad.apps-segundo-plano' = 0xE71D
    'privacidad.mfu' = 0xE81C; 'privacidad.sincronizacion-extra' = 0xE895; 'privacidad.experiencias-compartidas' = 0xE8C8
    'privacidad.consejos-en-linea' = 0xE946; 'privacidad.mrt-informes' = 0xEA18; 'privacidad.compat-motor' = 0xE713
    'privacidad.licencia-ticket' = 0xE8D7; 'privacidad.dev-telemetria' = 0xE943; 'privacidad.insider' = 0xE7BA
    'privacidad.oobe' = 0xE73E; 'privacidad.explorer-web' = 0xE838; 'privacidad.asistencia-remota' = 0xE716
    'privacidad.tareas-ceip-extra' = 0xE9D9; 'privacidad.tareas-office' = 0xE8A7; 'privacidad.servicios-diag' = 0xE9D9
    'privacidad.errores-microsoft' = 0xE7BA; 'privacidad.portapapeles-historial' = 0xE77F; 'privacidad.voz-activacion' = 0xE720
    'privacidad.ubicacion-politicas' = 0xE707; 'privacidad.recientes-al-salir' = 0xE81C; 'privacidad.medios-metadatos' = 0xE8B2
    'privacidad.consentimiento-capacidades' = 0xE77B; 'privacidad.tareas-familia' = 0xE716; 'privacidad.ceip-sqm-ruta' = 0xE9D9
    'busqueda.bing-extra' = 0xE721; 'busqueda.nube' = 0xE753; 'busqueda.destacados' = 0xE721; 'busqueda.historial' = 0xE81C
    'busqueda.cortana' = 0xE720; 'busqueda.remoto' = 0xE774
    'ia.copilot-barra' = 0xE99A; 'ia.consentimiento-ia' = 0xE99A
    'publicidad.contenido-suscrito' = 0xE789; 'publicidad.inicio-recomendado-hklm' = 0xE80F; 'publicidad.notificaciones-off' = 0xE7ED
    'publicidad.centro-notificaciones' = 0xE7ED; 'publicidad.spotlight-equipo' = 0xE91B; 'publicidad.bloqueo-sugerencias' = 0xE72E
    'publicidad.experiencias-personalizadas' = 0xE789; 'publicidad.id-equipo' = 0xE8D7; 'publicidad.cdp-promo' = 0xE7BF
    'publicidad.widgets-politica' = 0xE7C4; 'publicidad.widgets-boton' = 0xE7C4
    'apps.recortes' = 0xE8C8; 'apps.groupme' = 0xE716; 'apps.promo-terceros' = 0xE7BF; 'apps.oem' = 0xE74C
    'edge.errores-cartera' = 0xE774; 'edge.telemetria-extra' = 0xE9D9; 'edge.barra-lateral-extra' = 0xE774; 'edge.colecciones-insider' = 0xE8F1
    'edge.pagina-nueva-extra' = 0xE80F; 'edge.ia-extra' = 0xE99A; 'edge.busqueda-bing' = 0xE721
    'xbox.barra-nexus' = 0xE7FC; 'xbox.pantalla-completa' = 0xE7F4; 'xbox.tareas-guardado' = 0xE753
    'hardware.hibernar-menu' = 0xE7E8; 'hardware.standby-moderno' = 0xE708; 'hardware.nvidia-telemetria' = 0xE9D9
    'hardware.indexado' = 0xE721; 'hardware.superfetch' = 0xE950; 'hardware.sensores' = 0xE706; 'hardware.archivos-sin-conexion' = 0xE8B7
    'interfaz.tema-oscuro' = 0xE790; 'interfaz.snap-layouts' = 0xE7C4; 'interfaz.menu-rapido' = 0xE713; 'interfaz.imprimir-pantalla' = 0xE91B
    'interfaz.retardo-inicio' = 0xE7E8; 'interfaz.ajustes-inicio' = 0xE713; 'interfaz.barra-agrupar' = 0xE7C4; 'interfaz.inicio-lista' = 0xE71D
    'interfaz.animaciones' = 0xE771; 'interfaz.autoplay' = 0xE8B2; 'interfaz.casillas' = 0xE73E; 'interfaz.nombre-acceso-directo' = 0xE8E5
    'interfaz.teclas-accesibilidad' = 0xE765; 'interfaz.teclado-tactil' = 0xE765; 'interfaz.explorer-vinculos' = 0xE838
    'interfaz.nav-onedrive' = 0xE753; 'interfaz.bloqueo-camara' = 0xE72E; 'interfaz.alt-tab' = 0xE7C4; 'interfaz.inicio-sin-todas-apps' = 0xE71D
    'interfaz.ultimo-activo' = 0xE7C4; 'interfaz.letras-unidad' = 0xE8B7
    'sistema.rutas-largas' = 0xE8B7; 'sistema.storage-sense' = 0xE74D; 'sistema.bsod-detallado' = 0xE7BA; 'sistema.logon-detallado' = 0xE946
    'sistema.cierre-rapido' = 0xE7E8; 'sistema.reloj-utc' = 0xE787; 'sistema.reinicio-sesion' = 0xE72E; 'sistema.rsop' = 0xE713
    'sistema.winsat' = 0xE9D9; 'sistema.svchost-agrupar' = 0xE770; 'sistema.compactos' = 0xE8B7
    'navegadores.brave' = 0xE909; 'navegadores.chrome-ia' = 0xE99A
  }
  Tweaks = @(
    # ---------- privacidad ----------
    Tw 'privacidad.telemetria-cv' 'privacidad' 'Bajo' 'Sophia Script, Win11Debloat, Optimizer, privacy.sexy, winutil' $all 'None' @(
      Rg "$LM\Policies\DataCollection" 'AllowTelemetry' 0; Rg "$LM\Policies\DataCollection" 'MaxTelemetryAllowed' 0
      Rg "$LM\Policies\DataCollection" 'DoNotShowFeedbackNotifications' 1)
    Tw 'privacidad.ubicacion-acceso' 'privacidad' 'Medio' 'AtlasOS, Sophia Script, winutil, Optimizer, privacy.sexy' $ag 'None' @(
      Rs "$CS\location" 'Value' 'Deny' 'Allow'; Rs "$CU\CapabilityAccessManager\ConsentStore\location" 'Value' 'Deny' 'Allow'
      Rg 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Sensor\Overrides\{BFA794E4-F964-4FDB-90F6-51056BFE4B44}' 'SensorPermissionState' 0 1
      Rg "$CCS\Services\lfsvc\Service\Configuration" 'Status' 0 1; Svc 'lfsvc' 'Manual')
    Tw 'privacidad.apps-segundo-plano' 'privacidad' 'Medio' 'AtlasOS, privacy.sexy, winutil' $ag 'None' @(
      Rg "$CU\BackgroundAccessApplications" 'GlobalUserDisabled' 1; Rg "$CU\Search" 'BackgroundAppGlobalToggle' 0)
    Tw 'privacidad.mfu' 'privacidad' 'Medio' 'AtlasOS, Sophia Script, privacy.sexy' $ag 'Explorer' @(
      Rg "$LM\Policies\Explorer" 'NoStartMenuMFUprogramsList' 1; Rg "$P\Windows\Explorer" 'ShowOrHideMostUsedApps' 2
      Rg "$CU\Start" 'ShowFrequentList' 0 1; Rg "$CU\Start" 'ShowRecentList' 0 1
      Rg "$PU\Windows\EdgeUI" 'DisableMFUTracking' 1; Rg "$PU\Windows\EdgeUI" 'DisableRecentApps' 1; Rg "$PU\Windows\EdgeUI" 'TurnOffBackstack' 1)
    Tw 'privacidad.sincronizacion-extra' 'privacidad' 'Medio' 'AtlasOS, Optimizer, privacy.sexy' $ag 'None' @(
      foreach ($n in 'Windows', 'Application', 'Credentials', 'AppSync', 'DesktopTheme', 'Personalization', 'StartLayout', 'WebBrowser') {
        Rg "$P\Windows\SettingSync" "Disable$($n)SettingSync" 2; Rg "$P\Windows\SettingSync" "Disable$($n)SettingSyncUserOverride" 1 }
      Rg "$P\Windows\SettingSync" 'SyncPolicy' 5; Rg "$CU\SettingSync" 'SyncPolicy' 5)
    Tw 'privacidad.experiencias-compartidas' 'privacidad' 'Bajo' 'AtlasOS, Optimizer, privacy.sexy' $pEA 'None' @(
      Rg "$CU\CDP" 'NearShareChannelUserAuthzPolicy' 0; Rg "$CU\CDP" 'CdpSessionUserAuthzPolicy' 0; Rg "$CU\CDP" 'RomeSdkChannelUserAuthzPolicy' 0
      Rg "$P\Windows\System" 'EnableCdp' 0; Rg "$CU\Mobility" 'CrossDeviceEnabled' 0
      Rg "$CU\CrossDeviceResume\Configuration" 'IsResumeAllowed' 0; Rg "$CU\CrossDeviceResume\Configuration" 'IsOneDriveResumeAllowed' 0)
    Tw 'privacidad.consejos-en-linea' 'privacidad' 'Bajo' 'AtlasOS, Optimizer, privacy.sexy' $pEA 'None' @(
      Rg "$LM\Policies\Explorer" 'AllowOnlineTips' 0; Rg "$P\Windows\System" 'AllowOnlineTips' 0)
    Tw 'privacidad.mrt-informes' 'privacidad' 'Bajo' 'AtlasOS, Optimizer, privacy.sexy' $pEA 'None' @(
      Rg "$P\MRT" 'DontReportInfectionInformation' 1)
    Tw 'privacidad.compat-motor' 'privacidad' 'Medio' 'AtlasOS, Optimizer, privacy.sexy' $none 'Reboot' @(
      Rg "$P\Windows\AppCompat" 'DisableEngine' 1; Rg "$P\Windows\AppCompat" 'DisablePropPage' 1)
    Tw 'privacidad.licencia-ticket' 'privacidad' 'Medio' 'AtlasOS, Optimizer, privacy.sexy' $none 'None' @(
      Rg 'HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\CurrentVersion\Software Protection Platform' 'NoGenTicket' 1)
    Tw 'privacidad.dev-telemetria' 'privacidad' 'Bajo' 'AtlasOS, Optimizer, privacy.sexy' $pEA 'None' @(
      Rg 'HKCU:\Software\Microsoft\VisualStudio\Telemetry' 'TurnOffSwitch' 1
      foreach ($v in '14.0', '15.0', '16.0') { Rg "HKLM:\SOFTWARE\Microsoft\VSCommon\$v\SQM" 'OptIn' 0 }
      Rg "$P\VisualStudio\SQM" 'OptIn' 0
      Rg "$P\VisualStudio\Feedback" 'DisableEmailInput' 1; Rg "$P\VisualStudio\Feedback" 'DisableFeedbackDialog' 1; Rg "$P\VisualStudio\Feedback" 'DisableScreenshotCapture' 1
      Rs "$CCS\Control\Session Manager\Environment" 'DOTNET_CLI_TELEMETRY_OPTOUT' '1')
    Tw 'privacidad.insider' 'privacidad' 'Bajo' 'AtlasOS, Optimizer, privacy.sexy' $pEA 'None' @(
      Rg 'HKLM:\SOFTWARE\Microsoft\WindowsSelfHost\UI\Visibility' 'HideInsiderPage' 1; Svc 'wisvc' 'Manual')
    Tw 'privacidad.oobe' 'privacidad' 'Bajo' 'AtlasOS, tiny11, privacy.sexy' $pEA 'None' @(
      Rg "$P\Windows\OOBE" 'DisablePrivacyExperience' 1; Rg "$LM\OOBE" 'DisableVoice' 1)
    Tw 'privacidad.explorer-web' 'privacidad' 'Bajo' 'AtlasOS, Optimizer, privacy.sexy, Sophia Script' $pEA 'Explorer' @(
      foreach ($n in 'NoInternetOpenWith', 'NoOnlinePrintsWizard', 'NoPublishingWizard', 'NoWebServices') { Rg "$LM\Policies\Explorer" $n 1 }
      Rg "$CU\Policies\Explorer" 'NoInternetOpenWith' 1; Rg "$PU\Windows\Explorer" 'NoUseStoreOpenWith' 1)
    Tw 'privacidad.asistencia-remota' 'privacidad' 'Bajo' 'AtlasOS, Optimizer, privacy.sexy' $pEA 'None' @(
      Rg "$CCS\Control\Remote Assistance" 'fAllowToGetHelp' 0 1; Rg "$CCS\Control\Remote Assistance" 'fAllowFullControl' 0 1)
    Tw 'privacidad.tareas-ceip-extra' 'privacidad' 'Bajo' 'Optimizer, privacy.sexy' $pEA 'None' @(
      Tsk '\Microsoft\Windows\Application Experience\' 'AitAgent'
      Tsk '\Microsoft\Windows\Customer Experience Improvement Program\' 'BthSQM'; Tsk '\Microsoft\Windows\Customer Experience Improvement Program\' 'KernelCeipTask'
      Tsk '\Microsoft\Windows\Customer Experience Improvement Program\' 'Uploader'
      Tsk '\Microsoft\Windows\Device Information\' 'Device'; Tsk '\Microsoft\Windows\Device Information\' 'Device User'
      Tsk '\Microsoft\Windows\DiskDiagnostic\' 'Microsoft-Windows-DiskDiagnosticResolver'; Tsk '\Microsoft\Windows\PI\' 'Sqm-Tasks'
      Tsk '\Microsoft\Windows\DiskFootprint\' 'Diagnostics'; Tsk '\Microsoft\Windows\NetTrace\' 'GatherNetworkInfo')
    Tw 'privacidad.tareas-office' 'privacidad' 'Bajo' 'Optimizer, privacy.sexy' $pEA 'None' @(
      foreach ($n in 'OfficeTelemetryAgentFallBack', 'OfficeTelemetryAgentFallBack2016', 'OfficeTelemetryAgentLogOn', 'OfficeTelemetryAgentLogOn2016') { Tsk '\Microsoft\Office\' $n })
    Tw 'privacidad.servicios-diag' 'privacidad' 'Medio' 'Optimizer, privacy.sexy' $ag 'None' @(
      Svc 'diagsvc' 'Manual')
    Tw 'privacidad.errores-microsoft' 'privacidad' 'Bajo' 'Optimizer, privacy.sexy' $pEA 'None' @(
      foreach ($n in 'Disabled', 'DontSendAdditionalData', 'LoggingDisabled') { Rg 'HKLM:\SOFTWARE\Microsoft\Windows\Windows Error Reporting' $n 1 })
    Tw 'privacidad.portapapeles-historial' 'privacidad' 'Medio' 'Optimizer, privacy.sexy' $none 'None' @(
      Rg "$P\Windows\System" 'AllowClipboardHistory' 0; Rg 'HKCU:\Software\Microsoft\Clipboard' 'EnableClipboardHistory' 0 1
      Rg 'HKCU:\Software\Microsoft\Clipboard' 'CloudClipboardAutomaticUpload' 0)
    Tw 'privacidad.voz-activacion' 'privacidad' 'Bajo' 'Optimizer, privacy.sexy' $pEA 'None' @(
      foreach ($n in 'VoiceActivationOn', 'VoiceActivationEnableAboveLockscreen', 'ModelDownloadAllowed') { Rg 'HKCU:\Software\Microsoft\Speech_OneCore\Preferences' $n 0 }
      Rg 'HKCU:\Software\Microsoft\Speech_OneCore\Settings\VoiceActivation\UserPreferenceForAllApps' 'AgentActivationEnabled' 0
      Rg 'HKCU:\Software\Microsoft\Speech_OneCore\Settings\VoiceActivation\UserPreferenceForAllApps' 'AgentActivationOnLockScreenEnabled' 0
      Rg 'HKLM:\SOFTWARE\Microsoft\Speech_OneCore\Preferences' 'VoiceActivationDefaultOn' 0
      Rg "$P\Windows\AppPrivacy" 'LetAppsActivateWithVoice' 2)
    Tw 'privacidad.ubicacion-politicas' 'privacidad' 'Medio' 'Optimizer, privacy.sexy' $ag 'None' @(
      Rg "$P\Windows\LocationAndSensors" 'DisableLocationScripting' 1; Rg "$P\Windows\LocationAndSensors" 'DisableWindowsLocationProvider' 1)
    Tw 'privacidad.recientes-al-salir' 'privacidad' 'Medio' 'AtlasOS, privacy.sexy' $ag 'None' @(
      Rg "$LM\Policies\Explorer" 'ClearRecentDocsOnExit' 1; Rg "$CU\Policies\Explorer" 'ClearRecentDocsOnExit' 1
      Rg "$LM\Policies\Explorer" 'NoInstrumentation' 1)
    Tw 'privacidad.medios-metadatos' 'privacidad' 'Bajo' 'AtlasOS, privacy.sexy' $pEA 'None' @(
      Rg 'HKCU:\Software\Microsoft\MediaPlayer\Preferences' 'UsageTracking' 0
      foreach ($n in 'PreventCDDVDMetadataRetrieval', 'PreventMusicFileMetadataRetrieval', 'PreventRadioPresetsRetrieval') { Rg "$PU\WindowsMediaPlayer" $n 1 }
      Rg "$P\WMDRM" 'DisableOnline' 1)
    Tw 'privacidad.consentimiento-capacidades' 'privacidad' 'Medio' 'privacy.sexy' $ag 'None' @(
      foreach ($n in 'activity', 'contacts', 'appointments', 'phoneCallHistory', 'phoneCall', 'chat', 'email', 'userDataTasks', 'userNotificationListener') { Rs "$CS\$n" 'Value' 'Deny' 'Allow' })
    Tw 'privacidad.tareas-familia' 'privacidad' 'Medio' 'Optimizer' $none 'None' @(
      foreach ($n in 'FamilySafetyMonitor', 'FamilySafetyRefresh', 'FamilySafetyUpload') { Tsk '\Microsoft\Windows\Shell\' $n })
    Tw 'privacidad.ceip-sqm-ruta' 'privacidad' 'Bajo' 'privacy.sexy' $pEA 'None' @(
      Rg 'HKLM:\SOFTWARE\Microsoft\SQMClient\Windows' 'CEIPEnable' 0)
    Tw 'busqueda.bing-extra' 'privacidad' 'Bajo' 'AtlasOS, Optimizer, privacy.sexy, winutil' $all 'Explorer' @(
      Rg "$CU\Search" 'BingSearchEnabled' 0 1; Rg "$P\Windows\Explorer" 'DisableSearchBoxSuggestions' 1)
    Tw 'busqueda.nube' 'privacidad' 'Bajo' 'AtlasOS, Optimizer, privacy.sexy, tiny11' $all 'None' @(
      Rg "$P\Windows\Windows Search" 'AllowCloudSearch' 0; Rg "$P\Windows\Windows Search" 'EnableDynamicContentInWSB' 0
      Rg "$CU\SearchSettings" 'IsAADCloudSearchEnabled' 0; Rg "$CU\SearchSettings" 'IsMSACloudSearchEnabled' 0)
    Tw 'busqueda.destacados' 'privacidad' 'Bajo' 'AtlasOS, Sophia Script, privacy.sexy' $all 'Explorer' @(
      Rg "$CU\SearchSettings" 'IsDynamicSearchBoxEnabled' 0 1)
    Tw 'busqueda.historial' 'privacidad' 'Bajo' 'AtlasOS, Optimizer, privacy.sexy' $pEA 'None' @(
      Rg "$CU\SearchSettings" 'IsDeviceSearchHistoryEnabled' 0 1; Rg "$CU\Search" 'DeviceHistoryEnabled' 0 1; Rg "$CU\Search" 'HistoryViewEnabled' 0 1
      Rg "$P\Windows\Explorer" 'DisableSearchHistory' 1)
    Tw 'busqueda.cortana' 'privacidad' 'Bajo' 'Win11Debloat, Optimizer, privacy.sexy' $pEA 'None' @(
      Rg "$CU\Search" 'CortanaConsent' 0; Rg "$CU\Search" 'CanCortanaBeEnabled' 0; Rg "$CU\Search" 'CortanaEnabled' 0
      Rg "$LM\Search" 'CortanaEnabled' 0; Rg "$LM\Search" 'CortanaInAmbientMode' 0
      Rg "$P\Windows\Windows Search" 'CortanaConsent' 0; Rg "$P\Windows\Windows Search" 'AllowCortanaAboveLock' 0)
    Tw 'busqueda.remoto' 'privacidad' 'Bajo' 'privacy.sexy' $pEA 'None' @(
      Rg "$P\Windows\Windows Search" 'PreventRemoteQueries' 1; Rg "$P\Windows\Windows Search" 'ConnectedSearchPrivacy' 3)
    # ---------- ia ----------
    Tw 'ia.copilot-barra' 'ia' 'Bajo' 'AtlasOS, Win11Debloat, Optimizer, privacy.sexy, tiny11' $all 'Explorer' @(
      Rg $EA 'ShowCopilotButton' 0 1; Rg $EA 'ShowCopilotNudges' 0; Rg $EA 'CopilotPWAPin' 0; Rg "$CU\Explorer\Taskband\AuxilliaryPins" 'CopilotPWAPin' 0
      Rg $EA 'TaskbarCompanion' 0; Rg $EA 'RecallPin' 0; Rg "$P\Windows\CloudContent" 'DisableCopilotPinScreen' 1
      Rg "$CU\Notifications\Settings" 'AutoOpenCopilotLargeScreens' 0)
    Tw 'ia.consentimiento-ia' 'ia' 'Bajo' 'AtlasOS' $pEA 'None' @(
      Rs "$CS\generativeAI" 'Value' 'Deny' 'Allow'; Rg "$P\Windows\WindowsAI" 'DisableSettingsAgent' 1)
    # ---------- publicidad ----------
    Tw 'publicidad.contenido-suscrito' 'publicidad' 'Bajo' 'AtlasOS, Optimizer, tiny11' $all 'None' @(
      Rg "$CU\ContentDeliveryManager" 'SubscribedContentEnabled' 0 1)
    Tw 'publicidad.inicio-recomendado-hklm' 'publicidad' 'Medio' 'AtlasOS, Win11Debloat, winutil' $ag 'Explorer' @(
      Rg "$P\Windows\Explorer" 'HideRecommendedSection' 1
      Rg 'HKLM:\SOFTWARE\Microsoft\PolicyManager\current\device\Start' 'HideRecommendedSection' 1
      Rg 'HKLM:\SOFTWARE\Microsoft\PolicyManager\current\device\Education' 'IsEducationEnvironment' 1 0)
    Tw 'publicidad.notificaciones-off' 'publicidad' 'Medio' 'Win11Debloat, Optimizer, winutil' $none 'None' @(
      Rg "$CU\PushNotifications" 'ToastEnabled' 0 1)
    Tw 'publicidad.centro-notificaciones' 'publicidad' 'Medio' 'Optimizer, winutil' $none 'Reboot' @(
      Rg "$PU\Windows\Explorer" 'DisableNotificationCenter' 1)
    Tw 'publicidad.spotlight-equipo' 'publicidad' 'Bajo' 'AtlasOS, privacy.sexy' $all 'None' @(
      foreach ($n in 'DisableThirdPartySuggestions', 'DisableWindowsSpotlightFeatures', 'DisableWindowsSpotlightOnActionCenter', 'DisableWindowsSpotlightOnSettings', 'DisableWindowsSpotlightWindowsWelcomeExperience') { Rg "$P\Windows\CloudContent" $n 1 })
    Tw 'publicidad.bloqueo-sugerencias' 'publicidad' 'Bajo' 'AtlasOS, privacy.sexy' $pEA 'None' @(
      Rg "$P\Windows\Personalization" 'LockScreenOverlaysDisabled' 1; Rg "$P\Windows\System" 'DisableLockScreenAppNotifications' 1)
    Tw 'publicidad.experiencias-personalizadas' 'publicidad' 'Bajo' 'AtlasOS, tiny11' $all 'None' @(
      Rg "$PU\Windows\CloudContent" 'DisableTailoredExperiencesWithDiagnosticData' 1)
    Tw 'publicidad.id-equipo' 'publicidad' 'Bajo' 'AtlasOS, Optimizer' $all 'None' @(
      Rg "$LM\AdvertisingInfo" 'Enabled' 0)
    Tw 'publicidad.cdp-promo' 'publicidad' 'Bajo' 'Win11Debloat' $all 'None' @(
      Rg "$CU\CDP" 'EnablePromotionalAppsForShare' 0 1)
    Tw 'publicidad.widgets-boton' 'publicidad' 'Bajo' 'Sophia Script, Optimizer, privacy.sexy' $all 'Explorer' @(
      Rg $EA 'TaskbarDa' 0 1)
    Tw 'publicidad.widgets-politica' 'publicidad' 'Bajo' 'AtlasOS' $pEA 'None' @(
      Rg "$P\Dsh" 'DisableWidgetsBoard' 1; Rg "$P\Dsh" 'DisableWidgetsOnLockScreen' 1)
    # ---------- apps ----------
    Tw 'apps.recortes' 'apps' 'Medio' 'Win11Debloat, privacy.sexy, winutil' $none 'None' @(
      Ax 'Microsoft.ScreenSketch' '9MZ95KL8MR0L')
    Tw 'apps.groupme' 'apps' 'Bajo' 'privacy.sexy' $pEA 'None' @(
      Ax 'Microsoft.GroupMe10' '9NBLGGH5Z4F2')
    Tw 'apps.promo-terceros' 'apps' 'Bajo' 'Win11Debloat' $pEA 'None' @(
      Ax '*DrawboardPDF*' '9WZDNCRFHWQT'; Ax '*PhototasticCollage*' '9WZDNCRCWFTB')
    Tw 'apps.oem' 'apps' 'Medio' 'Win11Debloat' $none 'None' @(
      Ax 'DellInc.DellDigitalDelivery' '9PPRLNT023WC'; Ax 'E046963F.LenovoCompanion' '9WZDNCRFJ4MV'
      Ax 'SAMSUNGELECTRONICSCoLtd.SamsungNotes' '9NBLGGH43VHV'; Ax 'SAMSUNGELECTRONICSCO.LTD.PCGallery' '9NBLGGH4N9R9'
      Ax 'SAMSUNGELECTRONICSCO.LTD.SmartThingsWindows' '9N3ZBH5V7HX6')
    # ---------- edge ----------
    Tw 'edge.errores-cartera' 'edge' 'Bajo' 'Win11Debloat, winutil, privacy.sexy' $all 'None' @(
      Rg $E 'AlternateErrorPagesEnabled' 0; Rg $E 'WalletDonationEnabled' 0)
    Tw 'edge.telemetria-extra' 'edge' 'Bajo' 'Optimizer, privacy.sexy, winutil' $all 'None' @(
      foreach ($n in 'MetricsReportingEnabled', 'Edge3PSerpTelemetryEnabled', 'SendSiteInfoToImproveServices', 'ExperimentationAndConfigurationServiceControl', 'EdgeAssetDeliveryServiceEnabled') { Rg $E $n 0 }
      Rg $E 'ConfigureDoNotTrack' 1)
    Tw 'edge.barra-lateral-extra' 'edge' 'Bajo' 'Optimizer, winutil, privacy.sexy' $pEA 'None' @(
      foreach ($n in 'WebWidgetAllowed', 'WebWidgetIsEnabledOnStartup', 'StandaloneHubsSidebarEnabled', 'SearchbarAllowed', 'SearchbarIsEnabledOnStartup', 'EdgeFollowEnabled', 'AllowGamesMenu', 'InAppSupportEnabled') { Rg $E $n 0 })
    Tw 'edge.colecciones-insider' 'edge' 'Bajo' 'winutil, privacy.sexy' $pEA 'None' @(
      Rg $E 'EdgeCollectionsEnabled' 0; Rg $E 'MicrosoftEdgeInsiderPromotionEnabled' 0)
    Tw 'edge.pagina-nueva-extra' 'edge' 'Bajo' 'Win11Debloat, privacy.sexy' $pEA 'None' @(
      foreach ($n in 'EdgeDiscoverEnabled', 'NewTabPageQuickLinksEnabled', 'SignInCtaOnNtpEnabled', 'PromotionalTabsEnabled') { Rg $E $n 0 }
      Rg $E 'NewTabPageAllowedBackgroundTypes' 1; Rg $E 'NewTabPageHideDefaultTopSites' 1)
    Tw 'edge.ia-extra' 'edge' 'Bajo' 'Win11Debloat' $all 'None' @(
      Rg $E 'AIGenThemesEnabled' 0; Rg $E 'EdgeEntraCopilotPageContext' 0; Rg $E 'GenAILocalFoundationalModelSettings' 1; Rg $E 'TabServicesEnabled' 0)
    Tw 'edge.busqueda-bing' 'edge' 'Medio' 'privacy.sexy' $ag 'None' @(
      foreach ($n in 'SearchSuggestEnabled', 'AddressBarMicrosoftSearchInBingProviderEnabled', 'RelatedMatchesCloudServiceEnabled', 'ResolveNavigationErrorsUseWebService', 'EdgeEnhanceImagesEnabled') { Rg $E $n 0 })
    # ---------- xbox ----------
    Tw 'xbox.barra-nexus' 'xbox' 'Bajo' 'AtlasOS, Win11Debloat, Optimizer' $pEA 'None' @(
      Rg 'HKCU:\Software\Microsoft\GameBar' 'UseNexusForGameBarEnabled' 0 1)
    Tw 'xbox.pantalla-completa' 'xbox' 'Medio' 'AtlasOS, Optimizer' $none 'None' @(
      Rg 'HKCU:\System\GameConfigStore' 'GameDVR_FSEBehaviorMode' 2; Rg 'HKCU:\System\GameConfigStore' 'GameDVR_DSEBehavior' 2
      Rg 'HKCU:\System\GameConfigStore' 'GameDVR_HonorUserFSEBehaviorMode' 1 0; Rg 'HKCU:\System\GameConfigStore' 'GameDVR_DXGIHonorFSEWindowsCompatible' 1 0
      Rg 'HKCU:\System\GameConfigStore' 'GameDVR_EFSEFeatureFlags' 0
      Rg "$CU\GameDVR" 'AudioCaptureEnabled' 0 1; Rg "$CU\GameDVR" 'CursorCaptureEnabled' 0 1)
    Tw 'xbox.tareas-guardado' 'xbox' 'Bajo' 'Optimizer' $none 'None' @(
      Tsk '\Microsoft\XblGameSave\' 'XblGameSaveTask'; Tsk '\Microsoft\XblGameSave\' 'XblGameSaveTaskLogon')
    # ---------- hardware ----------
    Tw 'hardware.hibernar-menu' 'hardware' 'Bajo' 'AtlasOS, winutil' $none 'None' @(
      Rg "$LM\Explorer\FlyoutMenuSettings" 'ShowHibernateOption' 0 1)
    Tw 'hardware.standby-moderno' 'hardware' 'Medio' 'Optimizer, winutil' $none 'Reboot' @(
      Rg "$CCS\Control\Power" 'PlatformAoAcOverride' 0)
    Tw 'hardware.nvidia-telemetria' 'hardware' 'Bajo' 'Optimizer, privacy.sexy' $pEA 'None' @(
      Svc 'NvTelemetryContainer' 'Automatic'
      foreach ($n in 'NvTmMon', 'NvTmRep', 'NvTmRepOnLogon') { Tsk '\' "$($n)_{B2FE1952-0186-46C3-BAEC-A80AA35AC5B8}" })
    Tw 'hardware.indexado' 'hardware' 'Medio' 'Optimizer, winutil' $none 'None' @(
      Svc 'WSearch' 'Automatic')
    Tw 'hardware.superfetch' 'hardware' 'Medio' 'Optimizer' $none 'None' @(
      Svc 'SysMain' 'Automatic')
    Tw 'hardware.sensores' 'hardware' 'Medio' 'Optimizer' $none 'None' @(
      Svc 'SensorService' 'Manual'; Svc 'SensrSvc' 'Manual')
    Tw 'hardware.archivos-sin-conexion' 'hardware' 'Bajo' 'winutil' $none 'None' @(
      Svc 'CscService' 'Manual')
    # ---------- interfaz (personal taste: no profile) ----------
    Tw 'interfaz.tema-oscuro' 'interfaz' 'Bajo' 'Sophia Script, Win11Debloat, Optimizer, winutil' $none 'None' @(
      Rg "$CU\Themes\Personalize" 'AppsUseLightTheme' 0 1; Rg "$CU\Themes\Personalize" 'SystemUsesLightTheme' 0 1)
    Tw 'interfaz.snap-layouts' 'interfaz' 'Bajo' 'AtlasOS, Win11Debloat, Optimizer' $none 'Explorer' @(
      Rg $EA 'EnableSnapAssistFlyout' 0 1; Rg $EA 'EnableSnapBar' 0 1)
    Tw 'interfaz.menu-rapido' 'interfaz' 'Bajo' 'AtlasOS, Optimizer, winutil' $none 'Reboot' @(
      Rs 'HKCU:\Control Panel\Desktop' 'MenuShowDelay' '0' '400')
    Tw 'interfaz.imprimir-pantalla' 'interfaz' 'Bajo' 'AtlasOS, Sophia Script, privacy.sexy' $none 'Reboot' @(
      Rg 'HKCU:\Control Panel\Keyboard' 'PrintScreenKeyForSnippingEnabled' 0 1)
    Tw 'interfaz.retardo-inicio' 'interfaz' 'Bajo' 'AtlasOS, Win11Debloat' $none 'None' @(
      Rg "$CU\Explorer\Serialize" 'StartupDelayInMSec' 0; Rg "$CU\Explorer\Serialize" 'WaitForIdleState' 0)
    Tw 'interfaz.ajustes-inicio' 'interfaz' 'Bajo' 'Win11Debloat, winutil' $none 'None' @(
      Rs "$LM\Policies\Explorer" 'SettingsPageVisibility' 'hide:home')
    Tw 'interfaz.barra-agrupar' 'interfaz' 'Bajo' 'Sophia Script, Win11Debloat' $none 'Explorer' @(
      Rg $EA 'TaskbarGlomLevel' 2 0; Rg $EA 'MMTaskbarGlomLevel' 2 0)
    Tw 'interfaz.inicio-lista' 'interfaz' 'Bajo' 'Sophia Script, Win11Debloat' $none 'Explorer' @(
      Rg "$CU\Start" 'AllAppsViewMode' 2)
    Tw 'interfaz.animaciones' 'interfaz' 'Bajo' 'AtlasOS, winutil' $none 'Reboot' @(
      Rs 'HKCU:\Control Panel\Desktop\WindowMetrics' 'MinAnimate' '0' '1'; Rg $EA 'TaskbarAnimations' 0 1
      Rg 'HKCU:\Software\Microsoft\Windows\DWM' 'EnableAeroPeek' 0 1)
    Tw 'interfaz.autoplay' 'interfaz' 'Bajo' 'AtlasOS, Sophia Script' $none 'None' @(
      Rg "$CU\Explorer\AutoplayHandlers" 'DisableAutoplay' 1 0)
    Tw 'interfaz.casillas' 'interfaz' 'Bajo' 'AtlasOS, Sophia Script' $none 'Explorer' @(
      Rg $EA 'AutoCheckSelect' 0 1)
    Tw 'interfaz.nombre-acceso-directo' 'interfaz' 'Bajo' 'AtlasOS, Sophia Script' $none 'Explorer' @(
      Rs "$CU\Explorer\NamingTemplates" 'ShortcutNameTemplate' '%s.lnk')
    Tw 'interfaz.teclas-accesibilidad' 'interfaz' 'Bajo' 'AtlasOS, Optimizer' $none 'None' @(
      Rs 'HKCU:\Control Panel\Accessibility\Keyboard Response' 'Flags' '122' '126'; Rs 'HKCU:\Control Panel\Accessibility\ToggleKeys' 'Flags' '58' '62')
    Tw 'interfaz.teclado-tactil' 'interfaz' 'Bajo' 'AtlasOS, Optimizer' $none 'None' @(
      foreach ($n in 'EnableAutocorrection', 'EnableDoubleTapSpace', 'EnablePredictionSpaceInsertion', 'EnableSpellchecking', 'EnableTextPrediction') { Rg 'HKCU:\Software\Microsoft\TabletTip\1.7' $n 0 1 })
    Tw 'interfaz.explorer-vinculos' 'interfaz' 'Bajo' 'AtlasOS, Optimizer' $none 'Explorer' @(
      foreach ($n in 'NoLowDiskSpaceChecks', 'NoResolveSearch', 'NoResolveTrack', 'LinkResolveIgnoreLinkInfo') { Rg "$CU\Policies\Explorer" $n 1 })
    Tw 'interfaz.nav-onedrive' 'interfaz' 'Bajo' 'Win11Debloat, privacy.sexy' $none 'Explorer' @(
      Rg 'HKCU:\Software\Classes\CLSID\{018D5C66-4533-4307-9B53-224DE2ED1FE6}' 'System.IsPinnedToNameSpaceTree' 0)
    Tw 'interfaz.bloqueo-camara' 'interfaz' 'Bajo' 'AtlasOS, privacy.sexy' $none 'None' @(
      Rg "$P\Windows\Personalization" 'NoLockScreenCamera' 1)
    Tw 'interfaz.alt-tab' 'interfaz' 'Bajo' 'AtlasOS, Win11Debloat' $none 'None' @(
      Rg $EA 'MultiTaskingAltTabFilter' 3)
    Tw 'interfaz.inicio-sin-todas-apps' 'interfaz' 'Medio' 'Win11Debloat' $none 'Explorer' @(
      Rg "$CU\Policies\Explorer" 'NoStartMenuMorePrograms' 1)
    Tw 'interfaz.ultimo-activo' 'interfaz' 'Bajo' 'Win11Debloat' $none 'Explorer' @(
      Rg $EA 'LastActiveClick' 1)
    Tw 'interfaz.letras-unidad' 'interfaz' 'Bajo' 'Win11Debloat' $none 'Explorer' @(
      Rg "$CU\Explorer" 'ShowDriveLettersFirst' 2 0)
    # ---------- sistema (new category, no profile) ----------
    Tw 'sistema.rutas-largas' 'sistema' 'Bajo' 'AtlasOS, Sophia Script, Optimizer, winutil' $none 'Reboot' @(
      Rg "$CCS\Control\FileSystem" 'LongPathsEnabled' 1 0)
    Tw 'sistema.storage-sense' 'sistema' 'Medio' 'Sophia Script, Win11Debloat, winutil' $none 'None' @(
      Rg "$CU\StorageSense\Parameters\StoragePolicy" '01' 0 1)
    Tw 'sistema.bsod-detallado' 'sistema' 'Bajo' 'AtlasOS, Sophia Script, winutil' $none 'Reboot' @(
      Rg "$CCS\Control\CrashControl" 'DisplayParameters' 1 0; Rg "$CCS\Control\CrashControl" 'DisableEmoticon' 1 0
      Rg "$CCS\Control\CrashControl" 'AutoReboot' 0 1)
    Tw 'sistema.logon-detallado' 'sistema' 'Bajo' 'AtlasOS, Optimizer, winutil' $none 'None' @(
      Rg "$LM\Policies\System" 'VerboseStatus' 1)
    Tw 'sistema.cierre-rapido' 'sistema' 'Alto' 'AtlasOS, Optimizer' $none 'Reboot' @(
      Rs 'HKCU:\Control Panel\Desktop' 'AutoEndTasks' '1' '0'; Rs 'HKCU:\Control Panel\Desktop' 'HungAppTimeout' '2000' '5000'
      Rs 'HKCU:\Control Panel\Desktop' 'WaitToKillAppTimeout' '2000' '20000')
    Tw 'sistema.reloj-utc' 'sistema' 'Medio' 'Optimizer, winutil' $none 'Reboot' @(
      Rg "$CCS\Control\TimeZoneInformation" 'RealTimeIsUniversal' 1)
    Tw 'sistema.reinicio-sesion' 'sistema' 'Bajo' 'AtlasOS, Optimizer' $none 'None' @(
      Rg "$LM\Policies\System" 'DisableAutomaticRestartSignOn' 1)
    Tw 'sistema.rsop' 'sistema' 'Bajo' 'AtlasOS, Optimizer' $none 'None' @(
      Rg "$P\Windows\System" 'RSoPLogging' 0)
    Tw 'sistema.winsat' 'sistema' 'Bajo' 'Optimizer' $none 'None' @(
      Tsk '\Microsoft\Windows\Maintenance\' 'WinSAT')
    # tinyOS idea: a threshold above any installed RAM groups svchost services in fewer processes. 3670016 KB is the Windows default.
    Tw 'sistema.svchost-agrupar' 'sistema' 'Medio' 'tinyOS, AtlasOS' $none 'Reboot' @(
      Rg "$CCS\Control" 'SvcHostSplitThresholdInKB' 2147483647 3670016)
    # tinyOS idea: compact /compactos:always, undone with compact /compactos:never.
    Tw 'sistema.compactos' 'sistema' 'Medio' 'tinyOS, Velotic' $none 'None' @(
      Cu 'CompactOS')
    # ---------- navegadores (third-party browser policies, no profile) ----------
    Tw 'navegadores.brave' 'navegadores' 'Bajo' 'Win11Debloat, winutil' $none 'None' @(
      Rg 'HKLM:\SOFTWARE\Policies\BraveSoftware\Brave' 'BraveAIChatEnabled' 0
      foreach ($n in 'BraveNewsDisabled', 'BraveRewardsDisabled', 'BraveTalkDisabled', 'BraveVPNDisabled', 'BraveWalletDisabled') { Rg 'HKLM:\SOFTWARE\Policies\BraveSoftware\Brave' $n 1 })
    Tw 'navegadores.chrome-ia' 'navegadores' 'Bajo' 'Win11Debloat' $none 'None' @(
      foreach ($n in 'AIModeSettings', 'ChromeSuggestionsSettings', 'GeminiSettings', 'GenAILocalFoundationalModelSettings', 'SearchContentSharingSettings', 'SmartTabSharingSettings') { Rg 'HKLM:\SOFTWARE\Policies\Google\Chrome' $n 1 }
      foreach ($n in 'AutofillPredictionSettings', 'CreateThemesSettings', 'DevToolsGenAiSettings', 'FindAndFillWithGeminiSettings', 'HelpMeWriteSettings', 'HistorySearchSettings', 'TabCompareSettings') { Rg 'HKLM:\SOFTWARE\Policies\Google\Chrome' $n 2 })
  )
}
