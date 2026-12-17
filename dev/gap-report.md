# Quntur gap report: what the 7 reference debloaters do that tweaks.psd1 does not

Generated 2026-12-17 by shallow-cloning the 7 repos (HEAD of each default branch) and grepping them locally. Compared against tweaks.psd1 (85 tweaks, 296 actions) by registry path + value name, service name, task name and package name (wildcard Appx names such as `*Netflix*` count as covered).

## How to read this

Sources (letters used in the Src column): **W** = Raphire/Win11Debloat, **A** = Atlas-OS/Atlas (current repo: PowerShell `Tweaks/*.psd1` and `Toggles/*.psd1` definitions), **T** = ntdevlabs/tiny11builder (current C# `PolicyCatalog.cs` / `CleanupCatalog.cs` plus `tiny11maker.ps1`), **U** = ChrisTitusTech/winutil (`config/tweaks.json`, `appx.json`), **S** = farag2/Sophia-Script (Windows 11 edition, `Sophia.psm1`), **O** = hellzerg/optimizer (`OptimizeHelper.cs`, `Utilities.cs`, `Resources/Scripts/*.bat`), **P** = undergroundwires/privacy.sexy (`windows.yaml`).

- **Src** = `N (letters)`: N of the 7 sources ship a switch for that exact value. Some sources only ship the enabling direction of a toggle (counted anyway); where the direction is not clear it is marked (?).
- Abbreviations as in catalog-spec.md: CV = `Software\Microsoft\Windows\CurrentVersion`, EA = `CV\Explorer\Advanced`, POL = `SOFTWARE\Policies\Microsoft` (HKCU: `Software\Policies\Microsoft`), CCS = `SYSTEM\CurrentControlSet`. Value types: D = DWORD, S = String. "delete" = remove the value. Profiles: S = Seguro, E = Equilibrado, A = Agresivo, "-" = manual opt-in only.
- Rows sorted by Src count (desc), then by Id. Rows are tweak-sized (several values per Id, like the existing catalog).
- (?) = not confirmed in the source code itself (value, default or direction unclear), verify before implementing.
- The registry code in several sources writes to the Default User hive too (`HKU\Default`, `HKLM\zNTUSER`): only the live HKCU/HKLM equivalent is listed.
- Appx rows only include packages whose Store ID was confirmed with `winget show --id <StoreId> -s msstore` (all IDs below returned "Found"). Appx candidates without a confirmed Store ID are irreversible and are listed in "Not includable".
- Two ids from dev/catalog-spec.md are still not in tweaks.psd1: `ia.copilot-barra` (re-listed below, it is the biggest gap: 5 of 7 sources) and `ia.apps` (Microsoft.Windows.AIHub: no Store ID found, so it should be dropped from the spec).

## privacidad

| Id | Name (es) | Actions | Restore | Risk | Src | Profiles |
|---|---|---|---|---|---|---|
| privacidad.telemetria-cv | Telemetria (rutas CurrentVersion) | HKLM\CV\Policies\DataCollection\AllowTelemetry=0:D, MaxTelemetryAllowed=0:D (?), DoNotShowFeedbackNotifications=1:D; HKCU\CV\Diagnostics\DiagTrack\ShowedToastAtLevel=1:D (?) | delete all (S writes AllowTelemetry=3 on its Default) | Bajo | 5 (S,W,O,P,U) | S/E/A |
| privacidad.ubicacion-acceso | Acceso de apps a la ubicacion | HKLM\CV\CapabilityAccessManager\ConsentStore\location\Value="Deny":S; HKCU\CV\CapabilityAccessManager\ConsentStore\location\Value="Deny":S; HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Sensor\Overrides\{BFA794E4-F964-4FDB-90F6-51056BFE4B44}\SensorPermissionState=0:D; HKLM\CCS\Services\lfsvc\Service\Configuration\Status=0:D; service lfsvc=Disabled | "Allow":S ("Allow":S); SensorPermissionState=1 (?); Status=1 (?); lfsvc=Manual | Medio | 5 (A,S,U,O,P) | A |
| privacidad.apps-segundo-plano | Apps en segundo plano | HKCU\CV\BackgroundAccessApplications\GlobalUserDisabled=1:D; HKCU\CV\Search\BackgroundAppGlobalToggle=0:D | delete | Medio | 3 (A,P,U) | A |
| privacidad.mfu | Sin apps frecuentes ni recientes (politicas) | HKLM\CV\Policies\Explorer\NoStartMenuMFUprogramsList=1:D; HKLM\POL\Windows\Explorer\ShowOrHideMostUsedApps=2:D; HKCU\CV\Start\ShowFrequentList=0:D, ShowRecentList=0:D; HKCU\POL\Windows\EdgeUI\DisableMFUTracking=1:D, DisableRecentApps=1:D, TurnOffBackstack=1:D | delete; Start lists=1 | Medio | 3 (A,S,P) | A |
| privacidad.sincronizacion-extra | Sincronizacion de ajustes (resto de politicas) | HKLM\POL\Windows\SettingSync\DisableWindowsSettingSync=2:D, DisableApplicationSettingSync=2:D, DisableCredentialsSettingSync=2:D, DisableAppSyncSettingSync=2:D, DisableDesktopThemeSettingSync=2:D, DisablePersonalizationSettingSync=2:D, DisableStartLayoutSettingSync=2:D, DisableWebBrowserSettingSync=2:D (each plus `...UserOverride`=1:D); HKLM\POL\Windows\SettingSync\SyncPolicy=5:D (P); HKCU\CV\SettingSync\SyncPolicy=5:D (A) | delete | Medio | 3 (A,O,P) | A |
| privacidad.experiencias-compartidas | Experiencias compartidas y reanudar en otro equipo | HKCU\CV\CDP\NearShareChannelUserAuthzPolicy=0:D, CdpSessionUserAuthzPolicy=0:D (? A writes 1), RomeSdkChannelUserAuthzPolicy=0:D; HKLM\POL\Windows\System\EnableCdp=0:D; HKCU\CV\Mobility\CrossDeviceEnabled=0:D; HKCU\CV\CrossDeviceResume\Configuration\IsResumeAllowed=0:D, IsOneDriveResumeAllowed=0:D | delete (CDP values 1) | Bajo | 3 (A,O,P) | E/A |
| privacidad.consejos-en-linea | Consejos en linea del Explorador | HKLM\CV\Policies\Explorer\AllowOnlineTips=0:D; HKLM\POL\Windows\System\AllowOnlineTips=0:D | delete | Bajo | 3 (A,O,P) | E/A |
| privacidad.mrt-informes | Informes de la herramienta de eliminacion de malware (solo el envio) | HKLM\POL\MRT\DontReportInfectionInformation=1:D | delete | Bajo | 3 (A,O,P) | E/A |
| privacidad.compat-motor | Motor de compatibilidad de aplicaciones | HKLM\POL\Windows\AppCompat\DisableEngine=1:D, DisablePropPage=1:D, SbEnable=0:D (?) | delete | Medio | 3 (A,O,P) | - |
| privacidad.licencia-ticket | Sin ticket de licencia genuina | HKLM\POL\Windows NT\CurrentVersion\Software Protection Platform\NoGenTicket=1:D | delete | Medio | 3 (A,O,P) | A |
| privacidad.dev-telemetria | Telemetria de Visual Studio y .NET | HKCU\Software\Microsoft\VisualStudio\Telemetry\TurnOffSwitch=1:D; HKLM\SOFTWARE\Microsoft\VSCommon\{14.0,15.0,16.0}\SQM\OptIn=0:D; HKLM\POL\VisualStudio\SQM\OptIn=0:D; HKLM\POL\VisualStudio\Feedback\DisableEmailInput=1:D, DisableFeedbackDialog=1:D, DisableScreenshotCapture=1:D; HKLM\CCS\Control\Session Manager\Environment\DOTNET_CLI_TELEMETRY_OPTOUT="1":S | delete | Bajo | 3 (A,O,P) | E/A |
| privacidad.insider | Sin pagina de Windows Insider | HKLM\SOFTWARE\Microsoft\WindowsSelfHost\UI\Visibility\HideInsiderPage=1:D; service wisvc=Disabled | delete; wisvc=Manual (?) | Bajo | 3 (A,O,P) | E/A |
| privacidad.oobe | Sin experiencia de privacidad ni voz del primer inicio | HKLM\POL\Windows\OOBE\DisablePrivacyExperience=1:D; HKLM\CV\OOBE\DisableVoice=1:D | delete | Bajo | 3 (A,T,P) | E/A |
| privacidad.explorer-web | Explorador sin servicios web | HKLM\CV\Policies\Explorer\NoInternetOpenWith=1:D, NoOnlinePrintsWizard=1:D, NoPublishingWizard=1:D, NoWebServices=1:D; HKCU\CV\Policies\Explorer\NoInternetOpenWith=1:D; HKCU\POL\Windows\Explorer\NoUseStoreOpenWith=1:D | delete | Bajo | 4 (A,O,P,S) | E/A |
| privacidad.asistencia-remota | Asistencia remota | HKLM\CCS\Control\Remote Assistance\fAllowToGetHelp=0:D, fAllowFullControl=0:D | 1 (fAllowToGetHelp default 1, fAllowFullControl default 1 (?)) | Bajo | 3 (A,O,P) | E/A |
| privacidad.tareas-ceip-extra | Tareas de diagnostico restantes | task `\Microsoft\Windows\Application Experience\AitAgent`, `\Microsoft\Windows\Customer Experience Improvement Program\BthSQM`, `...\KernelCeipTask`, `...\Uploader`, `\Microsoft\Windows\Device Information\Device`, `...\Device User`, `\Microsoft\Windows\DiskDiagnostic\Microsoft-Windows-DiskDiagnosticResolver`, `\Microsoft\Windows\PI\Sqm-Tasks` (O), `\Microsoft\Windows\DiskFootprint\Diagnostics` (O), `\Microsoft\Windows\NetTrace\GatherNetworkInfo` (O), `\Microsoft\Windows\Application Experience\SdbinstMergeDbTask` (P) | task enabled (tasks missing on Windows 11 are skipped; AitAgent, Uploader and Sqm-Tasks are Windows 10 era (?)) | Bajo | 2 (O,P) | E/A |
| privacidad.tareas-office | Telemetria de Office (tareas) | task `\Microsoft\Office\OfficeTelemetryAgentFallBack`, `...FallBack2016`, `...OfficeTelemetryAgentLogOn`, `...LogOn2016` | task enabled | Bajo | 2 (O,P) | E/A |
| privacidad.servicios-diag | Servicio de ejecucion de diagnosticos | service diagsvc=Disabled | Manual | Medio | 2 (O,P) | A |
| privacidad.errores-microsoft | Informes de errores (rutas no politicas) | HKLM\SOFTWARE\Microsoft\Windows\Windows Error Reporting\Disabled=1:D, DontSendAdditionalData=1:D, LoggingDisabled=1:D (last two P only) | delete | Bajo | 2 (O,P) | E/A |
| privacidad.portapapeles-historial | Historial del portapapeles | HKLM\POL\Windows\System\AllowClipboardHistory=0:D; HKCU\Software\Microsoft\Clipboard\EnableClipboardHistory=0:D; HKCU\Software\Microsoft\Clipboard\CloudClipboardAutomaticUpload=0:D (P) | delete; EnableClipboardHistory=1 | Medio | 2 (O,P) | A |
| privacidad.voz-activacion | Activacion por voz | HKCU\Software\Microsoft\Speech_OneCore\Preferences\VoiceActivationOn=0:D, VoiceActivationEnableAboveLockscreen=0:D, ModelDownloadAllowed=0:D; HKCU\Software\Microsoft\Speech_OneCore\Settings\VoiceActivation\UserPreferenceForAllApps\AgentActivationEnabled=0:D, AgentActivationOnLockScreenEnabled=0:D; HKLM\Software\Microsoft\Speech_OneCore\Preferences\VoiceActivationDefaultOn=0:D; HKLM\POL\Windows\AppPrivacy\LetAppsActivateWithVoice=2:D (O) | delete (user values 1 (?)) | Bajo | 2 (O,P) | E/A |
| privacidad.ubicacion-politicas | Ubicacion: scripting, proveedor y sensores | HKLM\POL\Windows\LocationAndSensors\DisableLocationScripting=1:D, DisableWindowsLocationProvider=1:D, DisableSensors=1:D (P) | delete | Medio | 2 (O,P) | A |
| privacidad.recientes-al-salir | Borrar recientes al cerrar sesion | HKLM\CV\Policies\Explorer\ClearRecentDocsOnExit=1:D (A); HKCU\CV\Policies\Explorer\ClearRecentDocsOnExit=1:D (P); HKLM\CV\Policies\Explorer\NoInstrumentation=1:D (A) | delete | Medio | 2 (A,P) | A |
| privacidad.medios-metadatos | Windows Media Player sin metadatos ni seguimiento | HKCU\SOFTWARE\Microsoft\MediaPlayer\Preferences\UsageTracking=0:D; HKCU\POL\WindowsMediaPlayer\PreventCDDVDMetadataRetrieval=1:D, PreventMusicFileMetadataRetrieval=1:D, PreventRadioPresetsRetrieval=1:D (P); HKLM\POL\WMDRM\DisableOnline=1:D | delete; UsageTracking=1 (?) | Bajo | 2 (A,P) | E/A |
| privacidad.consentimiento-capacidades | Apps sin acceso a mas capacidades | HKLM\CV\CapabilityAccessManager\ConsentStore\{activity, contacts, appointments, phoneCallHistory, phoneCall, chat, email, userDataTasks, radios, bluetooth, bluetoothSync, userNotificationListener, documentsLibrary, picturesLibrary, videosLibrary, musicLibrary, broadFileSystemAccess}\Value="Deny":S (P; webcam and microphone also exist in P, left out because they break apps) | "Allow":S | Medio | 1 (P) | A |
| privacidad.tareas-familia | Seguridad infantil (tareas) | task `\Microsoft\Windows\Shell\FamilySafetyMonitor`, `...FamilySafetyRefresh`, `...FamilySafetyUpload` | task enabled | Medio | 1 (O) | - |
| privacidad.servicio-dcp | Servicio de recopilacion de datos (DcpSvc) | service DcpSvc=Disabled (?) | Manual (?) (O writes 2 or 4; default not shown) | Medio | 1 (O) | A |
| privacidad.wifi-sense | Wi-Fi Sense | HKLM\SOFTWARE\Microsoft\PolicyManager\default\WiFi\AllowAutoConnectToWiFiSenseHotspots\Enabled=0:D (?), AllowWiFiHotSpotReporting\value=0:D (?) | delete (?) | Bajo | 1 (P) | - |
| privacidad.ceip-sqm-ruta | CEIP (ruta no politica) | HKLM\Software\Microsoft\SQMClient\Windows\CEIPEnable=0:D | delete (? default 1) | Bajo | 1 (P) | E/A |

### busqueda (Ids `busqueda.*`, same area as the existing `busqueda.web`)

| Id | Name (es) | Actions | Restore | Risk | Src | Profiles |
|---|---|---|---|---|---|---|
| busqueda.bing-extra | Bing en la busqueda de Inicio | HKCU\CV\Search\BingSearchEnabled=0:D; HKLM\POL\Windows\Explorer\DisableSearchBoxSuggestions=1:D | BingSearchEnabled=1; delete (U's toggle stores 1 with original 0, direction (?)) | Bajo | 4 (A,O,P,U) | S/E/A |
| busqueda.nube | Busqueda en la nube | HKLM\POL\Windows\Windows Search\AllowCloudSearch=0:D, EnableDynamicContentInWSB=0:D; HKCU\CV\SearchSettings\IsAADCloudSearchEnabled=0:D, IsMSACloudSearchEnabled=0:D | delete | Bajo | 4 (A,O,P,T) | S/E/A |
| busqueda.destacados | Sin Search Highlights | HKCU\CV\SearchSettings\IsDynamicSearchBoxEnabled=0:D | 1 (P data reads 1: its direction (?)) | Bajo | 3 (A,S,P) | S/E/A |
| busqueda.historial | Historial de busqueda del dispositivo | HKCU\CV\SearchSettings\IsDeviceSearchHistoryEnabled=0:D; HKCU\CV\Search\DeviceHistoryEnabled=0:D, HistoryViewEnabled=0:D; HKLM\POL\Windows\Explorer\DisableSearchHistory=1:D (P) | 1; delete | Bajo | 3 (A,O,P) | E/A |
| busqueda.cortana | Restos de Cortana | HKCU\CV\Search\CortanaConsent=0:D, CanCortanaBeEnabled=0:D, CortanaEnabled=0:D; HKLM\CV\Search\CortanaEnabled=0:D, CortanaInAmbientMode=0:D; HKLM\POL\Windows\Windows Search\CortanaConsent=0:D, AllowCortanaAboveLock=0:D | delete; CortanaConsent=1 (?) | Bajo | 3 (W,O,P) | E/A |
| busqueda.remoto | Consultas remotas del buscador | HKLM\POL\Windows\Windows Search\PreventRemoteQueries=1:D, ConnectedSearchPrivacy=3:D | delete | Bajo | 1 (P) | E/A |

## ia

| Id | Name (es) | Actions | Restore | Risk | Src | Profiles |
|---|---|---|---|---|---|---|
| ia.copilot-barra | Boton y avisos de Copilot | HKCU\EA\ShowCopilotButton=0:D; HKCU\EA\ShowCopilotNudges=0:D (W); HKCU\EA\CopilotPWAPin=0:D (W); HKCU\CV\Explorer\Taskband\AuxilliaryPins\CopilotPWAPin=0:D (A); HKCU\EA\TaskbarCompanion=0:D (W); HKCU\EA\RecallPin=0:D (W); HKLM\POL\Windows\CloudContent\DisableCopilotPinScreen=1:D (W); HKCU\CV\Notifications\Settings\AutoOpenCopilotLargeScreens=0:D (P) | ShowCopilotButton=1, rest delete | Bajo | 5 (A,W,O,P,T) | S/E/A |
| ia.consentimiento-ia | Apps sin acceso a IA generativa y agente de Ajustes | HKLM\CV\CapabilityAccessManager\ConsentStore\generativeAI\Value="Deny":S; HKLM\POL\Windows\WindowsAI\DisableSettingsAgent=1:D | "Allow":S (? default); delete | Bajo | 1 (A) | E/A |

Left out on purpose: Atlas `WindowsAI\RemoveMicrosoftCopilotApp=1` (it uninstalls the app, deleting the policy does not bring it back), WSAIFabricSvc (Dropped list).

## publicidad

| Id | Name (es) | Actions | Restore | Risk | Src | Profiles |
|---|---|---|---|---|---|---|
| publicidad.contenido-suscrito | Contenido suscrito de Inicio | HKCU\CV\ContentDeliveryManager\SubscribedContentEnabled=0:D | 1 | Bajo | 3 (A,O,T) | S/E/A |
| publicidad.widgets-boton | Boton de Widgets en la barra | HKCU\EA\TaskbarDa=0:D | 1 | Bajo | 3 (S,O,P) | S/E/A |
| publicidad.inicio-recomendado-hklm | Inicio sin Recomendados (politica de equipo) | HKLM\POL\Windows\Explorer\HideRecommendedSection=1:D; HKLM\SOFTWARE\Microsoft\PolicyManager\current\device\Start\HideRecommendedSection=1:D; HKLM\SOFTWARE\Microsoft\PolicyManager\current\device\Education\IsEducationEnvironment=1:D (the two PolicyManager values come from W Undo file inverted and U: (?)) | delete; IsEducationEnvironment=0 | Medio | 3 (A,W,U) | A |
| publicidad.notificaciones-off | Todas las notificaciones emergentes | HKCU\CV\PushNotifications\ToastEnabled=0:D | 1 | Medio | 3 (W,O,U) | - |
| publicidad.centro-notificaciones | Sin centro de notificaciones | HKCU\POL\Windows\Explorer\DisableNotificationCenter=1:D | delete | Medio | 2 (O,U) | - |
| publicidad.spotlight-equipo | Spotlight y sugerencias (politica de equipo) | HKLM\POL\Windows\CloudContent\DisableThirdPartySuggestions=1:D, DisableWindowsSpotlightFeatures=1:D, DisableWindowsSpotlightOnActionCenter=1:D, DisableWindowsSpotlightOnSettings=1:D, DisableWindowsSpotlightWindowsWelcomeExperience=1:D | delete | Bajo | 2 (A,P) | S/E/A |
| publicidad.bloqueo-sugerencias | Pantalla de bloqueo sin sugerencias | HKCU\CV\ContentDeliveryManager\RotatingLockScreenEnabled=0:D (A); HKLM\POL\Windows\Personalization\LockScreenOverlaysDisabled=1:D (A); HKLM\POL\Windows\System\DisableLockScreenAppNotifications=1:D (P) | delete; RotatingLockScreenEnabled=1 | Bajo | 2 (A,P) | E/A |
| publicidad.experiencias-personalizadas | Experiencias a medida segun diagnosticos | HKCU\POL\Windows\CloudContent\DisableTailoredExperiencesWithDiagnosticData=1:D | delete | Bajo | 2 (A,T) | S/E/A |
| publicidad.id-equipo | ID de publicidad (clave de equipo) | HKLM\CV\AdvertisingInfo\Enabled=0:D | 1 | Bajo | 2 (A,O) | S/E/A |
| publicidad.cdp-promo | Apps promocionales en Compartir | HKCU\CV\CDP\EnablePromotionalAppsForShare=0:D | 1 | Bajo | 1 (W) | S/E/A |
| publicidad.widgets-politica | Widgets por politica (tablero y pantalla de bloqueo) | HKLM\POL\Dsh\DisableWidgetsBoard=1:D, DisableWidgetsOnLockScreen=1:D | delete | Bajo | 1 (A) | E/A |
| publicidad.getstarted | Sin Primeros pasos | HKLM\POL\Windows\CloudContent\DisableGetStarted=1:D (?) | delete | Bajo | 1 (W) | E/A |

## apps

All Store IDs below returned "Found" with `winget show --id <StoreId> -s msstore`. Package name to Store ID mapping is from winutil `appx.json` for Paint, Snipping Tool, Photos, Calculator and Notepad; for the rest it is a name match by `winget search` (marked (?)).

| Id | Name (es) | Actions | Restore | Risk | Src | Profiles |
|---|---|---|---|---|---|---|
| apps.paint | Paint | Appx Microsoft.Paint (StoreId 9PCFS5B6T72H) | Store | Medio | 3 (W,T,U) | - |
| apps.fotos-recortes-calc | Fotos, Recortes y Calculadora | Appx Microsoft.Windows.Photos (9WZDNCRFJBH4; the Store title shows "Windows Photo Viewer" (?)), Microsoft.ScreenSketch (9MZ95KL8MR0L), Microsoft.WindowsCalculator (9WZDNCRFHVN5) | Store | Medio | 3 (W,P,U) | - |
| apps.bloc-notas | Bloc de notas | Appx Microsoft.WindowsNotepad (9MSMLRH6LZF3) | Store | Medio | 2 (W,U) | - |
| apps.terminal | Terminal de Windows | Appx Microsoft.WindowsTerminal (9N0DX20HK701) | Store | Medio | 2 (W,T) | - |
| apps.groupme | GroupMe | Appx Microsoft.GroupMe10 (9NBLGGH5Z4F2) (?) | Store | Bajo | 1 (P) | E/A |
| apps.promo-terceros | Apps de terceros preinstaladas | Appx DrawboardPDF (9WZDNCRFHWQT), PhototasticCollage (9WZDNCRCWFTB) | Store | Bajo | 1 (W) | E/A |
| apps.oem | Apps de fabricantes (Dell, Lenovo, Samsung) | Appx DellInc.DellDigitalDelivery (9PPRLNT023WC), E046963F.LenovoCompanion (9WZDNCRFJ4MV, Store title "Lenovo Vantage" (?)), SAMSUNGELECTRONICSCoLtd.SamsungNotes (9NBLGGH43VHV), SAMSUNGELECTRONICSCO.LTD.PCGallery (9NBLGGH4N9R9 (?)), SAMSUNGELECTRONICSCO.LTD.SmartThingsWindows (9N3ZBH5V7HX6 (?)) | Store | Medio | 1 (W) | - |

## edge

All values are `HKLM\POL\Edge\<name>`, D. Restore for every row: delete.

| Id | Name (es) | Actions | Restore | Risk | Src | Profiles |
|---|---|---|---|---|---|---|
| edge.errores-cartera | Paginas de error alternativas y donaciones de Cartera | AlternateErrorPagesEnabled=0, WalletDonationEnabled=0 (W,U only) | delete | Bajo | 3 (W,U,P) | S/E/A |
| edge.telemetria-extra | Telemetria adicional de Edge | MetricsReportingEnabled=0 (O,P), Edge3PSerpTelemetryEnabled=0 (O), SendSiteInfoToImproveServices=0 (P), ExperimentationAndConfigurationServiceControl=0 (P), EdgeAssetDeliveryServiceEnabled=0 (U), ConfigureDoNotTrack=1 (U,P) | delete | Bajo | 3 (O,P,U) | S/E/A |
| edge.barra-lateral-extra | Barra lateral, Bing bar y juegos | WebWidgetAllowed=0 (O,U), WebWidgetIsEnabledOnStartup=0 (P), StandaloneHubsSidebarEnabled=0 (P), SearchbarAllowed=0 (P), SearchbarIsEnabledOnStartup=0 (P), EdgeFollowEnabled=0 (P), AllowGamesMenu=0 (P), InAppSupportEnabled=0 (P) | delete | Bajo | 3 (O,U,P) | E/A |
| edge.colecciones-insider | Colecciones y promocion de Insider | EdgeCollectionsEnabled=0 (U,P), MicrosoftEdgeInsiderPromotionEnabled=0 (U,P) | delete | Bajo | 2 (U,P) | S/E/A |
| edge.pagina-nueva-extra | Pagina nueva sin extras | EdgeDiscoverEnabled=0, NewTabPageQuickLinksEnabled=0, NewTabPageAllowedBackgroundTypes=1, SignInCtaOnNtpEnabled=0, PromotionalTabsEnabled=0 (P); NewTabPageHideDefaultTopSites=1 (W; P writes 0 (?)) | delete | Bajo | 2 (W,P) | E/A |
| edge.ia-extra | IA adicional de Edge | AIGenThemesEnabled=0, EdgeEntraCopilotPageContext=0, GenAILocalFoundationalModelSettings=1, TabServicesEnabled=0 | delete | Bajo | 1 (W) | S/E/A |
| edge.busqueda-bing | Sugerencias de busqueda y servicios web de Edge | SearchSuggestEnabled=0, AddressBarMicrosoftSearchInBingProviderEnabled=0, RelatedMatchesCloudServiceEnabled=0, ResolveNavigationErrorsUseWebService=0, EdgeEnhanceImagesEnabled=0 | delete | Medio | 1 (P) | A |

## xbox

| Id | Name (es) | Actions | Restore | Risk | Src | Profiles |
|---|---|---|---|---|---|---|
| xbox.barra-nexus | Game Bar: integracion Nexus | HKCU\Software\Microsoft\GameBar\UseNexusForGameBarEnabled=0:D | 1 | Bajo | 3 (A,W,O) | E/A |
| xbox.pantalla-completa | Optimizaciones de pantalla completa y captura | HKCU\System\GameConfigStore\GameDVR_FSEBehaviorMode=2:D (A,O), GameDVR_DSEBehavior=2:D, GameDVR_HonorUserFSEBehaviorMode=1:D, GameDVR_DXGIHonorFSEWindowsCompatible=1:D, GameDVR_EFSEFeatureFlags=0:D (all A); HKCU\CV\GameDVR\AudioCaptureEnabled=0:D, CursorCaptureEnabled=0:D (O) | FSEBehaviorMode delete (default 0); HonorUserFSEBehaviorMode=0; DXGIHonor...=0; DSEBehavior delete; EFSEFeatureFlags delete (?); capture values 1 | Medio | 2 (A,O) | - |
| xbox.tareas-guardado | Tareas de guardado en la nube de Xbox | task `\Microsoft\XblGameSave\XblGameSaveTask`, `\Microsoft\XblGameSave\XblGameSaveTaskLogon` | task enabled | Bajo | 1 (O) | E/A |

## hardware

| Id | Name (es) | Actions | Restore | Risk | Src | Profiles |
|---|---|---|---|---|---|---|
| hardware.hibernar-menu | Sin Hibernar en el menu de apagado | HKLM\CV\Explorer\FlyoutMenuSettings\ShowHibernateOption=0:D | 1 | Bajo | 2 (A,U) | - |
| hardware.standby-moderno | Suspension S3 en vez de Modern Standby | HKLM\CCS\Control\Power\PlatformAoAcOverride=0:D | delete | Medio | 2 (O,U) | - |
| hardware.nvidia-telemetria | Telemetria de NVIDIA | service NvTelemetryContainer=Disabled; task `\NvTmMon_{B2FE1952-0186-46C3-BAEC-A80AA35AC5B8}`, `\NvTmRep_{...}`, `\NvTmRepOnLogon_{...}` (same GUID) | Automatic; task enabled | Bajo | 2 (O,P) | E/A |
| hardware.indexado | Indexado de busqueda (WSearch) | service WSearch=Disabled | Automatic (delayed start is lost on restore (?)) | Medio | 2 (O,U) | - |
| hardware.superfetch | SysMain (Superfetch) | service SysMain=Disabled | Automatic | Medio | 1 (O) | - |
| hardware.sensores | Servicios de sensores | service SensorService=Disabled, SensrSvc=Disabled | Manual (? O writes 2 or 4) | Medio | 1 (O) | - |
| hardware.red-extra | Archivos sin conexion y uso compartido de Internet | service CscService=Disabled, SharedAccess=Disabled | Manual (U lists Automatic as the original for SharedAccess (?)) | Medio | 1 (U) | - |

## interfaz

| Id | Name (es) | Actions | Restore | Risk | Src | Profiles |
|---|---|---|---|---|---|---|
| interfaz.tema-oscuro | Tema oscuro | HKCU\CV\Themes\Personalize\AppsUseLightTheme=0:D, SystemUsesLightTheme=0:D | 1 | Bajo | 4 (S,W,O,U) | - |
| interfaz.snap-layouts | Sin Snap Layouts | HKCU\EA\EnableSnapAssistFlyout=0:D (A,W,O), EnableSnapBar=0:D (A,W) | 1 | Bajo | 3 (A,W,O) | - |
| interfaz.menu-rapido | Menus sin retardo | HKCU\Control Panel\Desktop\MenuShowDelay="0":S (U writes "200") | "400":S | Bajo | 3 (A,O,U) | - |
| interfaz.imprimir-pantalla | Imprimir pantalla no abre Recortes | HKCU\Control Panel\Keyboard\PrintScreenKeyForSnippingEnabled=0:D | 1 | Bajo | 3 (A,S,P) | - |
| interfaz.retardo-inicio | Sin retardo de apps de inicio | HKCU\CV\Explorer\Serialize\StartupDelayInMSec=0:D, WaitForIdleState=0:D (W) | delete | Bajo | 2 (A,W) | - |
| interfaz.ajustes-inicio | Ajustes sin pagina de Inicio | HKLM\CV\Policies\Explorer\SettingsPageVisibility="hide:home":S (U also uses "hide:aicomponents"; the value is one string, combine with ";" (?)) | delete | Bajo | 2 (W,U) | - |
| interfaz.barra-agrupar | Nunca agrupar botones de la barra | HKCU\EA\TaskbarGlomLevel=2:D, MMTaskbarGlomLevel=2:D (W), MMTaskbarMode=2:D (W (?)) | 0 | Bajo | 2 (S,W) | - |
| interfaz.inicio-lista | Todas las apps de Inicio en lista | HKCU\CV\Start\AllAppsViewMode=2:D | delete (0 = category, 1 = grid) | Bajo | 2 (S,W) | - |
| interfaz.animaciones | Sin animaciones de ventanas | HKCU\Control Panel\Desktop\WindowMetrics\MinAnimate="0":S; HKCU\EA\TaskbarAnimations=0:D; HKCU\Software\Microsoft\Windows\DWM\EnableAeroPeek=0:D (W also writes the binary `UserPreferencesMask`, not supported: DWORD/String only) | MinAnimate="1"; 1; 1 | Bajo | 2 (A,U) | - |
| interfaz.autoplay | Sin reproduccion automatica | HKCU\CV\Explorer\AutoplayHandlers\DisableAutoplay=1:D | 0 | Bajo | 2 (A,S) | - |
| interfaz.casillas | Sin casillas de seleccion en el Explorador | HKCU\EA\AutoCheckSelect=0:D | 1 | Bajo | 2 (A,S) | - |
| interfaz.nombre-acceso-directo | Accesos directos sin sufijo | HKCU\CV\Explorer\NamingTemplates\ShortcutNameTemplate="%s.lnk":S | delete | Bajo | 2 (A,S) | - |
| interfaz.teclas-accesibilidad | Sin aviso de Filtro y Alternar teclas | HKCU\Control Panel\Accessibility\Keyboard Response\Flags="122":S; HKCU\Control Panel\Accessibility\ToggleKeys\Flags="58":S | "126"; "62" | Bajo | 2 (A,O) | - |
| interfaz.teclado-tactil | Teclado tactil sin autocorreccion | HKCU\SOFTWARE\Microsoft\TabletTip\1.7\EnableAutocorrection=0:D, EnableDoubleTapSpace=0:D, EnablePredictionSpaceInsertion=0:D, EnableSpellchecking=0:D, EnableTextPrediction=0:D | 1 | Bajo | 2 (A,O) | - |
| interfaz.explorer-vinculos | Explorador sin seguimiento de vinculos | HKCU\CV\Policies\Explorer\NoLowDiskSpaceChecks=1:D, NoResolveSearch=1:D, NoResolveTrack=1:D, LinkResolveIgnoreLinkInfo=1:D (O) | delete | Bajo | 2 (A,O) | - |
| interfaz.nav-onedrive | Panel del Explorador sin OneDrive | HKCU\Software\Classes\CLSID\{018D5C66-4533-4307-9B53-224DE2ED1FE6}\System.IsPinnedToNameSpaceTree=0:D | delete | Bajo | 2 (W,P) | - |
| interfaz.volumen-clasico | Control de volumen clasico | HKLM\Software\Microsoft\Windows NT\CurrentVersion\MTCUVC\EnableMtcUvc=0:D | delete (O writes 1) | Bajo | 2 (A,O) | - |
| interfaz.bloqueo-camara | Sin camara en la pantalla de bloqueo | HKLM\POL\Windows\Personalization\NoLockScreenCamera=1:D | delete | Bajo | 2 (A,P) | - |
| interfaz.alt-tab | Alt+Tab solo con ventanas | HKCU\EA\MultiTaskingAltTabFilter=3:D (W exposes 0 to 3 as separate files, which number means "windows only" is (?)) | delete | Bajo | 2 (A,W) | - |
| interfaz.inicio-sin-todas-apps | Inicio sin lista Todas las apps | HKCU\CV\Policies\Explorer\NoStartMenuMorePrograms=1:D | delete | Medio | 1 (W) | - |
| interfaz.ultimo-activo | Clic en la barra enfoca la ultima ventana | HKCU\EA\LastActiveClick=1:D | delete | Bajo | 1 (W) | - |
| interfaz.letras-unidad | Sin letras de unidad | HKCU\CV\Explorer\ShowDriveLettersFirst=2:D | 0 | Bajo | 1 (W) | - |

## sistema (new category: system-wide quality-of-life and maintenance switches that fit none of the 8 existing categories; 4 of these rows are shipped by 3 to 4 sources; all profile "-")

| Id | Name (es) | Actions | Restore | Risk | Src | Profiles |
|---|---|---|---|---|---|---|
| sistema.rutas-largas | Rutas largas de archivo | HKLM\CCS\Control\FileSystem\LongPathsEnabled=1:D | 0 | Bajo | 4 (A,S,O,U) | - |
| sistema.storage-sense | Sensor de almacenamiento apagado | HKCU\CV\StorageSense\Parameters\StoragePolicy\01=0:D (A writes 1 plus `04`=1 and `2048`=30: it enables it, opposite direction) | 1 | Medio | 4 (S,W,U,A) | - |
| sistema.bsod-detallado | Pantalla azul con detalles | HKLM\CCS\Control\CrashControl\DisplayParameters=1:D; DisableEmoticon=1:D (U); AutoReboot=0:D (A) | DisplayParameters=0; DisableEmoticon=0; AutoReboot=1 | Bajo | 3 (A,S,U) | - |
| sistema.logon-detallado | Mensajes detallados al iniciar y apagar | HKLM\CV\Policies\System\VerboseStatus=1:D | delete | Bajo | 3 (A,O,U) | - |
| sistema.cierre-rapido | Cierre rapido de apps colgadas | HKCU\Control Panel\Desktop\AutoEndTasks="1":S, HungAppTimeout="2000":S (O writes "1000"), WaitToKillAppTimeout="2000":S | AutoEndTasks="0"; HungAppTimeout="5000"; WaitToKillAppTimeout="20000" (defaults not shown in the sources (?); O deletes the values) | Medio | 2 (A,O) | - |
| sistema.reloj-utc | Reloj de hardware en UTC | HKLM\CCS\Control\TimeZoneInformation\RealTimeIsUniversal=1:D (U writes a QWORD; DWORD 1 is the usual form (?)) | delete | Medio | 2 (O,U) | - |
| sistema.reinicio-sesion | Sin inicio de sesion automatico tras reiniciar | HKLM\CV\Policies\System\DisableAutomaticRestartSignOn=1:D | delete | Bajo | 2 (A,O) | - |
| sistema.rsop | Sin registro RSoP | HKLM\POL\Windows\System\RSoPLogging=0:D | delete | Bajo | 2 (A,O) | - |
| sistema.tareas-mantenimiento | Tareas de rendimiento y copia de archivos | task `\Microsoft\Windows\Maintenance\WinSAT`, `\Microsoft\Windows\FileHistory\File History (maintenance mode)` | task enabled | Bajo | 1 (O) | - |

## navegadores (new category: third-party browser policies, all from W/U; HKLM, D, restore delete, profile "-")

| Id | Name (es) | Actions | Restore | Risk | Src | Profiles |
|---|---|---|---|---|---|---|
| navegadores.brave | Brave sin extras | HKLM\SOFTWARE\Policies\BraveSoftware\Brave\BraveAIChatEnabled=0, BraveNewsDisabled=1, BraveRewardsDisabled=1, BraveTalkDisabled=1, BraveVPNDisabled=1, BraveWalletDisabled=1 | delete | Bajo | 2 (W,U) | - |
| navegadores.chrome-ia | Chrome sin IA | HKLM\SOFTWARE\Policies\Google\Chrome\AIModeSettings=1, AutofillPredictionSettings=2, ChromeSuggestionsSettings=1, CreateThemesSettings=2, DevToolsGenAiSettings=2, FindAndFillWithGeminiSettings=2, GeminiSettings=1, GeminiSparkSettings=1, GenAILocalFoundationalModelSettings=1, HelpMeWriteSettings=2, HistorySearchSettings=2, SearchContentSharingSettings=1, SmartTabSharingSettings=1, TabCompareSettings=2, plus the rest of `Regfiles/Disable_Chrome_AI_Features.reg` (?) | delete | Bajo | 1 (W) | - |

## Not includable (checked and left out)

- **Appx without a Store ID** (irreversible): Microsoft.XboxSpeechToTextOverlay (W,P,T,U), Microsoft.MSPaint / Paint 3D (W,P,T), Microsoft.Windows.AIHub (W), Microsoft.Windows.Copilot and Microsoft.Windows.Teams (T), Microsoft.M365Companions (W), Microsoft.WidgetsPlatformRuntime (W). Third-party and OEM packages that `winget search --name` did not find (so unconfirmed, check by hand before adding): Adobe Photoshop Express, Twitter, iHeartRadio, Pandora, Shazam, TuneIn, Hulu, Sling TV, WinZip, PicsArt, Sketchbook, the games in W's `Apps.json` (Asphalt, FarmVille, March of Empires...), and most HP, Acer, ASUS, Dell (other than Digital Delivery), Lenovo (other than Companion) and Samsung packages in W's `Apps.json`.
- **Dropped list or explicit exclusions**: Microsoft.StartExperiencesApp (W,U), WSAIFabricSvc (W,U), PushToInstall and Mail PreventRun (T), DeviceHealthAttestation (A), device coinstallers `DisableCoInstallers` (W,U), SettingSync user groups (A,O,P), `ms-gamebar` protocol keys and context-menu handler deletions (W), WebView2/Edge file removal (T), Microsoft.WindowsStore (W,P: removing it blocks Store restores), `xbgm`/Xbox services (O).
- **Windows Update and friends**: all `UpdateOrchestrator`, `InstallService`, `WaaSMedic` and `WindowsUpdate\Automatic App Update` tasks (P,O), AUOptions / NoAutoRebootWithLoggedOnUsers / TargetReleaseVersion / ExcludeWUDriversInQualityUpdate / DriverSearching (A,W,O,P,U), DODownloadMode / DoSvc (A,S,W,O,P,U), PreviewBuilds policies (A,P), Store AutoDownload (O), `wuauserv`/`UsoSvc` (P,T).
- **Defender, SmartScreen, security**: WinDefend/Wd*/Sense/SecurityHealthService (O,P), SmartScreen values (S,O,P), AppHost web content evaluation (O,P), MRT-offering policy `DontOfferThroughWUAU` (P,T), SaveZoneInformation (S,O), Biometrics policies (O,P), BitLocker `PreventDeviceEncryption` (W,T), LSA/NTLM/SMB hardening (P,S), UAC prompts (S,A), SgrmBroker (O,P), SystemRestore `DisableSR`/`DisableConfig` (A,O: data-loss risk).
- **Driver/kernel services and hardware**: Bluetooth stack (`bthserv`, `BTHPORT`...), `mrxsmb*`, `rdbss`, `KSecPkg`, `nvlddmkm` telemetry value (P), HwSchMode (S,O), SvcHostSplitThresholdInKB (O,U, value depends on RAM), MMCSS and SystemResponsiveness (A,O), power plans.
- **Not representable by the engine**: REG_BINARY / multi-string values (`UserPreferencesMask`, `Scancode Map`, `ConfigureStartPinsJSON` layouts), registry key deletion (W's "Hide 3D Objects / Music" This PC folders, Gallery/OneDrive `NavPane` metadata), Windows optional features and capabilities by DISM (P `DisableWindowsFeature` / `UninstallCapability`, T `CleanupCatalog` capabilities and features: they use the component store), reserved storage (`ShippedWithReserves`, T,P: tied to updates), LabConfig / MoSetup / BypassNRO install-time bypasses (T,O), file or hosts-file changes (P `BlockViaHostsFile`, `SoftDeleteFiles`), firewall rules (P).
- **Third-party updaters and tools**: Google/Adobe/Dropbox/OneDrive update tasks and services, CCleaner and Firefox values (P,O): out of scope for a Windows debloater.

## Biggest gaps (by how many sources do it)

1. **Copilot taskbar button, nudges and pins** (`ia.copilot-barra`): 5 of 7 sources and already in the spec, still missing in tweaks.psd1.
2. **Telemetry through `CV\Policies\DataCollection`** (`privacidad.telemetria-cv`): 5 of 7; Quntur only writes the `SOFTWARE\Policies` path.
3. **Location access** (`privacidad.ubicacion-acceso`): 5 of 7 (consent store, sensor override, lfsvc), Quntur only has the policy.
4. **Search cluster** (`busqueda.bing-extra`, `busqueda.nube`, plus highlights, history, Cortana): 3 to 4 sources each, 6 rows in total.
5. **Everyday toggles shipped by 3 to 4 sources**: dark theme, long paths, Storage Sense, detailed BSOD, verbose logon, Snap Layouts, menu delay, Print Screen, TaskbarDa widgets button, `SubscribedContentEnabled`.
6. **Consumer apps with a Store ID**: Paint (3), Photos / Snipping Tool / Calculator (3), Notepad (2), Terminal (2).
7. **Notifications and Start**: `ToastEnabled` (3), HKLM Start "Recommended" policy (3), most-used / recent apps policies (3).
8. **Settings sync, shared experiences, background apps, app compatibility engine, MRT reporting, licence ticket**: all 3 sources each.
9. **Edge**: privacy.sexy ships about 25 Edge policies that the catalog does not have (new tab, sidebar, Bing bar, telemetry), plus 3 shared by W/U/P.
10. **Diagnostics tasks**: 8 more CEIP/diagnostic tasks and 4 Office telemetry tasks shared by O and P.
