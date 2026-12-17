function Rg($path, $name, $value, $default = $null, $kind = $null) {
  $h = @{ Type = 'Reg'; Path = $path; Name = $name; Value = $value; Default = $default }
  if ($kind) { $h.Kind = $kind }
  $h
}
function Svc($name, $start, $default) { @{ Type = 'Service'; Name = $name; Start = $start; Default = $default } }
function Tsk($path, $name) { @{ Type = 'Task'; Path = $path; Name = $name; State = 'Disabled' } }
$P = 'HKLM:\SOFTWARE\Policies\Microsoft'
$CU = 'HKCU:\Software\Microsoft\Windows\CurrentVersion'
$LM = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion'
$EA = "$CU\Explorer\Advanced"
$all = 'Seguro', 'Equilibrado', 'Agresivo'; $pEA = 'Equilibrado', 'Agresivo'; $ag = @('Agresivo')
function Tw($id, $cat, $risk, $src, $prof, $restart, $acts) { @{ Id = $id; Category = $cat; Risk = $risk; Source = $src; Profiles = @($prof); Restart = $restart; Actions = @($acts) } }
@{
  Icons = @{
    'privacidad.diagnostico-extra' = 0xE9D9; 'privacidad.errores-extra' = 0xE783; 'privacidad.pca' = 0xE7BA; 'privacidad.experimentacion' = 0xE9A0
    'privacidad.voz' = 0xE720; 'privacidad.entrada' = 0xE765; 'privacidad.idioma-web' = 0xE775; 'privacidad.recientes' = 0xE81C
    'privacidad.sincronizacion' = 0xE895; 'privacidad.ubicacion' = 0xE81D; 'privacidad.buscar-dispositivo' = 0xE707; 'privacidad.consentimiento-apps' = 0xE72E
    'privacidad.servicios-extra' = 0xE90F; 'ia.recall-usuario' = 0xE722; 'ia.paint' = 0xE790; 'ia.notepad' = 0xE70B
    'publicidad.spotlight' = 0xE7B5; 'publicidad.inicio-recomendado' = 0xE8FC; 'publicidad.avisos-sugeridos' = 0xE7E7; 'publicidad.telefono-inicio' = 0xE8EA
    'publicidad.lapiz' = 0xEDC6; 'edge.ia' = 0xE99A; 'edge.anuncios' = 0xE8EC; 'edge.telemetria' = 0xE9D9; 'edge.predeterminado' = 0xE774
  }
  Tweaks = @(
    Tw 'privacidad.diagnostico-extra' 'privacidad' 'Bajo' 'AtlasOS' $pEA 'Reboot' @(
      Rg "$LM\Diagnostics\DiagTrack\EventTranscriptKey" 'EnableEventTranscript' 0
      Rg "$LM\Diagnostics\DiagTrack\EventTranscriptKey" 'MiniTraceSlotEnabled' 0
      Rg 'HKLM:\SYSTEM\CurrentControlSet\Control\WMI\Autologger\Diagtrack-Listener' 'Start' 0 1
      Rg "$P\SQMClient\Windows" 'CEIPEnable' 0
      Rg "$P\AppV\CEIP" 'CEIPEnable' 0)
    Tw 'privacidad.errores-extra' 'privacidad' 'Bajo' 'Win11Debloat, AtlasOS' $pEA 'None' @(
      Rg "$P\Windows\Windows Error Reporting" 'DontShowUI' 1
      Rg "$P\Windows\Windows Error Reporting" 'LoggingDisabled' 1
      Rg "$P\Windows\Windows Error Reporting" 'DontSendAdditionalData' 1
      Rg 'HKCU:\Software\Policies\Microsoft\Windows\Windows Error Reporting' 'Disabled' 1
      Rg "$P\PCHealth\ErrorReporting" 'DoReport' 0
      Rg "$P\PCHealth\ErrorReporting" 'ShowUI' 0
      Svc 'WerSvc' 'Disabled' 'Manual'
      Svc 'wercplsupport' 'Disabled' 'Manual')
    Tw 'privacidad.pca' 'privacidad' 'Bajo' 'AtlasOS' $pEA 'None' @(
      Rg "$P\Windows\AppCompat" 'DisablePCA' 1
      Svc 'PcaSvc' 'Disabled' 'Manual'
      Tsk '\Microsoft\Windows\Application Experience\' 'PcaPatchDbTask')
    Tw 'privacidad.experimentacion' 'privacidad' 'Bajo' 'AtlasOS' $pEA 'None' @(
      Rg 'HKLM:\SOFTWARE\Microsoft\PolicyManager\default\System\AllowExperimentation' 'value' 0)
    Tw 'privacidad.voz' 'privacidad' 'Bajo' 'Win11Debloat, tiny11, AtlasOS' $all 'None' @(
      Rg 'HKCU:\Software\Microsoft\Speech_OneCore\Settings\OnlineSpeechPrivacy' 'HasAccepted' 0
      Rg "$P\Speech" 'AllowSpeechModelUpdate' 0)
    Tw 'privacidad.entrada' 'privacidad' 'Bajo' 'Win11Debloat, tiny11, AtlasOS' $all 'None' @(
      Rg 'HKCU:\Software\Microsoft\InputPersonalization' 'RestrictImplicitInkCollection' 1 0
      Rg 'HKCU:\Software\Microsoft\InputPersonalization' 'RestrictImplicitTextCollection' 1 0
      Rg 'HKCU:\Software\Microsoft\InputPersonalization\TrainedDataStore' 'HarvestContacts' 0 1
      Rg 'HKCU:\Software\Microsoft\Personalization\Settings' 'AcceptedPrivacyPolicy' 0
      Rg 'HKCU:\Software\Microsoft\Input\TIPC' 'Enabled' 0 1
      Rg 'HKCU:\Software\Microsoft\Input\Settings' 'InsightsEnabled' 0
      Rg "$P\Windows\HandwritingErrorReports" 'PreventHandwritingErrorReports' 1)
    Tw 'privacidad.idioma-web' 'privacidad' 'Bajo' 'Win11Debloat, AtlasOS' $all 'None' @(
      Rg 'HKCU:\Control Panel\International\User Profile' 'HttpAcceptLanguageOptOut' 1 0)
    Tw 'privacidad.recientes' 'privacidad' 'Medio' 'Win11Debloat, AtlasOS' $ag 'None' @(
      Rg $EA 'Start_TrackProgs' 0 1
      Rg $EA 'Start_TrackDocs' 0 1
      Rg "$CU\Explorer" 'ShowFrequent' 0 1
      Rg "$CU\Explorer" 'ShowRecent' 0 1)
    Tw 'privacidad.sincronizacion' 'privacidad' 'Medio' 'AtlasOS' $ag 'None' @(
      Rg "$P\Windows\SettingSync" 'DisableSettingSync' 2
      Rg "$P\Windows\SettingSync" 'DisableSettingSyncUserOverride' 1
      Rg "$P\Windows\SettingSync" 'DisableSyncOnPaidNetwork' 1
      Rg "$P\Windows\Messaging" 'AllowMessageSync' 0)
    Tw 'privacidad.ubicacion' 'privacidad' 'Medio' 'Win11Debloat, AtlasOS' $ag 'None' @(
      Rg "$P\Windows\LocationAndSensors" 'DisableLocation' 1
      Rg "$P\Windows\Windows Search" 'AllowSearchToUseLocation' 0)
    Tw 'privacidad.buscar-dispositivo' 'privacidad' 'Medio' 'Win11Debloat' $ag 'None' @(
      Rg "$P\FindMyDevice" 'AllowFindMyDevice' 0)
    Tw 'privacidad.consentimiento-apps' 'privacidad' 'Medio' 'AtlasOS' $ag 'None' @(
      Rg "$LM\CapabilityAccessManager\ConsentStore\appDiagnostics" 'Value' 'Deny' 'Allow' 'String'
      Rg "$LM\CapabilityAccessManager\ConsentStore\userAccountInformation" 'Value' 'Deny' 'Allow' 'String')
    Tw 'privacidad.servicios-extra' 'privacidad' 'Bajo' 'AtlasOS' $pEA 'None' @(
      Svc 'diagnosticshub.standardcollector.service' 'Disabled' 'Manual')
    Tw 'ia.recall-usuario' 'ia' 'Bajo' 'Win11Debloat, AtlasOS' $all 'None' @(
      Rg 'HKCU:\Software\Policies\Microsoft\Windows\WindowsAI' 'DisableAIDataAnalysis' 1
      Rg 'HKCU:\Software\Policies\Microsoft\Windows\WindowsAI' 'DisableClickToDo' 1
      Rg "$P\Windows\WindowsAI" 'TurnOffSavingSnapshots' 1)
    Tw 'ia.paint' 'ia' 'Bajo' 'Win11Debloat' $pEA 'None' @(
      Rg "$LM\Policies\Paint" 'DisableCocreator' 1
      Rg "$LM\Policies\Paint" 'DisableGenerativeFill' 1
      Rg "$LM\Policies\Paint" 'DisableImageCreator' 1
      Rg "$LM\Policies\Paint" 'DisableGenerativeErase' 1
      Rg "$LM\Policies\Paint" 'DisableRemoveBackground' 1)
    Tw 'ia.notepad' 'ia' 'Bajo' 'Win11Debloat' $pEA 'None' @(
      Rg 'HKLM:\SOFTWARE\Policies\WindowsNotepad' 'DisableAIFeatures' 1)
    Tw 'publicidad.spotlight' 'publicidad' 'Bajo' 'Win11Debloat, AtlasOS' $all 'None' @(
      Rg 'HKCU:\Software\Policies\Microsoft\Windows\CloudContent' 'DisableWindowsSpotlightFeatures' 1
      Rg 'HKCU:\Software\Policies\Microsoft\Windows\CloudContent' 'DisableWindowsSpotlightWindowsWelcomeExperience' 1
      Rg 'HKCU:\Software\Policies\Microsoft\Windows\CloudContent' 'DisableWindowsSpotlightOnActionCenter' 1
      Rg 'HKCU:\Software\Policies\Microsoft\Windows\CloudContent' 'DisableWindowsSpotlightOnSettings' 1
      Rg 'HKCU:\Software\Policies\Microsoft\Windows\CloudContent' 'DisableThirdPartySuggestions' 1
      Rg 'HKCU:\Software\Policies\Microsoft\Windows\CloudContent' 'DisableSpotlightCollectionOnDesktop' 1)
    Tw 'publicidad.inicio-recomendado' 'publicidad' 'Medio' 'Win11Debloat, AtlasOS' $ag 'None' @(
      Rg 'HKCU:\Software\Policies\Microsoft\Windows\Explorer' 'HideRecommendedSection' 1
      Rg "$P\Windows\Explorer" 'HideRecommendedPersonalizedSites' 1
      Rg "$P\Windows\Explorer" 'HideRecentlyAddedApps' 1)
    Tw 'publicidad.avisos-sugeridos' 'publicidad' 'Bajo' 'Win11Debloat, AtlasOS' $all 'None' @(
      Rg "$CU\Notifications\Settings\Windows.SystemToast.Suggested" 'Enabled' 0 1
      Rg "$CU\Mobility" 'OptedIn' 0 1
      Rg "$CU\SystemSettings\AccountNotifications" 'EnableAccountNotifications' 0 1
      Rg $EA 'Start_AccountNotifications' 0 1)
    Tw 'publicidad.telefono-inicio' 'publicidad' 'Bajo' 'Win11Debloat' $pEA 'None' @(
      Rg "$CU\Start\Companions\Microsoft.YourPhone_8wekyb3d8bbwe" 'IsEnabled' 0 1)
    Tw 'publicidad.lapiz' 'publicidad' 'Bajo' 'AtlasOS' $pEA 'None' @(
      Rg "$CU\PenWorkspace" 'PenWorkspaceAppSuggestionsEnabled' 0 1)
    Tw 'edge.ia' 'edge' 'Bajo' 'Win11Debloat, tiny11' $all 'None' @(
      foreach ($n in 'CopilotCDPPageContext', 'CopilotPageContext', 'HubsSidebarEnabled', 'Microsoft365CopilotChatIconEnabled', 'EdgeHistoryAISearchEnabled', 'ComposeInlineEnabled', 'NewTabPageBingChatEnabled', 'BuiltInAIAPIsEnabled', 'ShareBrowsingHistoryWithCopilotSearchAllowed') { Rg "$P\Edge" $n 0 })
    Tw 'edge.anuncios' 'edge' 'Bajo' 'Win11Debloat' $all 'None' @(
      foreach ($n in 'NewTabPageContentEnabled', 'EdgeShoppingAssistantEnabled', 'ShowRecommendationsEnabled', 'ShowMicrosoftRewards', 'SpotlightExperiencesAndRecommendationsEnabled', 'ShowAcrobatSubscriptionButton') { Rg "$P\Edge" $n 0 })
    Tw 'edge.telemetria' 'edge' 'Bajo' 'Win11Debloat' $all 'None' @(
      Rg "$P\Edge" 'PersonalizationReportingEnabled' 0
      Rg "$P\Edge" 'DiagnosticData' 0
      Rg "$P\Edge" 'UserFeedbackAllowed' 0
      Rg "$P\Edge" 'HideFirstRunExperience' 1)
    Tw 'edge.predeterminado' 'edge' 'Bajo' 'Win11Debloat' $pEA 'None' @(
      Rg "$P\Edge" 'DefaultBrowserSettingEnabled' 0
      Rg "$P\Edge" 'DefaultBrowserSettingsCampaignEnabled' 0)
  )
}
