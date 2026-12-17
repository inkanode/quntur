# Quntur catalog expansion spec (curated)

Sources: W = Win11Debloat, T = tiny11builder, A = AtlasOS 0.4.1. Profiles: S = Seguro, E = Equilibrado, A = Agresivo, "-" = no profile (manual opt-in only).
Abbreviations: CV = Software\Microsoft\Windows\CurrentVersion, EA = CV\Explorer\Advanced, POL = SOFTWARE\Policies\Microsoft. Value types: D = DWORD, S = String.
"Restore" is the value used on undo only when no previous value was saved. "delete" means remove the value (Default = $null).
Rows marked (?) were not verified against the sources: verify them yourself, or drop that action and say so.

## Batch 1: privacidad, ia, publicidad, edge

### privacidad
| Id | Name (es) | Actions | Restore | Risk | Src | Profiles |
|---|---|---|---|---|---|---|
| privacidad.diagnostico-extra | Trazas y CEIP adicionales | HKLM\CV\Diagnostics\DiagTrack\EventTranscriptKey\EnableEventTranscript=0:D; HKLM\CV\Diagnostics\DiagTrack\EventTranscriptKey\MiniTraceSlotEnabled=0:D; HKLM\SYSTEM\CurrentControlSet\Control\WMI\Autologger\Diagtrack-Listener\Start=0:D; HKLM\SYSTEM\CurrentControlSet\Control\Diagnostics\Performance\DisableDiagnosticTracing=1:D; HKLM\POL\SQMClient\Windows\CEIPEnable=0:D; HKLM\POL\AppV\CEIP\CEIPEnable=0:D | delete; Autologger Start=1 | Bajo | A | E/A |
| privacidad.errores-extra | Informes de errores completos | HKLM\POL\Windows\Windows Error Reporting\DontShowUI=1:D, LoggingDisabled=1:D, DontSendAdditionalData=1:D; HKCU\POL\Windows\Windows Error Reporting\Disabled=1:D; HKLM\POL\PCHealth\ErrorReporting\DoReport=0:D, ShowUI=0:D; service WerSvc=Disabled, wercplsupport=Disabled | delete; services=Manual | Bajo | W/A | E/A |
| privacidad.pca | Asistente de compatibilidad de programas | HKLM\POL\Windows\AppCompat\DisablePCA=1:D; service PcaSvc=Disabled; task \Microsoft\Windows\Application Experience\PcaPatchDbTask | delete; PcaSvc=Manual | Bajo | A | E/A |
| privacidad.experimentacion | Sin experimentos de Microsoft | HKLM\SOFTWARE\Microsoft\PolicyManager\default\System\AllowExperimentation\Value=0:D (?) | delete | Bajo | A | E/A |
| privacidad.voz | Voz en linea | HKCU\Software\Microsoft\Speech_OneCore\Settings\OnlineSpeechPrivacy\HasAccepted=0:D; HKLM\POL\Speech\AllowSpeechModelUpdate=0:D | delete | Bajo | W/T/A | S/E/A |
| privacidad.entrada | Personalizacion de escritura | HKCU\Software\Microsoft\InputPersonalization\RestrictImplicitInkCollection=1:D, RestrictImplicitTextCollection=1:D; HKCU\Software\Microsoft\InputPersonalization\TrainedDataStore\HarvestContacts=0:D; HKCU\Software\Microsoft\Personalization\Settings\AcceptedPrivacyPolicy=0:D; HKCU\Software\Microsoft\Input\TIPC\Enabled=0:D; HKCU\Software\Microsoft\Input\Settings\InsightsEnabled=0:D; HKLM\POL\Windows\HandwritingErrorReports\PreventHandwritingErrorReports=1:D | Restrict*=0, Harvest=1, TIPC=1, rest delete | Bajo | W/T/A | S/E/A |
| privacidad.idioma-web | Sitios sin acceso a tu lista de idiomas | HKCU\Control Panel\International\User Profile\HttpAcceptLanguageOptOut=1:D | 0 | Bajo | W/A | S/E/A |
| privacidad.recientes | Sin historial de apps y archivos recientes | HKCU\EA\Start_TrackProgs=0:D, Start_TrackDocs=0:D; HKCU\CV\Explorer\ShowFrequent=0:D, ShowRecent=0:D | 1 | Medio | W/A | A |
| privacidad.sincronizacion | Sincronizacion de ajustes de Windows | HKLM\POL\Windows\SettingSync\DisableSettingSync=2:D, DisableSettingSyncUserOverride=1:D, DisableSyncOnPaidNetwork=1:D; HKLM\POL\Windows\Messaging\AllowMessageSync=0:D | delete | Medio | A | A |
| privacidad.ubicacion | Servicios de ubicacion | HKLM\POL\Windows\LocationAndSensors\DisableLocation=1:D; HKLM\POL\Windows\Windows Search\AllowSearchToUseLocation=0:D | delete | Medio | W/A | A |
| privacidad.buscar-dispositivo | Buscar mi dispositivo | HKLM\POL\FindMyDevice\AllowFindMyDevice=0:D | delete | Medio | W | A |
| privacidad.consentimiento-apps | Apps sin acceso a diagnostico y cuenta | HKLM\CV\CapabilityAccessManager\ConsentStore\appDiagnostics\Value="Deny":S; HKLM\CV\CapabilityAccessManager\ConsentStore\userAccountInformation\Value="Deny":S | "Allow":S | Medio | A | A |
| privacidad.servicios-extra | Recolector de diagnosticos | service diagnosticshub.standardcollector.service=Disabled | Manual | Bajo | A | E/A |

### ia
| ia.copilot-barra | Boton y avisos de Copilot | HKCU\EA\ShowCopilotButton=0:D; HKCU\EA\ShowCopilotNudges=0:D (?); HKLM\POL\Windows\CloudContent\DisableCopilotPinScreen=1:D (?) | ShowCopilotButton=1, rest delete | Bajo | W/A | S/E/A |
| ia.recall-usuario | Recall y Click to Do | HKCU\SOFTWARE\Policies\Microsoft\Windows\WindowsAI\DisableAIDataAnalysis=1:D, DisableClickToDo=1:D; HKLM\POL\Windows\WindowsAI\TurnOffSavingSnapshots=1:D | delete | Bajo | W/A | S/E/A |
| ia.paint | IA de Paint | HKLM\CV\Policies\Paint\DisableCocreator=1:D, DisableGenerativeFill=1:D, DisableImageCreator=1:D, DisableGenerativeErase=1:D, DisableRemoveBackground=1:D | delete | Bajo | W | E/A |
| ia.notepad | IA del Bloc de notas | HKLM\SOFTWARE\Policies\WindowsNotepad\DisableAIFeatures=1:D | delete | Bajo | W | E/A |
| ia.apps | App de IA (AI Hub) | Appx Microsoft.Windows.AIHub (?) | Store | Bajo | W | E/A |

### publicidad
| publicidad.spotlight | Windows Spotlight y contenido de terceros | HKCU\POL\Windows\CloudContent\DisableWindowsSpotlightFeatures=1:D, DisableWindowsSpotlightWindowsWelcomeExperience=1:D, DisableWindowsSpotlightOnActionCenter=1:D, DisableWindowsSpotlightOnSettings=1:D, DisableThirdPartySuggestions=1:D, DisableSpotlightCollectionOnDesktop=1:D | delete | Bajo | W/A | S/E/A |
| publicidad.inicio-recomendado | Inicio sin Recomendados | HKCU\SOFTWARE\Policies\Microsoft\Windows\Explorer\HideRecommendedSection=1:D; HKLM\POL\Windows\Explorer\HideRecommendedPersonalizedSites=1:D, HideRecentlyAddedApps=1:D | delete | Medio | W/A | A |
| publicidad.avisos-sugeridos | Avisos promocionales | HKCU\CV\Notifications\Settings\Windows.SystemToast.Suggested\Enabled=0:D; HKCU\CV\Mobility\OptedIn=0:D; HKCU\CV\CDP\EnablePromotionalAppsForShare=0:D (?); HKCU\CV\SystemSettings\AccountNotifications\EnableAccountNotifications=0:D; HKCU\EA\Start_AccountNotifications=0:D | 1 | Bajo | W/A | S/E/A |
| publicidad.telefono-inicio | Vincular telefono en Inicio | HKCU\CV\Start\Companions\Microsoft.YourPhone_8wekyb3d8bbwe\IsEnabled=0:D | 1 | Bajo | W | E/A |
| publicidad.lapiz | Sugerencias del lapiz | HKCU\CV\PenWorkspace\PenWorkspaceAppSuggestionsEnabled=0:D | 1 | Bajo | A | E/A |

### edge
| edge.ia | IA y barra lateral de Edge | HKLM\POL\Edge\CopilotCDPPageContext=0:D, CopilotPageContext=0:D, HubsSidebarEnabled=0:D, Microsoft365CopilotChatIconEnabled=0:D, EdgeHistoryAISearchEnabled=0:D, ComposeInlineEnabled=0:D, NewTabPageBingChatEnabled=0:D, BuiltInAIAPIsEnabled=0:D, ShareBrowsingHistoryWithCopilotSearchAllowed=0:D | delete | Bajo | W/T | S/E/A |
| edge.anuncios | Anuncios y sugerencias de Edge | HKLM\POL\Edge\NewTabPageContentEnabled=0:D, EdgeShoppingAssistantEnabled=0:D, ShowRecommendationsEnabled=0:D, ShowMicrosoftRewards=0:D, SpotlightExperiencesAndRecommendationsEnabled=0:D, ShowAcrobatSubscriptionButton=0:D | delete | Bajo | W | S/E/A |
| edge.telemetria | Telemetria y primer inicio de Edge | HKLM\POL\Edge\PersonalizationReportingEnabled=0:D, DiagnosticData=0:D, UserFeedbackAllowed=0:D, HideFirstRunExperience=1:D | delete | Bajo | W | S/E/A |
| edge.predeterminado | Sin avisos de navegador predeterminado | HKLM\POL\Edge\DefaultBrowserSettingEnabled=0:D, DefaultBrowserSettingsCampaignEnabled=0:D | delete | Bajo | W | E/A |

## Batch 2: apps, xbox, hardware, interfaz

### apps
| apps.3d-realidad | 3D y Realidad mixta | Appx Microsoft.3DBuilder, Microsoft.Microsoft3DViewer, Microsoft.Print3D, Microsoft.MixedReality.Portal | Store | Bajo | W/T | E/A |
| apps.bing-extra | Apps Bing adicionales | Appx Microsoft.BingFinance, Microsoft.BingFoodAndDrink, Microsoft.BingHealthAndFitness, Microsoft.BingSports, Microsoft.BingTranslator, Microsoft.BingTravel | Store | Bajo | W | E/A |
| apps.skype-mensajes | Skype, Mensajes y Cartera | Appx Microsoft.SkypeApp, Microsoft.Messaging, Microsoft.OneConnect, Microsoft.Wallet | Store | Bajo | W/T | E/A |
| apps.notas-office-extra | Notas, OneNote, Sway y Power BI | Appx Microsoft.MicrosoftStickyNotes, Microsoft.MicrosoftJournal, Microsoft.Office.OneNote, Microsoft.Office.Sway, Microsoft.MicrosoftPowerBIForWindows, Microsoft.OfficePushNotificationUtility | Store | Medio | W/T | A |
| apps.utilidades-extra | Alarmas, Grabadora y Camara | Appx Microsoft.WindowsAlarms, Microsoft.WindowsSoundRecorder, Microsoft.WindowsCamera | Store | Medio | W/T | A |
| apps.pcmanager-familia | PC Manager, Familia y Velocidad de red | Appx Microsoft.PCManager, MicrosoftCorporationII.MicrosoftFamily, Microsoft.NetworkSpeedTest | Store | Bajo | W | E/A |
| apps.windows365-rdp | Windows 365, Escritorio remoto y Pizarra | Appx MicrosoftCorporationII.Windows365, Microsoft.RemoteDesktop, Microsoft.Whiteboard | Store | Medio | W | A |
| apps.patrocinadas | Apps patrocinadas | Appx Amazon.com.Amazon, AmazonVideo.PrimeVideo, 4DF9E0F8.Netflix, SpotifyAB.SpotifyMusic, BytedancePte.Ltd.TikTok, Facebook.Instagram, FACEBOOK.FACEBOOK, 7EE7776C.LinkedInforWindows, Disney.37853FC22B2CE, king.com.CandyCrushSaga, king.com.CandyCrushSodaSaga, king.com.BubbleWitch3Saga, Duolingo-LearnLanguagesforFree, Flipboard.Flipboard (verify exact package names) | Store | Bajo | W | E/A |
| apps.teams-bloqueo | Bloquear la reinstalacion de Teams | HKLM\POL\Teams\DisableInstallation=1:D | delete | Bajo | T | E/A |

### xbox (these never touch XboxService, XboxGipSvc or controllers)
| xbox.dvr | Grabacion en segundo plano (Game DVR) | HKCU\System\GameConfigStore\GameDVR_Enabled=0:D; HKCU\CV\GameDVR\AppCaptureEnabled=0:D; HKLM\POL\Windows\GameDVR\AllowGameDVR=0:D | 1; AllowGameDVR delete | Bajo | W/A | E/A |
| xbox.barra-avisos | Avisos de Game Bar | HKCU\SOFTWARE\Microsoft\GameBar\ShowStartupPanel=0:D, GamePanelStartupTipIndex=3:D | 1; delete | Bajo | W/A | E/A |
| xbox.apps-extra | Xbox heredado | Appx Microsoft.XboxApp, Microsoft.XboxGameOverlay | Store | Bajo | T/W | E/A |

### hardware
| hardware.inicio-rapido | Inicio rapido | HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Power\HiberbootEnabled=0:D | 1 | Medio | W | - |
| hardware.wpbt | Ejecutables del firmware (WPBT) | HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\DisableWpbtExecution=1:D | delete | Medio | W/A | A |
| hardware.metadatos | Metadatos de dispositivos desde internet | HKLM\POL\Windows\Device Metadata\PreventDeviceMetadataFromNetwork=1:D | delete | Bajo | W | E/A |
| hardware.sleepstudy | Diagnostico de eficiencia energetica | task \Microsoft\Windows\Power Efficiency Diagnostics\AnalyzeSystem | task enabled | Bajo | A | A |

### interfaz (new category: taskbar, Start, Explorer, context menu; personal taste, so no profile)
| interfaz.chat | Chat y Reunirse ahora | HKCU\EA\TaskbarMn=0:D; HKCU\CV\Policies\Explorer\HideSCAMeetNow=1:D; HKLM\POL\Windows\Windows Chat\ChatIcon=3:D | TaskbarMn=1, rest delete | Bajo | W/T/A | S/E/A |
| interfaz.barra-botones | Sin Buscar ni Vista de tareas en la barra | HKCU\CV\Search\SearchboxTaskbarMode=0:D; HKCU\EA\ShowTaskViewButton=0:D | 1 | Bajo | W/A | - |
| interfaz.barra-izquierda | Barra de tareas a la izquierda | HKCU\EA\TaskbarAl=0:D | 1 | Bajo | W/A | - |
| interfaz.finalizar-tarea | Finalizar tarea en la barra | HKCU\EA\TaskbarDeveloperSettings\TaskbarEndTask=1:D | delete | Bajo | W/A | - |
| interfaz.explorer-vista | Ver extensiones y archivos ocultos | HKCU\EA\HideFileExt=0:D, Hidden=1:D, LaunchTo=1:D | 1, 2, 2 | Bajo | W/A | - |
| interfaz.ventanas | Sin Snap Assist ni Aero Shake | HKCU\EA\SnapAssist=0:D, DisallowShaking=1:D | 1; delete | Bajo | W/A | - |
| interfaz.transparencia | Sin transparencia | HKCU\CV\Themes\Personalize\EnableTransparency=0:D | 1 | Bajo | W | - |
| interfaz.navegacion-explorer | Panel del Explorador sin Galeria | HKCU\Software\Classes\CLSID\{e88865ea-0e1c-4e20-9aa6-edcd0212c87c}\System.IsPinnedToNameSpaceTree=0:D | delete | Bajo | W/A | - |
| interfaz.explorer-detalles | Explorador compacto y transferencias detalladas | HKCU\EA\UseCompactMode=1:D; HKCU\CV\Explorer\OperationStatusManager\EnthusiastMode=1:D | delete | Bajo | A | - |
| interfaz.pantalla-bloqueo | Sin pantalla de bloqueo | HKLM\POL\Windows\Personalization\NoLockScreen=1:D | delete | Bajo | W/A | - |
| interfaz.menu-clasico | Menu contextual clasico | HKCU\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32\(Default)="":S | delete the key {86ca1aa0-...} if Quntur created it | Bajo | W/A | - |

## Batch 3: servicios, apps, privacidad, hardware, interfaz
Cortana (Microsoft.549981C3F5F10) is already in apps.extra: not repeated. Custom handlers Hibernate and DupDrives are new in guardian.ps1.

| Id | Name (es) | Actions | Restore | Risk | Src | Profiles |
|---|---|---|---|---|---|---|
| apps.servicios-sin-uso | Servicios sin uso | service MapsBroker=Disabled, RetailDemo=Disabled, WMPNetworkSvc=Disabled (RetailDemo and WMPNetworkSvc: in no source, user request) | MapsBroker=Automatic, rest Manual | Bajo | A + user request | E/A |
| apps.fax | Servicio de Fax | service Fax=Disabled (in no source; A only removes the Fax and Scan capability) | Manual | Medio | user request | A |
| edge.game-assist | Edge Game Assist | Appx Microsoft.Edge.GameAssist (not in msstore, not reversible) | - | Bajo | A | - |
| privacidad.portapapeles | Portapapeles entre dispositivos | HKLM\POL\Windows\System\AllowCrossDeviceClipboard=0:D | delete | Bajo | A | E/A |
| hardware.hibernacion | Hibernacion | Custom Hibernate: powercfg /hibernate off when HKLM\SYSTEM\CurrentControlSet\Control\Power\HibernateEnabled=1 | powercfg /hibernate on, only if it was on | Medio | A | - |
| interfaz.explorer-inicio | Panel del Explorador sin Inicio | HKCU\Software\Classes\CLSID\{f874310e-b6b7-47dc-bc84-b9e6b38f5903}\System.IsPinnedToNameSpaceTree=0:D | delete | Bajo | W | - |
| interfaz.inicio-nube | Inicio sin archivos de la nube | HKCU\CV\Explorer\ShowCloudFilesInQuickAccess=0:D | 1 | Bajo | A | - |
| interfaz.unidades-duplicadas | Sin unidades extraibles duplicadas | Custom DupDrives: delete key HKLM\CV\Explorer\Desktop\NameSpace\DelegateFolders\{F5FB2C77-0E2F-4A16-A381-3E560C68BC83} (64-bit view only, as W) | recreate it with (Default)="Removable Drives" | Bajo | W | - |
| interfaz.mouse-precision | Sin aceleracion del mouse | HKCU\Control Panel\Mouse\MouseSpeed="0":S, MouseThreshold1="0":S, MouseThreshold2="0":S | "1", "6", "10" | Bajo | W | - |
| interfaz.sticky-keys | Sin aviso de Teclas especiales | HKCU\Control Panel\Accessibility\StickyKeys\Flags="506":S | "510" | Bajo | W | - |

## Dropped on purpose (do not add)
Security or attestation (DeviceHealthAttestation), driver/kernel services (GpuEnergyDrv), driver coinstallers, Mail PreventRun, ms-gamebar protocol keys, Siuf period deletion, Settings banner ActivatableClassId, PushToInstall, StartExperiencesApp, WSAIFabricSvc, context-menu handler key deletion, SettingSync user groups, event-log changes.
