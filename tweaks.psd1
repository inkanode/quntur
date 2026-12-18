# Quntur tweak catalog (formerly Windows Guardian). Data only: no scriptblocks or variables.
# Appx: Image=$false means the provisioning image is left alone (only the installed package is touched).
@{
  Version    = 1
  Categories = @(
    @{ Id = 'privacidad'; Name = 'Privacidad y telemetría'; Icon = 0xE72E }
    @{ Id = 'ia'; Name = 'Inteligencia artificial'; Icon = 0xE99A }
    @{ Id = 'publicidad'; Name = 'Publicidad y sugerencias'; Icon = 0xE789 }
    @{ Id = 'apps'; Name = 'Apps innecesarias'; Icon = 0xE71D }
    @{ Id = 'edge'; Name = 'Microsoft Edge'; Icon = 0xE774 }
    @{ Id = 'xbox'; Name = 'Xbox y juegos'; Icon = 0xE7FC }
    @{ Id = 'hardware'; Name = 'Hardware'; Icon = 0xE950 }
    @{ Id = 'sistema'; Name = 'Sistema'; Icon = 0xE770 }
    @{ Id = 'navegadores'; Name = 'Otros navegadores'; Icon = 0xE909 }
    @{ Id = 'interfaz'; Name = 'Interfaz'; Icon = 0xE771 }
  )
  Tweaks     = @(
    @{
      Id = 'telemetria.politicas'; Category = 'privacidad'
      Name = 'Políticas de telemetría y diagnóstico'
      Detail = 'Pide a Windows que envíe a Microsoft solo lo mínimo: sin nombre del equipo, sin informes de errores y sin datos de escritura a mano.'
      Risk = 'Bajo'; Source = 'Guardian'; Profiles = @('Seguro', 'Equilibrado', 'Agresivo'); Group = $null; Restart = 'Reboot'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection'; Name = 'AllowTelemetry'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection'; Name = 'AllowDeviceNameInTelemetry'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection'; Name = 'DoNotShowFeedbackNotifications'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection'; Name = 'LimitDiagnosticLogCollection'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection'; Name = 'LimitDumpCollection'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection'; Name = 'DisableOneSettingsDownloads'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppCompat'; Name = 'AITEnable'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppCompat'; Name = 'DisableInventory'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppCompat'; Name = 'DisableUAR'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Error Reporting'; Name = 'Disabled'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\TabletPC'; Name = 'PreventHandwritingDataSharing'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\InputPersonalization'; Name = 'AllowInputPersonalization'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Siuf\Rules'; Name = 'NumberOfSIUFInPeriod'; Value = 0; Default = $null }
      )
    }
    @{
      Id = 'telemetria.servicios'; Category = 'privacidad'
      Name = 'Servicios de telemetría'
      Detail = 'Apaga los servicios que recogen y envían datos de uso (DiagTrack, dmwappushservice y el de informes de errores).'
      Risk = 'Bajo'; Source = 'Guardian'; Profiles = @('Seguro', 'Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Service'; Name = 'DiagTrack'; Start = 'Disabled'; Default = 'Automatic' }
        @{ Type = 'Service'; Name = 'dmwappushservice'; Start = 'Disabled'; Default = 'Manual' }
        @{ Type = 'Service'; Name = 'whesvc'; Start = 'Disabled'; Default = 'Manual' }
      )
    }
    @{
      Id = 'telemetria.tareas'; Category = 'privacidad'
      Name = 'Tareas programadas de telemetría'
      Detail = 'Desactiva las tareas automáticas que recopilan datos de uso y compatibilidad. Las de compatibilidad de Flighting (ReconcileFeatures, SafeguardsReconciliation) se dejan a propósito.'
      Risk = 'Bajo'; Source = 'Guardian'; Profiles = @('Seguro', 'Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Task'; Path = '\Microsoft\Windows\Application Experience\'; Name = 'MareBackup'; State = 'Disabled' }
        @{ Type = 'Task'; Path = '\Microsoft\Windows\Application Experience\'; Name = 'Microsoft Compatibility Appraiser'; State = 'Disabled' }
        @{ Type = 'Task'; Path = '\Microsoft\Windows\Application Experience\'; Name = 'Microsoft Compatibility Appraiser Exp'; State = 'Disabled' }
        @{ Type = 'Task'; Path = '\Microsoft\Windows\Application Experience\'; Name = 'ProgramDataUpdater'; State = 'Disabled' }
        @{ Type = 'Task'; Path = '\Microsoft\Windows\Application Experience\'; Name = 'StartupAppTask'; State = 'Disabled' }
        @{ Type = 'Task'; Path = '\Microsoft\Windows\Autochk\'; Name = 'Proxy'; State = 'Disabled' }
        @{ Type = 'Task'; Path = '\Microsoft\Windows\CloudExperienceHost\'; Name = 'CreateObjectTask'; State = 'Disabled' }
        @{ Type = 'Task'; Path = '\Microsoft\Windows\Customer Experience Improvement Program\'; Name = 'Consolidator'; State = 'Disabled' }
        @{ Type = 'Task'; Path = '\Microsoft\Windows\Customer Experience Improvement Program\'; Name = 'UsbCeip'; State = 'Disabled' }
        @{ Type = 'Task'; Path = '\Microsoft\Windows\DiskDiagnostic\'; Name = 'Microsoft-Windows-DiskDiagnosticDataCollector'; State = 'Disabled' }
        @{ Type = 'Task'; Path = '\Microsoft\Windows\Feedback\Siuf\'; Name = 'DmClient'; State = 'Disabled' }
        @{ Type = 'Task'; Path = '\Microsoft\Windows\Feedback\Siuf\'; Name = 'DmClientOnScenarioDownload'; State = 'Disabled' }
        @{ Type = 'Task'; Path = '\Microsoft\Windows\Flighting\FeatureConfig\'; Name = 'GovernedFeatureUsageProcessing'; State = 'Disabled' }
        @{ Type = 'Task'; Path = '\Microsoft\Windows\Flighting\FeatureConfig\'; Name = 'UsageDataFlushing'; State = 'Disabled' }
        @{ Type = 'Task'; Path = '\Microsoft\Windows\Flighting\FeatureConfig\'; Name = 'UsageDataReceiver'; State = 'Disabled' }
        @{ Type = 'Task'; Path = '\Microsoft\Windows\Flighting\FeatureConfig\'; Name = 'UsageDataReporting'; State = 'Disabled' }
        @{ Type = 'Task'; Path = '\Microsoft\Windows\Maps\'; Name = 'MapsToastTask'; State = 'Disabled' }
        @{ Type = 'Task'; Path = '\Microsoft\Windows\Maps\'; Name = 'MapsUpdateTask'; State = 'Disabled' }
        @{ Type = 'Task'; Path = '\Microsoft\Windows\Windows Error Reporting\'; Name = 'QueueReporting'; State = 'Disabled' }
      )
    }
    @{
      Id = 'actividad.historial'; Category = 'privacidad'
      Name = 'Historial de actividad'
      Detail = 'Evita que Windows registre y suba a Microsoft lo que haces en el equipo (cronología de actividad).'
      Risk = 'Bajo'; Source = 'Guardian'; Profiles = @('Seguro', 'Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\System'; Name = 'EnableActivityFeed'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\System'; Name = 'PublishUserActivities'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\System'; Name = 'UploadUserActivities'; Value = 0; Default = $null }
      )
    }
    @{
      Id = 'publicidad.id'; Category = 'publicidad'
      Name = 'Identificador de publicidad'
      Detail = 'Quita el identificador que usan las apps para mostrarte anuncios a tu medida y las experiencias personalizadas basadas en tus datos.'
      Risk = 'Bajo'; Source = 'Guardian'; Profiles = @('Seguro', 'Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\AdvertisingInfo'; Name = 'DisabledByGroupPolicy'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo'; Name = 'Enabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Privacy'; Name = 'TailoredExperiencesWithDiagnosticDataEnabled'; Value = 0; Default = $null }
      )
    }
    @{
      Id = 'ia.copilot'; Category = 'ia'
      Name = 'Copilot'
      Detail = 'Desactiva Copilot en Windows y quita sus apps, para que no aparezca el asistente en la barra ni en el sistema.'
      Risk = 'Bajo'; Source = 'Guardian'; Profiles = @('Seguro', 'Equilibrado', 'Agresivo'); Group = $null; Restart = 'Explorer'; Reversible = $false
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsCopilot'; Name = 'TurnOffWindowsCopilot'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Policies\Microsoft\Windows\WindowsCopilot'; Name = 'TurnOffWindowsCopilot'; Value = 1; Default = $null }
        @{ Type = 'Appx'; Name = 'Microsoft.Copilot'; State = 'Absent'; StoreId = $null }
        @{ Type = 'Appx'; Name = 'Microsoft.Windows.Ai.Copilot.Provider'; State = 'Absent'; StoreId = $null }
      )
    }
    @{
      Id = 'ia.recall'; Category = 'ia'
      Name = 'Recall y análisis con IA'
      Detail = 'Impide que Windows analice tu actividad con IA, guarde capturas de lo que haces (Recall) o sugiera acciones sobre la pantalla (Click to Do).'
      Risk = 'Bajo'; Source = 'Guardian'; Profiles = @('Seguro', 'Equilibrado', 'Agresivo'); Group = $null; Restart = 'Reboot'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsAI'; Name = 'DisableAIDataAnalysis'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsAI'; Name = 'AllowRecallEnablement'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsAI'; Name = 'DisableClickToDo'; Value = 1; Default = $null }
      )
    }
    @{
      Id = 'publicidad.sugerencias'; Category = 'publicidad'
      Name = 'Sugerencias, apps patrocinadas y anuncios'
      Detail = 'Apaga las sugerencias en Inicio y Configuración, las apps que Windows instala solo, los fondos de bloqueo con anuncios y los avisos de ofertas.'
      Risk = 'Bajo'; Source = 'Guardian'; Profiles = @('Seguro', 'Equilibrado', 'Agresivo'); Group = $null; Restart = 'Explorer'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent'; Name = 'DisableWindowsConsumerFeatures'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent'; Name = 'DisableSoftLanding'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent'; Name = 'DisableCloudOptimizedContent'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent'; Name = 'DisableConsumerAccountStateContent'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'; Name = 'ContentDeliveryAllowed'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'; Name = 'FeatureManagementEnabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'; Name = 'OemPreInstalledAppsEnabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'; Name = 'PreInstalledAppsEnabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'; Name = 'PreInstalledAppsEverEnabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'; Name = 'SilentInstalledAppsEnabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'; Name = 'SoftLandingEnabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'; Name = 'SystemPaneSuggestionsEnabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'; Name = 'RotatingLockScreenEnabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'; Name = 'RotatingLockScreenOverlayEnabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'; Name = 'SubscribedContent-310093Enabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'; Name = 'SubscribedContent-338387Enabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'; Name = 'SubscribedContent-338388Enabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'; Name = 'SubscribedContent-338389Enabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'; Name = 'SubscribedContent-338393Enabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'; Name = 'SubscribedContent-353694Enabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'; Name = 'SubscribedContent-353696Enabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'; Name = 'SubscribedContent-353698Enabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'Start_IrisRecommendations'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'ShowSyncProviderNotifications'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\UserProfileEngagement'; Name = 'ScoobeSystemSettingEnabled'; Value = 0; Default = $null }
      )
    }
    @{
      Id = 'publicidad.widgets'; Category = 'publicidad'
      Name = 'Widgets y noticias'
      Detail = 'Quita el panel de Widgets y sus noticias de la barra de tareas, junto con el componente que lo alimenta.'
      Risk = 'Bajo'; Source = 'Guardian'; Profiles = @('Seguro', 'Equilibrado', 'Agresivo'); Group = $null; Restart = 'Explorer'; Reversible = $false
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Dsh'; Name = 'AllowNewsAndInterests'; Value = 0; Default = $null }
        @{ Type = 'Appx'; Name = 'MicrosoftWindows.Client.WebExperience'; State = 'Absent'; StoreId = $null }
      )
    }
    @{
      Id = 'busqueda.web'; Category = 'publicidad'
      Name = 'Búsqueda web en el menú Inicio'
      Detail = 'La búsqueda de Windows deja de mandar lo que escribes a Bing y deja de mostrar sugerencias de internet; solo busca en tu equipo.'
      Risk = 'Bajo'; Source = 'Guardian'; Profiles = @('Seguro', 'Equilibrado', 'Agresivo'); Group = $null; Restart = 'Explorer'; Reversible = $false
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search'; Name = 'AllowCortana'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search'; Name = 'DisableWebSearch'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search'; Name = 'ConnectedSearchUseWeb'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Policies\Microsoft\Windows\Explorer'; Name = 'DisableSearchBoxSuggestions'; Value = 1; Default = $null }
        @{ Type = 'Appx'; Name = 'Microsoft.BingSearch'; State = 'Absent'; StoreId = $null }
      )
    }
    @{
      Id = 'apps.bing'; Category = 'apps'
      Name = 'Noticias y El Tiempo (Bing)'
      Detail = 'Quita las apps de Noticias y El Tiempo de Microsoft, que muestran contenido patrocinado.'
      Risk = 'Bajo'; Source = 'Guardian'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $false
      Actions = @(
        @{ Type = 'Appx'; Name = 'Microsoft.BingNews'; State = 'Absent'; StoreId = $null }
        @{ Type = 'Appx'; Name = 'Microsoft.BingWeather'; State = 'Absent'; StoreId = $null }
      )
    }
    @{
      Id = 'apps.office'; Category = 'apps'
      Name = 'Office, Correo, Tareas y Contactos'
      Detail = 'Quita el acceso de Office, el nuevo Outlook, Correo y Calendario, Microsoft To Do y Contactos, que se instalan sin que los pidas.'
      Risk = 'Bajo'; Source = 'Guardian'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $false
      Actions = @(
        @{ Type = 'Appx'; Name = 'Microsoft.MicrosoftOfficeHub'; State = 'Absent'; StoreId = $null }
        @{ Type = 'Appx'; Name = 'Microsoft.OutlookForWindows'; State = 'Absent'; StoreId = $null }
        @{ Type = 'Appx'; Name = 'microsoft.windowscommunicationsapps'; State = 'Absent'; StoreId = $null }
        @{ Type = 'Appx'; Name = 'Microsoft.Todos'; State = 'Absent'; StoreId = $null }
        @{ Type = 'Appx'; Name = 'Microsoft.People'; State = 'Absent'; StoreId = $null }
      )
    }
    @{
      Id = 'apps.multimedia'; Category = 'apps'
      Name = 'Música, Películas y Clipchamp'
      Detail = 'Quita Groove Música, Películas y TV y el editor de vídeo Clipchamp.'
      Risk = 'Bajo'; Source = 'Guardian'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $false
      Actions = @(
        @{ Type = 'Appx'; Name = 'Microsoft.ZuneMusic'; State = 'Absent'; StoreId = $null }
        @{ Type = 'Appx'; Name = 'Microsoft.ZuneVideo'; State = 'Absent'; StoreId = $null }
        @{ Type = 'Appx'; Name = 'Clipchamp.Clipchamp'; State = 'Absent'; StoreId = $null }
      )
    }
    @{
      Id = 'apps.telefono'; Category = 'apps'
      Name = 'Vincular con el teléfono'
      Detail = 'Quita Vincular con el móvil y la función de dispositivos cruzados, que ofrecen conectar tu teléfono a Windows.'
      Risk = 'Bajo'; Source = 'Guardian'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $false
      Actions = @(
        @{ Type = 'Appx'; Name = 'MicrosoftWindows.CrossDevice'; State = 'Absent'; StoreId = $null }
        @{ Type = 'Appx'; Name = 'Microsoft.YourPhone'; State = 'Absent'; StoreId = $null }
      )
    }
    @{
      Id = 'apps.teams'; Category = 'apps'
      Name = 'Microsoft Teams'
      Detail = 'Quita el Teams personal que viene preinstalado y se abre solo.'
      Risk = 'Bajo'; Source = 'Guardian'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $false
      Actions = @(
        @{ Type = 'Appx'; Name = 'MicrosoftTeams'; State = 'Absent'; StoreId = $null }
        @{ Type = 'Appx'; Name = 'MSTeams'; State = 'Absent'; StoreId = $null }
      )
    }
    @{
      Id = 'apps.extras'; Category = 'apps'
      Name = 'Otras apps que casi nadie usa'
      Detail = 'Quita Obtener ayuda, Introducción, Centro de opiniones, Mapas, Solitario, Power Automate, Dev Home, Asistencia rápida y la app 549981C3F5F10 (Cortana).'
      Risk = 'Bajo'; Source = 'Guardian'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $false
      Actions = @(
        @{ Type = 'Appx'; Name = 'Microsoft.GetHelp'; State = 'Absent'; StoreId = $null }
        @{ Type = 'Appx'; Name = 'Microsoft.Getstarted'; State = 'Absent'; StoreId = $null }
        @{ Type = 'Appx'; Name = 'Microsoft.WindowsFeedbackHub'; State = 'Absent'; StoreId = $null }
        @{ Type = 'Appx'; Name = 'Microsoft.WindowsMaps'; State = 'Absent'; StoreId = $null }
        @{ Type = 'Appx'; Name = 'Microsoft.MicrosoftSolitaireCollection'; State = 'Absent'; StoreId = $null }
        @{ Type = 'Appx'; Name = 'Microsoft.PowerAutomateDesktop'; State = 'Absent'; StoreId = $null }
        @{ Type = 'Appx'; Name = 'Microsoft.Windows.DevHome'; State = 'Absent'; StoreId = $null }
        @{ Type = 'Appx'; Name = 'MicrosoftCorporationII.QuickAssist'; State = 'Absent'; StoreId = $null }
        @{ Type = 'Appx'; Name = 'Microsoft.549981C3F5F10'; State = 'Absent'; StoreId = $null }
      )
    }
    @{
      Id = 'apps.onedrive'; Category = 'apps'
      Name = 'Quitar OneDrive'
      Detail = 'Desinstala OneDrive y evita que vuelva a sincronizar. Windows lo reinstala tras las actualizaciones: se quita de nuevo en cada revisión. Tus archivos locales no se tocan.'
      Risk = 'Bajo'; Source = 'Guardian'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\OneDrive'; Name = 'DisableFileSyncNGSC'; Value = 1; Default = $null }
        @{ Type = 'Custom'; Handler = 'OneDriveRemove' }
      )
    }
    @{
      Id = 'edge.bloqueo'; Category = 'edge'
      Name = 'Impedir que Edge se reinstale'
      Detail = 'Evita que el actualizador de Edge vuelva a instalarlo o a crear accesos directos. WebView2 sigue actualizándose.'
      Risk = 'Bajo'; Source = 'Guardian'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\EdgeUpdate'; Name = 'Install{56EB18F8-B008-4CBD-B6D2-8C97FE7E9062}'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\EdgeUpdate'; Name = 'CreateDesktopShortcut{56EB18F8-B008-4CBD-B6D2-8C97FE7E9062}'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\EdgeUpdate'; Name = 'DoNotUpdateToEdgeWithChromium'; Value = 1; Default = $null }
      )
    }
    @{
      Id = 'edge.quitar'; Category = 'edge'
      Name = 'Desinstalar Edge'
      Detail = 'Desinstala Microsoft Edge con su propio desinstalador. Microsoft puede bloquearlo fuera de la UE; WebView2 no se toca.'
      Risk = 'Alto'; Source = 'Guardian'; Profiles = @('Agresivo'); Group = $null; Restart = 'None'; Reversible = $false
      Actions = @(
        @{ Type = 'Custom'; Handler = 'EdgeRemove' }
      )
    }
    @{
      Id = 'xbox.app'; Category = 'xbox'
      Name = 'App Xbox y barra de juegos'
      Detail = 'Quita la app Xbox y la barra de juegos (Game Bar), que se abre con Win+G y consume recursos.'
      Risk = 'Bajo'; Source = 'Guardian'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $false
      Actions = @(
        @{ Type = 'Appx'; Name = 'Microsoft.GamingApp'; State = 'Absent'; StoreId = $null }
        @{ Type = 'Appx'; Name = 'Microsoft.XboxGamingOverlay'; State = 'Absent'; StoreId = $null }
      )
    }
    @{
      Id = 'xbox.minimo'; Category = 'xbox'
      Name = 'Xbox mínimo para juegos'
      Detail = 'Deja solo lo que piden Halo, Minecraft y otros juegos con cuenta Xbox: inicio de sesión, licencias, guardado en la nube y multijugador. XboxService nunca se toca.'
      Risk = 'Bajo'; Source = 'Guardian'; Profiles = @(); Group = 'xbox'; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Appx'; Name = 'Microsoft.XboxIdentityProvider'; State = 'Present'; StoreId = '9WZDNCRD1HKW' }
        @{ Type = 'Appx'; Name = 'Microsoft.Xbox.TCUI'; State = 'Present'; StoreId = '9NKNC0LD5NN6' }
        @{ Type = 'Appx'; Name = 'Microsoft.GamingServices'; State = 'Present'; StoreId = '9MWPM2CQNLHN' }
        @{ Type = 'Service'; Name = 'XblAuthManager'; Start = 'Manual'; Default = 'Manual' }
        @{ Type = 'Service'; Name = 'XblGameSave'; Start = 'Manual'; Default = 'Manual' }
        @{ Type = 'Service'; Name = 'XboxNetApiSvc'; Start = 'Manual'; Default = 'Manual' }
      )
    }
    @{
      Id = 'xbox.quitado'; Category = 'xbox'
      Name = 'Quitar todo lo de Xbox'
      Detail = 'Quita los componentes de Xbox (inicio de sesión, licencias de juegos) y apaga sus servicios. Algunos juegos con cuenta Xbox pueden dejar de iniciar sesión.'
      Risk = 'Medio'; Source = 'Guardian'; Profiles = @('Equilibrado', 'Agresivo'); Group = 'xbox'; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Appx'; Name = 'Microsoft.XboxIdentityProvider'; State = 'Absent'; StoreId = '9WZDNCRD1HKW'; Image = $false }
        @{ Type = 'Appx'; Name = 'Microsoft.Xbox.TCUI'; State = 'Absent'; StoreId = '9NKNC0LD5NN6'; Image = $false }
        @{ Type = 'Appx'; Name = 'Microsoft.GamingServices'; State = 'Absent'; StoreId = '9MWPM2CQNLHN'; Image = $false }
        @{ Type = 'Service'; Name = 'XblAuthManager'; Start = 'Disabled'; Default = 'Manual' }
        @{ Type = 'Service'; Name = 'XblGameSave'; Start = 'Disabled'; Default = 'Manual' }
        @{ Type = 'Service'; Name = 'XboxNetApiSvc'; Start = 'Disabled'; Default = 'Manual' }
      )
    }
    @{
      Id = 'hardware.igpu'; Category = 'hardware'
      Name = 'Apagar la gráfica integrada'
      Detail = 'Si hay una gráfica dedicada mejor, apaga la integrada del procesador para ahorrar energía. Nunca se apaga si tiene un monitor conectado.'
      Risk = 'Medio'; Source = 'Guardian'; Profiles = @('Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Custom'; Handler = 'IGpu' }
      )
    }
    @{
      Id = 'privacidad.diagnostico-extra'; Category = 'privacidad'
      Name = 'Trazas de diagnóstico adicionales'
      Detail = 'Apaga el registro de diagnóstico en segundo plano y el programa de mejora de la experiencia (CEIP).'
      Risk = 'Bajo'; Source = 'AtlasOS'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'Reboot'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Diagnostics\DiagTrack\EventTranscriptKey'; Name = 'EnableEventTranscript'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Diagnostics\DiagTrack\EventTranscriptKey'; Name = 'MiniTraceSlotEnabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SYSTEM\CurrentControlSet\Control\WMI\Autologger\Diagtrack-Listener'; Name = 'Start'; Value = 0; Default = 1 }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\SQMClient\Windows'; Name = 'CEIPEnable'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\AppV\CEIP'; Name = 'CEIPEnable'; Value = 0; Default = $null }
      )
    }
    @{
      Id = 'privacidad.errores-extra'; Category = 'privacidad'
      Name = 'Informe de errores completo'
      Detail = 'Windows deja de preparar y enviar informes de errores y apaga sus dos servicios.'
      Risk = 'Bajo'; Source = 'Win11Debloat, AtlasOS'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Error Reporting'; Name = 'DontShowUI'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Error Reporting'; Name = 'LoggingDisabled'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Error Reporting'; Name = 'DontSendAdditionalData'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Policies\Microsoft\Windows\Windows Error Reporting'; Name = 'Disabled'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\PCHealth\ErrorReporting'; Name = 'DoReport'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\PCHealth\ErrorReporting'; Name = 'ShowUI'; Value = 0; Default = $null }
        @{ Type = 'Service'; Name = 'WerSvc'; Start = 'Disabled'; Default = 'Manual' }
        @{ Type = 'Service'; Name = 'wercplsupport'; Start = 'Disabled'; Default = 'Manual' }
      )
    }
    @{
      Id = 'privacidad.pca'; Category = 'privacidad'
      Name = 'Asistente de compatibilidad de programas'
      Detail = 'Deja de vigilar los programas que instalas para avisarte de problemas de compatibilidad.'
      Risk = 'Bajo'; Source = 'AtlasOS'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppCompat'; Name = 'DisablePCA'; Value = 1; Default = $null }
        @{ Type = 'Service'; Name = 'PcaSvc'; Start = 'Disabled'; Default = 'Manual' }
        @{ Type = 'Task'; Path = '\Microsoft\Windows\Application Experience\'; Name = 'PcaPatchDbTask'; State = 'Disabled' }
      )
    }
    @{
      Id = 'privacidad.experimentacion'; Category = 'privacidad'
      Name = 'Sin experimentos de Microsoft'
      Detail = 'Microsoft no puede activar funciones de prueba en tu equipo para medir cómo las usas.'
      Risk = 'Bajo'; Source = 'AtlasOS'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\PolicyManager\default\System\AllowExperimentation'; Name = 'value'; Value = 0; Default = $null }
      )
    }
    @{
      Id = 'privacidad.voz'; Category = 'privacidad'
      Name = 'Reconocimiento de voz en línea'
      Detail = 'Tu voz no se envía a Microsoft para reconocerla y no se descargan modelos de voz nuevos.'
      Risk = 'Bajo'; Source = 'Win11Debloat, tiny11, AtlasOS'; Profiles = @('Seguro', 'Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Speech_OneCore\Settings\OnlineSpeechPrivacy'; Name = 'HasAccepted'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Speech'; Name = 'AllowSpeechModelUpdate'; Value = 0; Default = $null }
      )
    }
    @{
      Id = 'privacidad.entrada'; Category = 'privacidad'
      Name = 'Personalización de escritura'
      Detail = 'Windows deja de aprender de lo que escribes y dibujas, y no recoge tus contactos para el teclado.'
      Risk = 'Bajo'; Source = 'Win11Debloat, tiny11, AtlasOS'; Profiles = @('Seguro', 'Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\InputPersonalization'; Name = 'RestrictImplicitInkCollection'; Value = 1; Default = 0 }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\InputPersonalization'; Name = 'RestrictImplicitTextCollection'; Value = 1; Default = 0 }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\InputPersonalization\TrainedDataStore'; Name = 'HarvestContacts'; Value = 0; Default = 1 }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Personalization\Settings'; Name = 'AcceptedPrivacyPolicy'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Input\TIPC'; Name = 'Enabled'; Value = 0; Default = 1 }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Input\Settings'; Name = 'InsightsEnabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\HandwritingErrorReports'; Name = 'PreventHandwritingErrorReports'; Value = 1; Default = $null }
      )
    }
    @{
      Id = 'privacidad.idioma-web'; Category = 'privacidad'
      Name = 'Idiomas ocultos a los sitios web'
      Detail = 'Los sitios web no pueden leer tu lista de idiomas para mostrarte contenido local.'
      Risk = 'Bajo'; Source = 'Win11Debloat, AtlasOS'; Profiles = @('Seguro', 'Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Control Panel\International\User Profile'; Name = 'HttpAcceptLanguageOptOut'; Value = 1; Default = 0 }
      )
    }
    @{
      Id = 'privacidad.recientes'; Category = 'privacidad'
      Name = 'Sin historial de recientes'
      Detail = 'Inicio y el Explorador dejan de mostrar las apps y archivos que usaste hace poco.'
      Risk = 'Medio'; Source = 'Win11Debloat, AtlasOS'; Profiles = @('Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'Start_TrackProgs'; Value = 0; Default = 1 }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'Start_TrackDocs'; Value = 0; Default = 1 }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer'; Name = 'ShowFrequent'; Value = 0; Default = 1 }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer'; Name = 'ShowRecent'; Value = 0; Default = 1 }
      )
    }
    @{
      Id = 'privacidad.sincronizacion'; Category = 'privacidad'
      Name = 'Sincronización de ajustes de Windows'
      Detail = 'Tu tema, contraseñas y preferencias dejan de copiarse a la nube con tu cuenta Microsoft.'
      Risk = 'Medio'; Source = 'AtlasOS'; Profiles = @('Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\SettingSync'; Name = 'DisableSettingSync'; Value = 2; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\SettingSync'; Name = 'DisableSettingSyncUserOverride'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\SettingSync'; Name = 'DisableSyncOnPaidNetwork'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Messaging'; Name = 'AllowMessageSync'; Value = 0; Default = $null }
      )
    }
    @{
      Id = 'privacidad.ubicacion'; Category = 'privacidad'
      Name = 'Servicios de ubicación'
      Detail = 'Apaga la ubicación del equipo. El tiempo y los mapas pedirán tu ciudad a mano.'
      Risk = 'Medio'; Source = 'Win11Debloat, AtlasOS'; Profiles = @('Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\LocationAndSensors'; Name = 'DisableLocation'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search'; Name = 'AllowSearchToUseLocation'; Value = 0; Default = $null }
      )
    }
    @{
      Id = 'privacidad.buscar-dispositivo'; Category = 'privacidad'
      Name = 'Buscar mi dispositivo'
      Detail = 'Microsoft deja de guardar dónde está tu equipo. No podrás ubicarlo si lo pierdes.'
      Risk = 'Medio'; Source = 'Win11Debloat'; Profiles = @('Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\FindMyDevice'; Name = 'AllowFindMyDevice'; Value = 0; Default = $null }
      )
    }
    @{
      Id = 'privacidad.consentimiento-apps'; Category = 'privacidad'
      Name = 'Apps sin acceso a diagnóstico y cuenta'
      Detail = 'Las apps de la Store no pueden leer los diagnósticos de otras apps ni tu nombre y foto de cuenta.'
      Risk = 'Medio'; Source = 'AtlasOS'; Profiles = @('Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\appDiagnostics'; Name = 'Value'; Kind = 'String'; Value = 'Deny'; Default = 'Allow' }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\userAccountInformation'; Name = 'Value'; Kind = 'String'; Value = 'Deny'; Default = 'Allow' }
      )
    }
    @{
      Id = 'privacidad.servicios-extra'; Category = 'privacidad'
      Name = 'Recolector de diagnósticos'
      Detail = 'Apaga el servicio que reúne datos de diagnóstico para herramientas de análisis.'
      Risk = 'Bajo'; Source = 'AtlasOS'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Service'; Name = 'diagnosticshub.standardcollector.service'; Start = 'Disabled'; Default = 'Manual' }
      )
    }
    @{
      Id = 'ia.recall-usuario'; Category = 'ia'
      Name = 'Recall y Click to Do para tu usuario'
      Detail = 'Refuerza el bloqueo de Recall y Click to Do también en tu cuenta, no solo en el equipo.'
      Risk = 'Bajo'; Source = 'Win11Debloat, AtlasOS'; Profiles = @('Seguro', 'Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Policies\Microsoft\Windows\WindowsAI'; Name = 'DisableAIDataAnalysis'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Policies\Microsoft\Windows\WindowsAI'; Name = 'DisableClickToDo'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsAI'; Name = 'TurnOffSavingSnapshots'; Value = 1; Default = $null }
      )
    }
    @{
      Id = 'ia.paint'; Category = 'ia'
      Name = 'IA de Paint'
      Detail = 'Quita de Paint Cocreator, Image Creator, el relleno y el borrado generativos y el quitar fondo.'
      Risk = 'Bajo'; Source = 'Win11Debloat'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true; Requires = 'Paint'
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Paint'; Name = 'DisableCocreator'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Paint'; Name = 'DisableGenerativeFill'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Paint'; Name = 'DisableImageCreator'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Paint'; Name = 'DisableGenerativeErase'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Paint'; Name = 'DisableRemoveBackground'; Value = 1; Default = $null }
      )
    }
    @{
      Id = 'ia.notepad'; Category = 'ia'
      Name = 'IA del Bloc de notas'
      Detail = 'Quita del Bloc de notas las funciones de IA para resumir y reescribir texto.'
      Risk = 'Bajo'; Source = 'Win11Debloat'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true; Requires = 'Notepad'
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\WindowsNotepad'; Name = 'DisableAIFeatures'; Value = 1; Default = $null }
      )
    }
    @{
      Id = 'publicidad.spotlight'; Category = 'publicidad'
      Name = 'Windows Spotlight y sugerencias de terceros'
      Detail = 'Sin fondos de Spotlight con enlaces, consejos en la pantalla de bloqueo ni sugerencias de otras empresas.'
      Risk = 'Bajo'; Source = 'Win11Debloat, AtlasOS'; Profiles = @('Seguro', 'Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Policies\Microsoft\Windows\CloudContent'; Name = 'DisableWindowsSpotlightFeatures'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Policies\Microsoft\Windows\CloudContent'; Name = 'DisableWindowsSpotlightWindowsWelcomeExperience'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Policies\Microsoft\Windows\CloudContent'; Name = 'DisableWindowsSpotlightOnActionCenter'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Policies\Microsoft\Windows\CloudContent'; Name = 'DisableWindowsSpotlightOnSettings'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Policies\Microsoft\Windows\CloudContent'; Name = 'DisableThirdPartySuggestions'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Policies\Microsoft\Windows\CloudContent'; Name = 'DisableSpotlightCollectionOnDesktop'; Value = 1; Default = $null }
      )
    }
    @{
      Id = 'publicidad.inicio-recomendado'; Category = 'publicidad'
      Name = 'Inicio sin Recomendados'
      Detail = 'Oculta la sección Recomendados de Inicio, con sus sitios y apps recién instaladas.'
      Risk = 'Medio'; Source = 'Win11Debloat, AtlasOS'; Profiles = @('Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Policies\Microsoft\Windows\Explorer'; Name = 'HideRecommendedSection'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Explorer'; Name = 'HideRecommendedPersonalizedSites'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Explorer'; Name = 'HideRecentlyAddedApps'; Value = 1; Default = $null }
      )
    }
    @{
      Id = 'publicidad.avisos-sugeridos'; Category = 'publicidad'
      Name = 'Avisos promocionales'
      Detail = 'Sin notificaciones sugeridas, invitaciones a usar el teléfono ni avisos de tu cuenta Microsoft en Inicio.'
      Risk = 'Bajo'; Source = 'Win11Debloat, AtlasOS'; Profiles = @('Seguro', 'Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Notifications\Settings\Windows.SystemToast.Suggested'; Name = 'Enabled'; Value = 0; Default = 1 }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Mobility'; Name = 'OptedIn'; Value = 0; Default = 1 }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\SystemSettings\AccountNotifications'; Name = 'EnableAccountNotifications'; Value = 0; Default = 1 }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'Start_AccountNotifications'; Value = 0; Default = 1 }
      )
    }
    @{
      Id = 'publicidad.telefono-inicio'; Category = 'publicidad'
      Name = 'Vincular teléfono en Inicio'
      Detail = 'Quita el panel de Vincular teléfono que aparece junto al menú Inicio.'
      Risk = 'Bajo'; Source = 'Win11Debloat'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Start\Companions\Microsoft.YourPhone_8wekyb3d8bbwe'; Name = 'IsEnabled'; Value = 0; Default = 1 }
      )
    }
    @{
      Id = 'publicidad.lapiz'; Category = 'publicidad'
      Name = 'Sugerencias del lápiz'
      Detail = 'El área de trabajo del lápiz deja de sugerirte apps de la Store.'
      Risk = 'Bajo'; Source = 'AtlasOS'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\PenWorkspace'; Name = 'PenWorkspaceAppSuggestionsEnabled'; Value = 0; Default = 1 }
      )
    }
    @{
      Id = 'edge.ia'; Category = 'edge'
      Name = 'IA y barra lateral de Edge'
      Detail = 'Apaga Copilot, la barra lateral y las funciones de IA de Edge que leen tus páginas e historial.'
      Risk = 'Bajo'; Source = 'Win11Debloat, tiny11'; Profiles = @('Seguro', 'Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true; Requires = 'Edge'
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'CopilotCDPPageContext'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'CopilotPageContext'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'HubsSidebarEnabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'Microsoft365CopilotChatIconEnabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'EdgeHistoryAISearchEnabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'ComposeInlineEnabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'NewTabPageBingChatEnabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'BuiltInAIAPIsEnabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'ShareBrowsingHistoryWithCopilotSearchAllowed'; Value = 0; Default = $null }
      )
    }
    @{
      Id = 'edge.anuncios'; Category = 'edge'
      Name = 'Anuncios y sugerencias de Edge'
      Detail = 'Sin noticias en la pestaña nueva, asistente de compras, Rewards ni recomendaciones en Edge.'
      Risk = 'Bajo'; Source = 'Win11Debloat'; Profiles = @('Seguro', 'Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true; Requires = 'Edge'
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'NewTabPageContentEnabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'EdgeShoppingAssistantEnabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'ShowRecommendationsEnabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'ShowMicrosoftRewards'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'SpotlightExperiencesAndRecommendationsEnabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'ShowAcrobatSubscriptionButton'; Value = 0; Default = $null }
      )
    }
    @{
      Id = 'edge.telemetria'; Category = 'edge'
      Name = 'Telemetría y primer inicio de Edge'
      Detail = 'Edge no envía datos de uso ni opiniones y se salta la pantalla de bienvenida.'
      Risk = 'Bajo'; Source = 'Win11Debloat'; Profiles = @('Seguro', 'Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true; Requires = 'Edge'
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'PersonalizationReportingEnabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'DiagnosticData'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'UserFeedbackAllowed'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'HideFirstRunExperience'; Value = 1; Default = $null }
      )
    }
    @{
      Id = 'edge.predeterminado'; Category = 'edge'
      Name = 'Edge deja de pedir ser el predeterminado'
      Detail = 'Edge no insiste en convertirse en tu navegador predeterminado.'
      Risk = 'Bajo'; Source = 'Win11Debloat'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true; Requires = 'Edge'
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'DefaultBrowserSettingEnabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'DefaultBrowserSettingsCampaignEnabled'; Value = 0; Default = $null }
      )
    }
    @{
      Id = 'apps.3d-realidad'; Category = 'apps'
      Name = '3D y Realidad mixta'
      Detail = 'Quita 3D Builder, Visor 3D, Print 3D y el Portal de Realidad mixta, que Microsoft ya dejó de mantener.'
      Risk = 'Bajo'; Source = 'Win11Debloat, tiny11'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $false
      Actions = @(
        @{ Type = 'Appx'; Name = 'Microsoft.3DBuilder'; State = 'Absent'; StoreId = $null }
        @{ Type = 'Appx'; Name = 'Microsoft.Microsoft3DViewer'; State = 'Absent'; StoreId = $null }
        @{ Type = 'Appx'; Name = 'Microsoft.Print3D'; State = 'Absent'; StoreId = $null }
        @{ Type = 'Appx'; Name = 'Microsoft.MixedReality.Portal'; State = 'Absent'; StoreId = '9NG1H8B3ZC7M' }
      )
    }
    @{
      Id = 'apps.bing-extra'; Category = 'apps'
      Name = 'Apps de Bing adicionales'
      Detail = 'Quita las apps de Bing Finanzas (MSN Money), Comida, Salud, Deportes, Traductor y Viajes.'
      Risk = 'Bajo'; Source = 'Win11Debloat'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $false
      Actions = @(
        @{ Type = 'Appx'; Name = 'Microsoft.BingFinance'; State = 'Absent'; StoreId = '9WZDNCRFHV4V' }
        @{ Type = 'Appx'; Name = 'Microsoft.BingFoodAndDrink'; State = 'Absent'; StoreId = $null }
        @{ Type = 'Appx'; Name = 'Microsoft.BingHealthAndFitness'; State = 'Absent'; StoreId = $null }
        @{ Type = 'Appx'; Name = 'Microsoft.BingSports'; State = 'Absent'; StoreId = $null }
        @{ Type = 'Appx'; Name = 'Microsoft.BingTranslator'; State = 'Absent'; StoreId = $null }
        @{ Type = 'Appx'; Name = 'Microsoft.BingTravel'; State = 'Absent'; StoreId = $null }
      )
    }
    @{
      Id = 'apps.skype-mensajes'; Category = 'apps'
      Name = 'Skype, Mensajes y Cartera'
      Detail = 'Quita Skype, Mensajes, Planes móviles y Cartera, apps antiguas de Microsoft. Skype cerró en 2025.'
      Risk = 'Bajo'; Source = 'Win11Debloat, tiny11'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $false
      Actions = @(
        @{ Type = 'Appx'; Name = 'Microsoft.SkypeApp'; State = 'Absent'; StoreId = $null }
        @{ Type = 'Appx'; Name = 'Microsoft.Messaging'; State = 'Absent'; StoreId = $null }
        @{ Type = 'Appx'; Name = 'Microsoft.OneConnect'; State = 'Absent'; StoreId = $null }
        @{ Type = 'Appx'; Name = 'Microsoft.Wallet'; State = 'Absent'; StoreId = $null }
      )
    }
    @{
      Id = 'apps.notas-office-extra'; Category = 'apps'
      Name = 'Notas, OneNote, Sway y Power BI'
      Detail = 'Quita Notas rápidas, Journal, OneNote para Windows 10, Sway, Power BI y el aviso de Office. Si usas Notas rápidas, déjalo.'
      Risk = 'Medio'; Source = 'Win11Debloat, tiny11'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $false
      Actions = @(
        @{ Type = 'Appx'; Name = 'Microsoft.MicrosoftStickyNotes'; State = 'Absent'; StoreId = '9NBLGGH4QGHW' }
        @{ Type = 'Appx'; Name = 'Microsoft.MicrosoftJournal'; State = 'Absent'; StoreId = '9N318R854RHH' }
        @{ Type = 'Appx'; Name = 'Microsoft.Office.OneNote'; State = 'Absent'; StoreId = $null }
        @{ Type = 'Appx'; Name = 'Microsoft.Office.Sway'; State = 'Absent'; StoreId = $null }
        @{ Type = 'Appx'; Name = 'Microsoft.MicrosoftPowerBIForWindows'; State = 'Absent'; StoreId = $null }
        @{ Type = 'Appx'; Name = 'Microsoft.OfficePushNotificationUtility'; State = 'Absent'; StoreId = $null }
      )
    }
    @{
      Id = 'apps.utilidades-extra'; Category = 'apps'
      Name = 'Reloj, Grabadora de sonido y Cámara'
      Detail = 'Quita las apps Reloj (alarmas y temporizador), Grabadora de sonido y Cámara. Las apps de videollamada siguen usando la cámara.'
      Risk = 'Medio'; Source = 'Win11Debloat, tiny11'; Profiles = @('Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Appx'; Name = 'Microsoft.WindowsAlarms'; State = 'Absent'; StoreId = '9WZDNCRFJ3PR' }
        @{ Type = 'Appx'; Name = 'Microsoft.WindowsSoundRecorder'; State = 'Absent'; StoreId = '9WZDNCRFHWKN' }
        @{ Type = 'Appx'; Name = 'Microsoft.WindowsCamera'; State = 'Absent'; StoreId = '9WZDNCRFJBBG' }
      )
    }
    @{
      Id = 'apps.pcmanager-familia'; Category = 'apps'
      Name = 'PC Manager, Family y Velocidad de red'
      Detail = 'Quita Microsoft PC Manager, Microsoft Family Safety y Network Speed Test. Si controlas a tus hijos con Family Safety, déjalo.'
      Risk = 'Bajo'; Source = 'Win11Debloat'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $false
      Actions = @(
        @{ Type = 'Appx'; Name = 'Microsoft.PCManager'; State = 'Absent'; StoreId = '9PM860492SZD' }
        @{ Type = 'Appx'; Name = 'MicrosoftCorporationII.MicrosoftFamily'; State = 'Absent'; StoreId = '9PDJDJS743XF' }
        @{ Type = 'Appx'; Name = 'Microsoft.NetworkSpeedTest'; State = 'Absent'; StoreId = $null }
      )
    }
    @{
      Id = 'apps.windows365-rdp'; Category = 'apps'
      Name = 'Windows App, Escritorio remoto y Whiteboard'
      Detail = 'Quita Windows App (Windows 365), la app antigua de Escritorio remoto y Microsoft Whiteboard. La Conexión a Escritorio remoto clásica (mstsc) se queda.'
      Risk = 'Medio'; Source = 'Win11Debloat'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $false
      Actions = @(
        @{ Type = 'Appx'; Name = 'MicrosoftCorporationII.Windows365'; State = 'Absent'; StoreId = '9N1F85V9T8BN' }
        @{ Type = 'Appx'; Name = 'Microsoft.RemoteDesktop'; State = 'Absent'; StoreId = $null }
        @{ Type = 'Appx'; Name = 'Microsoft.Whiteboard'; State = 'Absent'; StoreId = $null }
      )
    }
    @{
      Id = 'apps.patrocinadas'; Category = 'apps'
      Name = 'Apps patrocinadas'
      Detail = 'Quita las apps de terceros que Windows instala como publicidad: Amazon, Prime Video, Netflix, Spotify, TikTok, Instagram, Facebook, LinkedIn, Disney+, Candy Crush, Bubble Witch, Duolingo y Flipboard, aunque las hayas instalado tú.'
      Risk = 'Bajo'; Source = 'Win11Debloat'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $false
      Actions = @(
        @{ Type = 'Appx'; Name = 'Amazon.com.Amazon'; State = 'Absent'; StoreId = $null }
        @{ Type = 'Appx'; Name = 'AmazonVideo.PrimeVideo'; State = 'Absent'; StoreId = $null }
        @{ Type = 'Appx'; Name = '*Netflix*'; State = 'Absent'; StoreId = $null }
        @{ Type = 'Appx'; Name = 'SpotifyAB.SpotifyMusic'; State = 'Absent'; StoreId = $null }
        @{ Type = 'Appx'; Name = '*TikTok*'; State = 'Absent'; StoreId = $null }
        @{ Type = 'Appx'; Name = '*Instagram*'; State = 'Absent'; StoreId = $null }
        @{ Type = 'Appx'; Name = '*Facebook*'; State = 'Absent'; StoreId = $null }
        @{ Type = 'Appx'; Name = '*LinkedInforWindows*'; State = 'Absent'; StoreId = $null }
        @{ Type = 'Appx'; Name = '*Disney*'; State = 'Absent'; StoreId = $null }
        @{ Type = 'Appx'; Name = '*CandyCrush*'; State = 'Absent'; StoreId = $null }
        @{ Type = 'Appx'; Name = '*BubbleWitch3Saga*'; State = 'Absent'; StoreId = $null }
        @{ Type = 'Appx'; Name = '*Duolingo-LearnLanguagesforFree*'; State = 'Absent'; StoreId = $null }
        @{ Type = 'Appx'; Name = '*Flipboard*'; State = 'Absent'; StoreId = $null }
      )
    }
    @{
      Id = 'apps.teams-bloqueo'; Category = 'apps'
      Name = 'Bloquear la reinstalación de Teams'
      Detail = 'Impide que Windows vuelva a instalar Teams por su cuenta después de quitarlo.'
      Risk = 'Bajo'; Source = 'tiny11'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Teams'; Name = 'DisableInstallation'; Value = 1; Default = $null }
      )
    }
    @{
      Id = 'xbox.dvr'; Category = 'xbox'
      Name = 'Grabación en segundo plano (Game DVR)'
      Detail = 'Deja de grabar en segundo plano mientras juegas, lo que libera algo de rendimiento. Ya no podrás guardar clips con la Game Bar.'
      Risk = 'Bajo'; Source = 'Win11Debloat, AtlasOS'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\System\GameConfigStore'; Name = 'GameDVR_Enabled'; Value = 0; Default = 1 }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR'; Name = 'AppCaptureEnabled'; Value = 0; Default = 1 }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\GameDVR'; Name = 'AllowGameDVR'; Value = 0; Default = $null }
      )
    }
    @{
      Id = 'xbox.barra-avisos'; Category = 'xbox'
      Name = 'Avisos de la Game Bar'
      Detail = 'La Game Bar deja de mostrar su panel de bienvenida y sus consejos al abrir un juego.'
      Risk = 'Bajo'; Source = 'Win11Debloat, AtlasOS'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true; Requires = 'GameBar'
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\GameBar'; Name = 'ShowStartupPanel'; Value = 0; Default = 1 }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\GameBar'; Name = 'GamePanelStartupTipIndex'; Value = 3; Default = $null }
      )
    }
    @{
      Id = 'xbox.apps-extra'; Category = 'xbox'
      Name = 'Xbox antiguo'
      Detail = 'Quita Xbox Console Companion y la superposición antigua de Xbox, ya reemplazadas por la app Xbox y la Game Bar actuales. No toca lo que piden los juegos.'
      Risk = 'Bajo'; Source = 'tiny11, Win11Debloat'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $false
      Actions = @(
        @{ Type = 'Appx'; Name = 'Microsoft.XboxApp'; State = 'Absent'; StoreId = $null }
        @{ Type = 'Appx'; Name = 'Microsoft.XboxGameOverlay'; State = 'Absent'; StoreId = $null }
      )
    }
    @{
      Id = 'hardware.inicio-rapido'; Category = 'hardware'
      Name = 'Inicio rápido'
      Detail = 'Al apagar, Windows se cierra del todo en vez de hibernar a medias. Arranca unos segundos más lento, pero evita problemas con controladores, actualizaciones y arranque dual.'
      Risk = 'Medio'; Source = 'Win11Debloat'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power'; Name = 'HiberbootEnabled'; Value = 0; Default = 1 }
      )
    }
    @{
      Id = 'hardware.wpbt'; Category = 'hardware'
      Name = 'Programas del firmware (WPBT)'
      Detail = 'Impide que el firmware de la placa instale programas del fabricante en Windows sin preguntarte cada vez que arranca.'
      Risk = 'Medio'; Source = 'Win11Debloat, AtlasOS'; Profiles = @('Agresivo'); Group = $null; Restart = 'Reboot'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager'; Name = 'DisableWpbtExecution'; Value = 1; Default = $null }
      )
    }
    @{
      Id = 'hardware.metadatos'; Category = 'hardware'
      Name = 'Datos de dispositivos desde internet'
      Detail = 'Windows deja de descargar íconos y descripciones de tus dispositivos desde internet. Los controladores se siguen instalando.'
      Risk = 'Bajo'; Source = 'Win11Debloat'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Device Metadata'; Name = 'PreventDeviceMetadataFromNetwork'; Value = 1; Default = $null }
      )
    }
    @{
      Id = 'hardware.sleepstudy'; Category = 'hardware'
      Name = 'Diagnóstico de eficiencia energética'
      Detail = 'Apaga la tarea que analiza en segundo plano el consumo de energía del equipo y genera informes.'
      Risk = 'Bajo'; Source = 'AtlasOS'; Profiles = @('Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Task'; Path = '\Microsoft\Windows\Power Efficiency Diagnostics\'; Name = 'AnalyzeSystem'; State = 'Disabled' }
      )
    }
    @{
      Id = 'interfaz.chat'; Category = 'interfaz'
      Name = 'Chat y Reunirse ahora'
      Detail = 'Quita los botones de Chat y Reunirse ahora de la barra de tareas.'
      Risk = 'Bajo'; Source = 'Win11Debloat, tiny11, AtlasOS'; Profiles = @('Seguro', 'Equilibrado', 'Agresivo'); Group = $null; Restart = 'Explorer'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'TaskbarMn'; Value = 0; Default = 1 }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer'; Name = 'HideSCAMeetNow'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Chat'; Name = 'ChatIcon'; Value = 3; Default = $null }
      )
    }
    @{
      Id = 'interfaz.barra-botones'; Category = 'interfaz'
      Name = 'Sin Buscar ni Vista de tareas en la barra'
      Detail = 'Oculta el cuadro de búsqueda y el botón Vista de tareas de la barra de tareas. Puedes seguir buscando con la tecla Windows.'
      Risk = 'Bajo'; Source = 'Win11Debloat, AtlasOS'; Profiles = @(); Group = $null; Restart = 'Explorer'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Search'; Name = 'SearchboxTaskbarMode'; Value = 0; Default = 1 }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'ShowTaskViewButton'; Value = 0; Default = 1 }
      )
    }
    @{
      Id = 'interfaz.barra-izquierda'; Category = 'interfaz'
      Name = 'Barra de tareas a la izquierda'
      Detail = 'Alinea el botón Inicio y los iconos de la barra de tareas a la izquierda, como en Windows 10.'
      Risk = 'Bajo'; Source = 'Win11Debloat, AtlasOS'; Profiles = @(); Group = $null; Restart = 'Explorer'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'TaskbarAl'; Value = 0; Default = 1 }
      )
    }
    @{
      Id = 'interfaz.finalizar-tarea'; Category = 'interfaz'
      Name = 'Finalizar tarea en la barra'
      Detail = 'Agrega «Finalizar tarea» al clic derecho de las apps en la barra de tareas, para cerrar una app colgada sin abrir el Administrador de tareas.'
      Risk = 'Bajo'; Source = 'Win11Debloat, AtlasOS'; Profiles = @(); Group = $null; Restart = 'Explorer'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\TaskbarDeveloperSettings'; Name = 'TaskbarEndTask'; Value = 1; Default = $null }
      )
    }
    @{
      Id = 'interfaz.explorer-vista'; Category = 'interfaz'
      Name = 'Ver extensiones y archivos ocultos'
      Detail = 'El Explorador muestra la extensión de los archivos (.exe, .pdf) y los archivos ocultos, y abre en Este equipo. Ver la extensión ayuda a detectar archivos engañosos.'
      Risk = 'Bajo'; Source = 'Win11Debloat, AtlasOS'; Profiles = @(); Group = $null; Restart = 'Explorer'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'HideFileExt'; Value = 0; Default = 1 }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'Hidden'; Value = 1; Default = 2 }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'LaunchTo'; Value = 1; Default = 2 }
      )
    }
    @{
      Id = 'interfaz.ventanas'; Category = 'interfaz'
      Name = 'Sin Snap Assist ni Aero Shake'
      Detail = 'Al acoplar una ventana a un lado ya no te sugiere otras para llenar el resto, y sacudir una ventana ya no minimiza las demás.'
      Risk = 'Bajo'; Source = 'Win11Debloat, AtlasOS'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'SnapAssist'; Value = 0; Default = 1 }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'DisallowShaking'; Value = 1; Default = $null }
      )
    }
    @{
      Id = 'interfaz.transparencia'; Category = 'interfaz'
      Name = 'Sin transparencia'
      Detail = 'Quita los efectos de transparencia de la barra de tareas, Inicio y las ventanas. Se ve más plano y pesa un poco menos en equipos modestos.'
      Risk = 'Bajo'; Source = 'Win11Debloat'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'; Name = 'EnableTransparency'; Value = 0; Default = 1 }
      )
    }
    @{
      Id = 'interfaz.navegacion-explorer'; Category = 'interfaz'
      Name = 'Explorador sin Galería'
      Detail = 'Quita Galería del panel izquierdo del Explorador.'
      Risk = 'Bajo'; Source = 'Win11Debloat, AtlasOS'; Profiles = @(); Group = $null; Restart = 'Explorer'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Classes\CLSID\{e88865ea-0e1c-4e20-9aa6-edcd0212c87c}'; Name = 'System.IsPinnedToNameSpaceTree'; Value = 0; Default = $null }
      )
    }
    @{
      Id = 'interfaz.explorer-detalles'; Category = 'interfaz'
      Name = 'Explorador compacto y copias detalladas'
      Detail = 'El Explorador deja menos espacio entre elementos y la ventana de copiar o mover archivos muestra siempre la velocidad y el gráfico.'
      Risk = 'Bajo'; Source = 'AtlasOS'; Profiles = @(); Group = $null; Restart = 'Explorer'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'UseCompactMode'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\OperationStatusManager'; Name = 'EnthusiastMode'; Value = 1; Default = $null }
      )
    }
    @{
      Id = 'interfaz.pantalla-bloqueo'; Category = 'interfaz'
      Name = 'Sin pantalla de bloqueo'
      Detail = 'Al encender o bloquear el equipo va directo a la pantalla para iniciar sesión, sin la imagen previa. Tu contraseña o PIN se siguen pidiendo.'
      Risk = 'Bajo'; Source = 'Win11Debloat, AtlasOS'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Personalization'; Name = 'NoLockScreen'; Value = 1; Default = $null }
      )
    }
    @{
      Id = 'interfaz.menu-clasico'; Category = 'interfaz'
      Name = 'Menú contextual clásico'
      Detail = 'El clic derecho muestra de una vez el menú completo de Windows 10, sin pasar por «Mostrar más opciones».'
      Risk = 'Bajo'; Source = 'Win11Debloat, AtlasOS'; Profiles = @(); Group = $null; Restart = 'Explorer'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32'; Name = '(Default)'; Kind = 'String'; Value = ''; Default = $null }
      )
    }
    @{
      Id = 'edge.game-assist'; Category = 'edge'
      Name = 'Edge Game Assist'
      Detail = 'Quita el navegador superpuesto de Edge para juegos. No se puede reinstalar desde Quntur.'
      Risk = 'Bajo'; Source = 'AtlasOS'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $false; Requires = 'Edge'
      Actions = @(
        @{ Type = 'Appx'; Name = 'Microsoft.Edge.GameAssist'; State = 'Absent'; StoreId = $null }
      )
    }
    @{
      Id = 'privacidad.portapapeles'; Category = 'privacidad'
      Name = 'Portapapeles entre dispositivos'
      Detail = 'Lo que copias no se sincroniza con tu cuenta Microsoft. El historial local (Windows+V) sigue funcionando.'
      Risk = 'Bajo'; Source = 'AtlasOS'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\System'; Name = 'AllowCrossDeviceClipboard'; Value = 0; Default = $null }
      )
    }
    @{
      Id = 'hardware.hibernacion'; Category = 'hardware'
      Name = 'Hibernación'
      Detail = 'Apaga la hibernación y borra hiberfil.sys, que ocupa varios GB. También apaga el inicio rápido; en portátiles ya no hiberna con batería baja.'
      Risk = 'Medio'; Source = 'AtlasOS'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Custom'; Handler = 'Hibernate' }
      )
    }
    @{
      Id = 'interfaz.explorer-inicio'; Category = 'interfaz'
      Name = 'Panel del Explorador sin Inicio'
      Detail = 'Quita «Inicio» del panel de navegación del Explorador.'
      Risk = 'Bajo'; Source = 'Win11Debloat'; Profiles = @(); Group = $null; Restart = 'Explorer'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Classes\CLSID\{f874310e-b6b7-47dc-bc84-b9e6b38f5903}'; Name = 'System.IsPinnedToNameSpaceTree'; Value = 0; Default = $null }
      )
    }
    @{
      Id = 'interfaz.inicio-nube'; Category = 'interfaz'
      Name = 'Inicio sin archivos de la nube'
      Detail = 'El Inicio del Explorador deja de mostrar archivos de Office.com y de tu cuenta Microsoft.'
      Risk = 'Bajo'; Source = 'AtlasOS'; Profiles = @(); Group = $null; Restart = 'Explorer'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer'; Name = 'ShowCloudFilesInQuickAccess'; Value = 0; Default = 1 }
      )
    }
    @{
      Id = 'interfaz.unidades-duplicadas'; Category = 'interfaz'
      Name = 'Sin unidades extraíbles duplicadas'
      Detail = 'Las memorias USB salen solo bajo Este equipo y no otra vez sueltas en el panel del Explorador.'
      Risk = 'Bajo'; Source = 'Win11Debloat'; Profiles = @(); Group = $null; Restart = 'Explorer'; Reversible = $true
      Actions = @(
        @{ Type = 'Custom'; Handler = 'DupDrives' }
      )
    }
    @{
      Id = 'interfaz.mouse-precision'; Category = 'interfaz'
      Name = 'Sin aceleración del mouse'
      Detail = 'Apaga «Mejorar precisión del puntero»: el cursor se mueve lo mismo que la mano. Se aplica al volver a iniciar sesión.'
      Risk = 'Bajo'; Source = 'Win11Debloat'; Profiles = @(); Group = $null; Restart = 'Reboot'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Control Panel\Mouse'; Name = 'MouseSpeed'; Kind = 'String'; Value = '0'; Default = '1' }
        @{ Type = 'Reg'; Path = 'HKCU:\Control Panel\Mouse'; Name = 'MouseThreshold1'; Kind = 'String'; Value = '0'; Default = '6' }
        @{ Type = 'Reg'; Path = 'HKCU:\Control Panel\Mouse'; Name = 'MouseThreshold2'; Kind = 'String'; Value = '0'; Default = '10' }
      )
    }
    @{
      Id = 'interfaz.sticky-keys'; Category = 'interfaz'
      Name = 'Sin aviso de Teclas especiales'
      Detail = 'Pulsar Mayús cinco veces ya no abre el aviso de Teclas especiales. Se aplica al volver a iniciar sesión.'
      Risk = 'Bajo'; Source = 'Win11Debloat'; Profiles = @(); Group = $null; Restart = 'Reboot'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Control Panel\Accessibility\StickyKeys'; Name = 'Flags'; Kind = 'String'; Value = '506'; Default = '510' }
      )
    }
    @{
      Id = 'apps.servicios-sin-uso'; Category = 'apps'
      Name = 'Servicios sin uso'
      Detail = 'Desactiva el gestor de mapas sin conexión, el modo demostración de tienda y el uso compartido en red del Reproductor de Windows Media.'
      Risk = 'Bajo'; Source = 'AtlasOS, Quntur'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Service'; Name = 'MapsBroker'; Start = 'Disabled'; Default = 'Automatic' }
        @{ Type = 'Service'; Name = 'RetailDemo'; Start = 'Disabled'; Default = 'Manual' }
        @{ Type = 'Service'; Name = 'WMPNetworkSvc'; Start = 'Disabled'; Default = 'Manual' }
      )
    }
    @{
      Id = 'apps.fax'; Category = 'apps'
      Name = 'Servicio de Fax'
      Detail = 'Desactiva el servicio de Fax. Déjalo activo si envías o recibes faxes desde la PC.'
      Risk = 'Medio'; Source = 'Quntur'; Profiles = @('Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Service'; Name = 'Fax'; Start = 'Disabled'; Default = 'Manual' }
      )
    }
    @{
      Id = 'apps.basicas'; Category = 'apps'
      Name = 'Apps básicas de Windows'
      Detail = 'Quita Fotos, Calculadora, Paint, Bloc de notas y Terminal. Elige abajo cuáles conservar; todas se reinstalan desde la Store.'
      Risk = 'Medio'; Source = 'Win11Debloat, Velotic'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Appx'; Name = 'Microsoft.Windows.Photos'; State = 'Absent'; StoreId = '9WZDNCRFJBH4' }
        @{ Type = 'Appx'; Name = 'Microsoft.WindowsCalculator'; State = 'Absent'; StoreId = '9WZDNCRFHVN5' }
        @{ Type = 'Appx'; Name = 'Microsoft.Paint'; State = 'Absent'; StoreId = '9PCFS5B6T72H' }
        @{ Type = 'Appx'; Name = 'Microsoft.WindowsNotepad'; State = 'Absent'; StoreId = '9MSMLRH6LZF3' }
        @{ Type = 'Appx'; Name = 'Microsoft.WindowsTerminal'; State = 'Absent'; StoreId = '9N0DX20HK701' }
      )
    }
    @{
      Id = 'apps.codecs'; Category = 'apps'
      Name = 'Extensiones de imagen y video'
      Detail = 'Quita los códecs HEIF, AV1, VP9, MPEG-2, WebP, RAW y Web Media. Algunas apps dejarán de abrir esos formatos; HEVC no se toca.'
      Risk = 'Medio'; Source = 'Velotic'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Appx'; Name = 'Microsoft.HEIFImageExtension'; State = 'Absent'; StoreId = '9PMMSR1CGPWG' }
        @{ Type = 'Appx'; Name = 'Microsoft.AV1VideoExtension'; State = 'Absent'; StoreId = '9MVZQVXJBQ9V' }
        @{ Type = 'Appx'; Name = 'Microsoft.VP9VideoExtensions'; State = 'Absent'; StoreId = '9N4D0MSMP0PT' }
        @{ Type = 'Appx'; Name = 'Microsoft.MPEG2VideoExtension'; State = 'Absent'; StoreId = '9N95Q1ZZPMH4' }
        @{ Type = 'Appx'; Name = 'Microsoft.WebpImageExtension'; State = 'Absent'; StoreId = '9PG2DK419DRG' }
        @{ Type = 'Appx'; Name = 'Microsoft.RawImageExtension'; State = 'Absent'; StoreId = '9NCTDW2W1BH8' }
        @{ Type = 'Appx'; Name = 'Microsoft.WebMediaExtensions'; State = 'Absent'; StoreId = '9N5TDP8VCMHS' }
      )
    }
    @{
      Id = 'apps.paint3d'; Category = 'apps'
      Name = 'Paint 3D'
      Detail = 'Quita Paint 3D, que Microsoft retiró de la Store. No se puede reinstalar desde Quntur.'
      Risk = 'Bajo'; Source = 'Win11Debloat, Velotic'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $false
      Actions = @(
        @{ Type = 'Appx'; Name = 'Microsoft.MSPaint'; State = 'Absent'; StoreId = $null }
      )
    }
    @{
      Id = 'apps.patrocinadas-extra'; Category = 'apps'
      Name = 'Apps de fotos patrocinadas'
      Detail = 'Quita Adobe Express Photos y PicsArt, que algunos equipos traen como publicidad. PicsArt no se puede reinstalar desde Quntur.'
      Risk = 'Bajo'; Source = 'Win11Debloat'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $false
      Actions = @(
        @{ Type = 'Appx'; Name = 'AdobeSystemsIncorporated.AdobePhotoshopExpress'; State = 'Absent'; StoreId = '9WZDNCRFJ27N' }
        @{ Type = 'Appx'; Name = 'PicsArt-PhotoStudio'; State = 'Absent'; StoreId = $null }
      )
    }
    @{
      Id = 'privacidad.telemetria-cv'; Category = 'privacidad'
      Name = 'Telemetría de Windows al mínimo'
      Detail = 'Pone la recolección de diagnósticos en el nivel más bajo y oculta los avisos de opinión. Microsoft recibe menos datos de uso.'
      Risk = 'Bajo'; Source = 'Sophia Script, Win11Debloat, Optimizer, privacy.sexy, winutil'; Profiles = @('Seguro', 'Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\DataCollection'; Name = 'AllowTelemetry'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\DataCollection'; Name = 'MaxTelemetryAllowed'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\DataCollection'; Name = 'DoNotShowFeedbackNotifications'; Value = 1; Default = $null }
      )
    }
    @{
      Id = 'privacidad.ubicacion-acceso'; Category = 'privacidad'
      Name = 'Bloquear ubicación a las apps'
      Detail = 'Niega la ubicación a todas las apps y apaga el servicio de ubicación. También deja de funcionar la zona horaria automática y Encontrar mi dispositivo.'
      Risk = 'Medio'; Source = 'AtlasOS, Sophia Script, winutil, Optimizer, privacy.sexy'; Profiles = @('Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\location'; Name = 'Value'; Kind = 'String'; Value = 'Deny'; Default = 'Allow' }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\location'; Name = 'Value'; Kind = 'String'; Value = 'Deny'; Default = 'Allow' }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Sensor\Overrides\{BFA794E4-F964-4FDB-90F6-51056BFE4B44}'; Name = 'SensorPermissionState'; Value = 0; Default = 1 }
        @{ Type = 'Reg'; Path = 'HKLM:\SYSTEM\CurrentControlSet\Services\lfsvc\Service\Configuration'; Name = 'Status'; Value = 0; Default = 1 }
        @{ Type = 'Service'; Name = 'lfsvc'; Start = 'Disabled'; Default = 'Manual' }
      )
    }
    @{
      Id = 'privacidad.apps-segundo-plano'; Category = 'privacidad'
      Name = 'Sin apps en segundo plano'
      Detail = 'Impide que las apps se ejecuten solas en segundo plano. Ahorra batería y memoria, pero algunas dejarán de avisarte hasta que las abras.'
      Risk = 'Medio'; Source = 'AtlasOS, privacy.sexy, winutil'; Profiles = @('Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications'; Name = 'GlobalUserDisabled'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Search'; Name = 'BackgroundAppGlobalToggle'; Value = 0; Default = $null }
      )
    }
    @{
      Id = 'privacidad.mfu'; Category = 'privacidad'
      Name = 'Sin apps frecuentes ni recientes'
      Detail = 'Oculta en Inicio las apps más usadas y las recientes, y deja de registrarlas. Inicio queda más limpio, sin sugerencias basadas en tu uso.'
      Risk = 'Medio'; Source = 'AtlasOS, Sophia Script, privacy.sexy'; Profiles = @('Agresivo'); Group = $null; Restart = 'Explorer'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer'; Name = 'NoStartMenuMFUprogramsList'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Explorer'; Name = 'ShowOrHideMostUsedApps'; Value = 2; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Start'; Name = 'ShowFrequentList'; Value = 0; Default = 1 }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Start'; Name = 'ShowRecentList'; Value = 0; Default = 1 }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Policies\Microsoft\Windows\EdgeUI'; Name = 'DisableMFUTracking'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Policies\Microsoft\Windows\EdgeUI'; Name = 'DisableRecentApps'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Policies\Microsoft\Windows\EdgeUI'; Name = 'TurnOffBackstack'; Value = 1; Default = $null }
      )
    }
    @{
      Id = 'privacidad.sincronizacion-extra'; Category = 'privacidad'
      Name = 'Sincronización de ajustes apagada'
      Detail = 'Apaga todas las sincronizaciones de ajustes, temas, contraseñas e Inicio entre tus equipos. Cada PC conserva su propia configuración.'
      Risk = 'Medio'; Source = 'AtlasOS, Optimizer, privacy.sexy'; Profiles = @('Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\SettingSync'; Name = 'DisableWindowsSettingSync'; Value = 2; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\SettingSync'; Name = 'DisableWindowsSettingSyncUserOverride'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\SettingSync'; Name = 'DisableApplicationSettingSync'; Value = 2; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\SettingSync'; Name = 'DisableApplicationSettingSyncUserOverride'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\SettingSync'; Name = 'DisableCredentialsSettingSync'; Value = 2; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\SettingSync'; Name = 'DisableCredentialsSettingSyncUserOverride'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\SettingSync'; Name = 'DisableAppSyncSettingSync'; Value = 2; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\SettingSync'; Name = 'DisableAppSyncSettingSyncUserOverride'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\SettingSync'; Name = 'DisableDesktopThemeSettingSync'; Value = 2; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\SettingSync'; Name = 'DisableDesktopThemeSettingSyncUserOverride'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\SettingSync'; Name = 'DisablePersonalizationSettingSync'; Value = 2; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\SettingSync'; Name = 'DisablePersonalizationSettingSyncUserOverride'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\SettingSync'; Name = 'DisableStartLayoutSettingSync'; Value = 2; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\SettingSync'; Name = 'DisableStartLayoutSettingSyncUserOverride'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\SettingSync'; Name = 'DisableWebBrowserSettingSync'; Value = 2; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\SettingSync'; Name = 'DisableWebBrowserSettingSyncUserOverride'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\SettingSync'; Name = 'SyncPolicy'; Value = 5; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\SettingSync'; Name = 'SyncPolicy'; Value = 5; Default = $null }
      )
    }
    @{
      Id = 'privacidad.experiencias-compartidas'; Category = 'privacidad'
      Name = 'Sin experiencias compartidas'
      Detail = 'Desactiva compartir con dispositivos cercanos y reanudar actividades en otro equipo. Dejas de recibir y enviar tareas entre tus dispositivos.'
      Risk = 'Bajo'; Source = 'AtlasOS, Optimizer, privacy.sexy'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\CDP'; Name = 'NearShareChannelUserAuthzPolicy'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\CDP'; Name = 'CdpSessionUserAuthzPolicy'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\CDP'; Name = 'RomeSdkChannelUserAuthzPolicy'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\System'; Name = 'EnableCdp'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Mobility'; Name = 'CrossDeviceEnabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\CrossDeviceResume\Configuration'; Name = 'IsResumeAllowed'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\CrossDeviceResume\Configuration'; Name = 'IsOneDriveResumeAllowed'; Value = 0; Default = $null }
      )
    }
    @{
      Id = 'privacidad.consejos-en-linea'; Category = 'privacidad'
      Name = 'Sin consejos en línea del Explorador'
      Detail = 'Evita que el Explorador de archivos descargue consejos y sugerencias de internet. Solo pierdes esos avisos.'
      Risk = 'Bajo'; Source = 'AtlasOS, Optimizer, privacy.sexy'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer'; Name = 'AllowOnlineTips'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\System'; Name = 'AllowOnlineTips'; Value = 0; Default = $null }
      )
    }
    @{
      Id = 'privacidad.mrt-informes'; Category = 'privacidad'
      Name = 'Sin informes de la herramienta antimalware'
      Detail = 'Impide que la herramienta de eliminación de malware envíe a Microsoft datos de infecciones. La herramienta sigue funcionando igual.'
      Risk = 'Bajo'; Source = 'AtlasOS, Optimizer, privacy.sexy'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\MRT'; Name = 'DontReportInfectionInformation'; Value = 1; Default = $null }
      )
    }
    @{
      Id = 'privacidad.compat-motor'; Category = 'privacidad'
      Name = 'Apagar el motor de compatibilidad'
      Detail = 'Desactiva el motor que adapta programas antiguos y su pestaña de compatibilidad. Los programas viejos pueden necesitar modo de compatibilidad manual. Requiere reinicio.'
      Risk = 'Medio'; Source = 'AtlasOS, Optimizer, privacy.sexy'; Profiles = @(); Group = $null; Restart = 'Reboot'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppCompat'; Name = 'DisableEngine'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppCompat'; Name = 'DisablePropPage'; Value = 1; Default = $null }
      )
    }
    @{
      Id = 'privacidad.licencia-ticket'; Category = 'privacidad'
      Name = 'Sin ticket de licencia genuina'
      Detail = 'Deja de enviar a Microsoft el ticket de activación de Windows. La licencia no cambia, pero Microsoft ya no recibe esa comprobación.'
      Risk = 'Medio'; Source = 'AtlasOS, Optimizer, privacy.sexy'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\CurrentVersion\Software Protection Platform'; Name = 'NoGenTicket'; Value = 1; Default = $null }
      )
    }
    @{
      Id = 'privacidad.dev-telemetria'; Category = 'privacidad'
      Name = 'Sin telemetría de Visual Studio y .NET'
      Detail = 'Apaga el envío de datos de uso de Visual Studio y de la herramienta .NET, y sus ventanas de opinión. Solo afecta a quien programa.'
      Risk = 'Bajo'; Source = 'AtlasOS, Optimizer, privacy.sexy'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\VisualStudio\Telemetry'; Name = 'TurnOffSwitch'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\VSCommon\14.0\SQM'; Name = 'OptIn'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\VSCommon\15.0\SQM'; Name = 'OptIn'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\VSCommon\16.0\SQM'; Name = 'OptIn'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\VisualStudio\SQM'; Name = 'OptIn'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\VisualStudio\Feedback'; Name = 'DisableEmailInput'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\VisualStudio\Feedback'; Name = 'DisableFeedbackDialog'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\VisualStudio\Feedback'; Name = 'DisableScreenshotCapture'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Environment'; Name = 'DOTNET_CLI_TELEMETRY_OPTOUT'; Kind = 'String'; Value = '1'; Default = $null }
      )
    }
    @{
      Id = 'privacidad.insider'; Category = 'privacidad'
      Name = 'Sin página de Windows Insider'
      Detail = 'Oculta la página de Windows Insider en Configuración y detiene su servicio. No afecta al uso normal de Windows.'
      Risk = 'Bajo'; Source = 'AtlasOS, Optimizer, privacy.sexy'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\WindowsSelfHost\UI\Visibility'; Name = 'HideInsiderPage'; Value = 1; Default = $null }
        @{ Type = 'Service'; Name = 'wisvc'; Start = 'Disabled'; Default = 'Manual' }
      )
    }
    @{
      Id = 'privacidad.oobe'; Category = 'privacidad'
      Name = 'Sin pantallas de privacidad al estrenar'
      Detail = 'Omite la pantalla de privacidad y la configuración de voz que Windows muestra al iniciar por primera vez. Útil al preparar equipos nuevos.'
      Risk = 'Bajo'; Source = 'AtlasOS, tiny11, privacy.sexy'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\OOBE'; Name = 'DisablePrivacyExperience'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\OOBE'; Name = 'DisableVoice'; Value = 1; Default = $null }
      )
    }
    @{
      Id = 'privacidad.explorer-web'; Category = 'privacidad'
      Name = 'Explorador sin servicios web'
      Detail = 'Quita del Explorador las opciones que usan internet: buscar programa en la Store, pedir copias en línea y publicar en la web. Todo lo demás sigue igual.'
      Risk = 'Bajo'; Source = 'AtlasOS, Optimizer, privacy.sexy, Sophia Script'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'Explorer'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer'; Name = 'NoInternetOpenWith'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer'; Name = 'NoOnlinePrintsWizard'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer'; Name = 'NoPublishingWizard'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer'; Name = 'NoWebServices'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer'; Name = 'NoInternetOpenWith'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Policies\Microsoft\Windows\Explorer'; Name = 'NoUseStoreOpenWith'; Value = 1; Default = $null }
      )
    }
    @{
      Id = 'privacidad.asistencia-remota'; Category = 'privacidad'
      Name = 'Sin Asistencia remota'
      Detail = 'Impide que alguien pida o dé ayuda controlando tu PC con Asistencia remota. Cierra una vía de acceso que casi nadie usa.'
      Risk = 'Bajo'; Source = 'AtlasOS, Optimizer, privacy.sexy'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SYSTEM\CurrentControlSet\Control\Remote Assistance'; Name = 'fAllowToGetHelp'; Value = 0; Default = 1 }
        @{ Type = 'Reg'; Path = 'HKLM:\SYSTEM\CurrentControlSet\Control\Remote Assistance'; Name = 'fAllowFullControl'; Value = 0; Default = 1 }
      )
    }
    @{
      Id = 'privacidad.tareas-ceip-extra'; Category = 'privacidad'
      Name = 'Tareas de diagnóstico restantes'
      Detail = 'Apaga las tareas programadas de recolección de datos de Windows que quedaban activas. Windows deja de enviar esos informes en segundo plano.'
      Risk = 'Bajo'; Source = 'Optimizer, privacy.sexy'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Task'; Path = '\Microsoft\Windows\Application Experience\'; Name = 'AitAgent'; State = 'Disabled' }
        @{ Type = 'Task'; Path = '\Microsoft\Windows\Customer Experience Improvement Program\'; Name = 'BthSQM'; State = 'Disabled' }
        @{ Type = 'Task'; Path = '\Microsoft\Windows\Customer Experience Improvement Program\'; Name = 'KernelCeipTask'; State = 'Disabled' }
        @{ Type = 'Task'; Path = '\Microsoft\Windows\Customer Experience Improvement Program\'; Name = 'Uploader'; State = 'Disabled' }
        @{ Type = 'Task'; Path = '\Microsoft\Windows\Device Information\'; Name = 'Device'; State = 'Disabled' }
        @{ Type = 'Task'; Path = '\Microsoft\Windows\Device Information\'; Name = 'Device User'; State = 'Disabled' }
        @{ Type = 'Task'; Path = '\Microsoft\Windows\DiskDiagnostic\'; Name = 'Microsoft-Windows-DiskDiagnosticResolver'; State = 'Disabled' }
        @{ Type = 'Task'; Path = '\Microsoft\Windows\PI\'; Name = 'Sqm-Tasks'; State = 'Disabled' }
        @{ Type = 'Task'; Path = '\Microsoft\Windows\DiskFootprint\'; Name = 'Diagnostics'; State = 'Disabled' }
        @{ Type = 'Task'; Path = '\Microsoft\Windows\NetTrace\'; Name = 'GatherNetworkInfo'; State = 'Disabled' }
      )
    }
    @{
      Id = 'privacidad.tareas-office'; Category = 'privacidad'
      Name = 'Telemetría de Office (tareas)'
      Detail = 'Apaga las tareas programadas que envían datos de uso de Office a Microsoft. Office funciona igual.'
      Risk = 'Bajo'; Source = 'Optimizer, privacy.sexy'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true; Requires = 'OfficeTelemetry'
      Actions = @(
        @{ Type = 'Task'; Path = '\Microsoft\Office\'; Name = 'OfficeTelemetryAgentFallBack'; State = 'Disabled' }
        @{ Type = 'Task'; Path = '\Microsoft\Office\'; Name = 'OfficeTelemetryAgentFallBack2016'; State = 'Disabled' }
        @{ Type = 'Task'; Path = '\Microsoft\Office\'; Name = 'OfficeTelemetryAgentLogOn'; State = 'Disabled' }
        @{ Type = 'Task'; Path = '\Microsoft\Office\'; Name = 'OfficeTelemetryAgentLogOn2016'; State = 'Disabled' }
      )
    }
    @{
      Id = 'privacidad.servicios-diag'; Category = 'privacidad'
      Name = 'Servicio de ejecución de diagnósticos'
      Detail = 'Detiene el servicio que ejecuta diagnósticos automáticos de Windows. Los solucionadores de problemas guiados pueden dejar de arrancar.'
      Risk = 'Medio'; Source = 'Optimizer, privacy.sexy'; Profiles = @('Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Service'; Name = 'diagsvc'; Start = 'Disabled'; Default = 'Manual' }
      )
    }
    @{
      Id = 'privacidad.errores-microsoft'; Category = 'privacidad'
      Name = 'Sin informes de errores a Microsoft'
      Detail = 'Apaga el envío de informes cuando una app falla y su registro. Microsoft no recibe datos de tus fallos.'
      Risk = 'Bajo'; Source = 'Optimizer, privacy.sexy'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\Windows Error Reporting'; Name = 'Disabled'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\Windows Error Reporting'; Name = 'DontSendAdditionalData'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\Windows Error Reporting'; Name = 'LoggingDisabled'; Value = 1; Default = $null }
      )
    }
    @{
      Id = 'privacidad.portapapeles-historial'; Category = 'privacidad'
      Name = 'Sin historial del portapapeles'
      Detail = 'Apaga el historial del portapapeles y su subida a la nube. El historial de Win+V deja de funcionar; solo se copia el último elemento.'
      Risk = 'Medio'; Source = 'Optimizer, privacy.sexy'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\System'; Name = 'AllowClipboardHistory'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Clipboard'; Name = 'EnableClipboardHistory'; Value = 0; Default = 1 }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Clipboard'; Name = 'CloudClipboardAutomaticUpload'; Value = 0; Default = $null }
      )
    }
    @{
      Id = 'privacidad.voz-activacion'; Category = 'privacidad'
      Name = 'Sin activación por voz'
      Detail = 'Desactiva que las apps y el equipo respondan a una palabra de activación, también con la pantalla bloqueada. El micrófono deja de estar a la escucha.'
      Risk = 'Bajo'; Source = 'Optimizer, privacy.sexy'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Speech_OneCore\Preferences'; Name = 'VoiceActivationOn'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Speech_OneCore\Preferences'; Name = 'VoiceActivationEnableAboveLockscreen'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Speech_OneCore\Preferences'; Name = 'ModelDownloadAllowed'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Speech_OneCore\Settings\VoiceActivation\UserPreferenceForAllApps'; Name = 'AgentActivationEnabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Speech_OneCore\Settings\VoiceActivation\UserPreferenceForAllApps'; Name = 'AgentActivationOnLockScreenEnabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Speech_OneCore\Preferences'; Name = 'VoiceActivationDefaultOn'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy'; Name = 'LetAppsActivateWithVoice'; Value = 2; Default = $null }
      )
    }
    @{
      Id = 'privacidad.ubicacion-politicas'; Category = 'privacidad'
      Name = 'Ubicación: scripts, proveedor y sensores'
      Detail = 'Bloquea que los scripts pidan ubicación y apaga el proveedor de ubicación de Windows. Las apps no podrán saber dónde estás.'
      Risk = 'Medio'; Source = 'Optimizer, privacy.sexy'; Profiles = @('Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\LocationAndSensors'; Name = 'DisableLocationScripting'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\LocationAndSensors'; Name = 'DisableWindowsLocationProvider'; Value = 1; Default = $null }
      )
    }
    @{
      Id = 'privacidad.recientes-al-salir'; Category = 'privacidad'
      Name = 'Borrar recientes al cerrar sesión'
      Detail = 'Vacía la lista de documentos recientes cada vez que cierras sesión. Pierdes los accesos rápidos a archivos usados hace poco.'
      Risk = 'Medio'; Source = 'AtlasOS, privacy.sexy'; Profiles = @('Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer'; Name = 'ClearRecentDocsOnExit'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer'; Name = 'ClearRecentDocsOnExit'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer'; Name = 'NoInstrumentation'; Value = 1; Default = $null }
      )
    }
    @{
      Id = 'privacidad.medios-metadatos'; Category = 'privacidad'
      Name = 'Reproductor sin metadatos ni seguimiento'
      Detail = 'Windows Media Player deja de buscar datos de discos y música en internet y de medir tu uso. Las carátulas y nombres no se completan solos.'
      Risk = 'Bajo'; Source = 'AtlasOS, privacy.sexy'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\MediaPlayer\Preferences'; Name = 'UsageTracking'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Policies\Microsoft\WindowsMediaPlayer'; Name = 'PreventCDDVDMetadataRetrieval'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Policies\Microsoft\WindowsMediaPlayer'; Name = 'PreventMusicFileMetadataRetrieval'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Policies\Microsoft\WindowsMediaPlayer'; Name = 'PreventRadioPresetsRetrieval'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\WMDRM'; Name = 'DisableOnline'; Value = 1; Default = $null }
      )
    }
    @{
      Id = 'privacidad.consentimiento-capacidades'; Category = 'privacidad'
      Name = 'Apps sin acceso a más capacidades'
      Detail = 'Niega a las apps el acceso a contactos, calendario, llamadas, mensajes, correo y actividad. Las apps que los necesiten dejarán de funcionar bien.'
      Risk = 'Medio'; Source = 'privacy.sexy'; Profiles = @('Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\activity'; Name = 'Value'; Kind = 'String'; Value = 'Deny'; Default = 'Allow' }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\contacts'; Name = 'Value'; Kind = 'String'; Value = 'Deny'; Default = 'Allow' }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\appointments'; Name = 'Value'; Kind = 'String'; Value = 'Deny'; Default = 'Allow' }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\phoneCallHistory'; Name = 'Value'; Kind = 'String'; Value = 'Deny'; Default = 'Allow' }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\phoneCall'; Name = 'Value'; Kind = 'String'; Value = 'Deny'; Default = 'Allow' }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\chat'; Name = 'Value'; Kind = 'String'; Value = 'Deny'; Default = 'Allow' }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\email'; Name = 'Value'; Kind = 'String'; Value = 'Deny'; Default = 'Allow' }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\userDataTasks'; Name = 'Value'; Kind = 'String'; Value = 'Deny'; Default = 'Allow' }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\userNotificationListener'; Name = 'Value'; Kind = 'String'; Value = 'Deny'; Default = 'Allow' }
      )
    }
    @{
      Id = 'privacidad.tareas-familia'; Category = 'privacidad'
      Name = 'Seguridad infantil (tareas)'
      Detail = 'Apaga las tareas en segundo plano de Seguridad infantil de Microsoft. Si usas control parental, dejará de actualizarse.'
      Risk = 'Medio'; Source = 'Optimizer'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Task'; Path = '\Microsoft\Windows\Shell\'; Name = 'FamilySafetyMonitor'; State = 'Disabled' }
        @{ Type = 'Task'; Path = '\Microsoft\Windows\Shell\'; Name = 'FamilySafetyRefresh'; State = 'Disabled' }
        @{ Type = 'Task'; Path = '\Microsoft\Windows\Shell\'; Name = 'FamilySafetyUpload'; State = 'Disabled' }
      )
    }
    @{
      Id = 'privacidad.ceip-sqm-ruta'; Category = 'privacidad'
      Name = 'Programa de mejora de la experiencia apagado'
      Detail = 'Apaga el Programa para la mejora de la experiencia del usuario desde su ajuste interno. Refuerza el bloqueo de ese envío de datos.'
      Risk = 'Bajo'; Source = 'privacy.sexy'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\SQMClient\Windows'; Name = 'CEIPEnable'; Value = 0; Default = $null }
      )
    }
    @{
      Id = 'busqueda.bing-extra'; Category = 'privacidad'
      Name = 'Bing fuera de la búsqueda de Inicio'
      Detail = 'Quita los resultados y sugerencias web de Bing al buscar en Inicio. Solo verás tus apps, archivos y ajustes.'
      Risk = 'Bajo'; Source = 'AtlasOS, Optimizer, privacy.sexy, winutil'; Profiles = @('Seguro', 'Equilibrado', 'Agresivo'); Group = $null; Restart = 'Explorer'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Search'; Name = 'BingSearchEnabled'; Value = 0; Default = 1 }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Explorer'; Name = 'DisableSearchBoxSuggestions'; Value = 1; Default = $null }
      )
    }
    @{
      Id = 'busqueda.nube'; Category = 'privacidad'
      Name = 'Sin búsqueda en la nube'
      Detail = 'Impide que la búsqueda de Windows consulte tus cuentas de Microsoft y de trabajo en la nube. La búsqueda queda limitada a este equipo.'
      Risk = 'Bajo'; Source = 'AtlasOS, Optimizer, privacy.sexy, tiny11'; Profiles = @('Seguro', 'Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search'; Name = 'AllowCloudSearch'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search'; Name = 'EnableDynamicContentInWSB'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\SearchSettings'; Name = 'IsAADCloudSearchEnabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\SearchSettings'; Name = 'IsMSACloudSearchEnabled'; Value = 0; Default = $null }
      )
    }
    @{
      Id = 'busqueda.destacados'; Category = 'privacidad'
      Name = 'Sin Search Highlights'
      Detail = 'Quita los dibujos y efemérides del cuadro de búsqueda de la barra. El cuadro queda limpio, sin contenido cambiante.'
      Risk = 'Bajo'; Source = 'AtlasOS, Sophia Script, privacy.sexy'; Profiles = @('Seguro', 'Equilibrado', 'Agresivo'); Group = $null; Restart = 'Explorer'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\SearchSettings'; Name = 'IsDynamicSearchBoxEnabled'; Value = 0; Default = 1 }
      )
    }
    @{
      Id = 'busqueda.historial'; Category = 'privacidad'
      Name = 'Sin historial de búsqueda del equipo'
      Detail = 'Apaga el historial de lo que buscas en este equipo y en el Explorador. Las búsquedas anteriores ya no se sugieren.'
      Risk = 'Bajo'; Source = 'AtlasOS, Optimizer, privacy.sexy'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\SearchSettings'; Name = 'IsDeviceSearchHistoryEnabled'; Value = 0; Default = 1 }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Search'; Name = 'DeviceHistoryEnabled'; Value = 0; Default = 1 }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Search'; Name = 'HistoryViewEnabled'; Value = 0; Default = 1 }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Explorer'; Name = 'DisableSearchHistory'; Value = 1; Default = $null }
      )
    }
    @{
      Id = 'busqueda.cortana'; Category = 'privacidad'
      Name = 'Restos de Cortana apagados'
      Detail = 'Desactiva los ajustes que quedaban de Cortana, también con la pantalla bloqueada. Cortana no vuelve a aparecer por sí sola.'
      Risk = 'Bajo'; Source = 'Win11Debloat, Optimizer, privacy.sexy'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Search'; Name = 'CortanaConsent'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Search'; Name = 'CanCortanaBeEnabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Search'; Name = 'CortanaEnabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Search'; Name = 'CortanaEnabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Search'; Name = 'CortanaInAmbientMode'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search'; Name = 'CortanaConsent'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search'; Name = 'AllowCortanaAboveLock'; Value = 0; Default = $null }
      )
    }
    @{
      Id = 'busqueda.remoto'; Category = 'privacidad'
      Name = 'Sin consultas remotas del buscador'
      Detail = 'Impide que la búsqueda de Windows envíe consultas a servicios remotos. Lo que buscas se queda en tu equipo.'
      Risk = 'Bajo'; Source = 'privacy.sexy'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search'; Name = 'PreventRemoteQueries'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search'; Name = 'ConnectedSearchPrivacy'; Value = 3; Default = $null }
      )
    }
    @{
      Id = 'ia.copilot-barra'; Category = 'ia'
      Name = 'Sin botón ni avisos de Copilot'
      Detail = 'Quita el botón de Copilot de la barra y sus avisos y accesos fijados. Copilot deja de insistir en el escritorio.'
      Risk = 'Bajo'; Source = 'AtlasOS, Win11Debloat, Optimizer, privacy.sexy, tiny11'; Profiles = @('Seguro', 'Equilibrado', 'Agresivo'); Group = $null; Restart = 'Explorer'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'ShowCopilotButton'; Value = 0; Default = 1 }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'ShowCopilotNudges'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'CopilotPWAPin'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Taskband\AuxilliaryPins'; Name = 'CopilotPWAPin'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'TaskbarCompanion'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'RecallPin'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent'; Name = 'DisableCopilotPinScreen'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Notifications\Settings'; Name = 'AutoOpenCopilotLargeScreens'; Value = 0; Default = $null }
      )
    }
    @{
      Id = 'ia.consentimiento-ia'; Category = 'ia'
      Name = 'Apps sin acceso a IA generativa'
      Detail = 'Niega a las apps el uso de funciones de IA generativa y quita el agente de IA de Configuración. Las funciones de IA de esas apps dejarán de funcionar.'
      Risk = 'Bajo'; Source = 'AtlasOS'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\generativeAI'; Name = 'Value'; Kind = 'String'; Value = 'Deny'; Default = 'Allow' }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsAI'; Name = 'DisableSettingsAgent'; Value = 1; Default = $null }
      )
    }
    @{
      Id = 'publicidad.contenido-suscrito'; Category = 'publicidad'
      Name = 'Sin contenido sugerido en Inicio'
      Detail = 'Detiene el contenido que Windows instala o sugiere en Inicio sin que lo pidas. Inicio muestra solo lo tuyo.'
      Risk = 'Bajo'; Source = 'AtlasOS, Optimizer, tiny11'; Profiles = @('Seguro', 'Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'; Name = 'SubscribedContentEnabled'; Value = 0; Default = 1 }
      )
    }
    @{
      Id = 'publicidad.inicio-recomendado-hklm'; Category = 'publicidad'
      Name = 'Inicio sin Recomendados (todo el equipo)'
      Detail = 'Oculta la sección Recomendados de Inicio para todos los usuarios del equipo. El menú queda más corto, sin archivos ni apps sugeridos.'
      Risk = 'Medio'; Source = 'AtlasOS, Win11Debloat, winutil'; Profiles = @('Agresivo'); Group = $null; Restart = 'Explorer'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Explorer'; Name = 'HideRecommendedSection'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\PolicyManager\current\device\Start'; Name = 'HideRecommendedSection'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\PolicyManager\current\device\Education'; Name = 'IsEducationEnvironment'; Value = 1; Default = 0 }
      )
    }
    @{
      Id = 'publicidad.notificaciones-off'; Category = 'publicidad'
      Name = 'Todas las notificaciones emergentes apagadas'
      Detail = 'Apaga todos los avisos emergentes de Windows y de las apps. Nada te interrumpe, pero te perderás notificaciones importantes.'
      Risk = 'Medio'; Source = 'Win11Debloat, Optimizer, winutil'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\PushNotifications'; Name = 'ToastEnabled'; Value = 0; Default = 1 }
      )
    }
    @{
      Id = 'publicidad.centro-notificaciones'; Category = 'publicidad'
      Name = 'Sin centro de notificaciones'
      Detail = 'Quita el centro de notificaciones y el calendario emergente de la barra. No podrás releer avisos pasados: te perderás notificaciones. Requiere reinicio.'
      Risk = 'Medio'; Source = 'Optimizer, winutil'; Profiles = @(); Group = $null; Restart = 'Reboot'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Policies\Microsoft\Windows\Explorer'; Name = 'DisableNotificationCenter'; Value = 1; Default = $null }
      )
    }
    @{
      Id = 'publicidad.spotlight-equipo'; Category = 'publicidad'
      Name = 'Spotlight y sugerencias (todo el equipo)'
      Detail = 'Desactiva Spotlight, las sugerencias de terceros y los consejos de bienvenida para todos los usuarios. Sin publicidad disfrazada en Windows.'
      Risk = 'Bajo'; Source = 'AtlasOS, privacy.sexy'; Profiles = @('Seguro', 'Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent'; Name = 'DisableThirdPartySuggestions'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent'; Name = 'DisableWindowsSpotlightFeatures'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent'; Name = 'DisableWindowsSpotlightOnActionCenter'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent'; Name = 'DisableWindowsSpotlightOnSettings'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent'; Name = 'DisableWindowsSpotlightWindowsWelcomeExperience'; Value = 1; Default = $null }
      )
    }
    @{
      Id = 'publicidad.bloqueo-sugerencias'; Category = 'publicidad'
      Name = 'Pantalla de bloqueo sin sugerencias'
      Detail = 'Quita datos curiosos, consejos y avisos de apps de la pantalla de bloqueo. Solo queda tu fondo y la hora.'
      Risk = 'Bajo'; Source = 'AtlasOS, privacy.sexy'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Personalization'; Name = 'LockScreenOverlaysDisabled'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\System'; Name = 'DisableLockScreenAppNotifications'; Value = 1; Default = $null }
      )
    }
    @{
      Id = 'publicidad.experiencias-personalizadas'; Category = 'publicidad'
      Name = 'Sin experiencias a medida por diagnósticos'
      Detail = 'Windows deja de usar tus datos de diagnóstico para personalizar consejos y anuncios. Los consejos se vuelven genéricos.'
      Risk = 'Bajo'; Source = 'AtlasOS, tiny11'; Profiles = @('Seguro', 'Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Policies\Microsoft\Windows\CloudContent'; Name = 'DisableTailoredExperiencesWithDiagnosticData'; Value = 1; Default = $null }
      )
    }
    @{
      Id = 'publicidad.id-equipo'; Category = 'publicidad'
      Name = 'ID de publicidad apagado'
      Detail = 'Apaga el identificador que usan las apps para mostrarte anuncios a tu medida. Verás anuncios igual, pero no seguirán tu perfil.'
      Risk = 'Bajo'; Source = 'AtlasOS, Optimizer'; Profiles = @('Seguro', 'Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\AdvertisingInfo'; Name = 'Enabled'; Value = 0; Default = $null }
      )
    }
    @{
      Id = 'publicidad.cdp-promo'; Category = 'publicidad'
      Name = 'Sin apps promocionales al compartir'
      Detail = 'Quita las apps promocionales que aparecen como opción en el panel Compartir. El panel muestra solo lo que ya tienes instalado.'
      Risk = 'Bajo'; Source = 'Win11Debloat'; Profiles = @('Seguro', 'Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\CDP'; Name = 'EnablePromotionalAppsForShare'; Value = 0; Default = 1 }
      )
    }
    @{
      Id = 'publicidad.widgets-boton'; Category = 'publicidad'
      Name = 'Sin botón de Widgets'
      Detail = 'Quita el botón de Widgets de la barra de tareas. Los widgets siguen disponibles con Win+W.'
      Risk = 'Bajo'; Source = 'Sophia Script, Optimizer, privacy.sexy'; Profiles = @('Seguro', 'Equilibrado', 'Agresivo'); Group = $null; Restart = 'Explorer'; Reversible = $true; Requires = 'Widgets'
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'TaskbarDa'; Value = 0; Default = 1 }
      )
    }
    @{
      Id = 'publicidad.widgets-politica'; Category = 'publicidad'
      Name = 'Widgets bloqueados por política'
      Detail = 'Bloquea el panel de Widgets y los widgets de la pantalla de bloqueo. No se pueden volver a activar desde Configuración.'
      Risk = 'Bajo'; Source = 'AtlasOS'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true; Requires = 'Widgets'
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Dsh'; Name = 'DisableWidgetsBoard'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Dsh'; Name = 'DisableWidgetsOnLockScreen'; Value = 1; Default = $null }
      )
    }
    @{
      Id = 'apps.recortes'; Category = 'apps'
      Name = 'Herramienta Recortes'
      Detail = 'Quita Recortes, la herramienta de capturas de pantalla. Se reinstala desde la Store.'
      Risk = 'Medio'; Source = 'Win11Debloat, privacy.sexy, winutil'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Appx'; Name = 'Microsoft.ScreenSketch'; State = 'Absent'; StoreId = '9MZ95KL8MR0L' }
      )
    }
    @{
      Id = 'apps.groupme'; Category = 'apps'
      Name = 'GroupMe'
      Detail = 'Quita la app de mensajes de grupo GroupMe. Se reinstala desde la Store.'
      Risk = 'Bajo'; Source = 'privacy.sexy'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Appx'; Name = 'Microsoft.GroupMe10'; State = 'Absent'; StoreId = '9NBLGGH5Z4F2' }
      )
    }
    @{
      Id = 'apps.promo-terceros'; Category = 'apps'
      Name = 'Apps promocionales de terceros'
      Detail = 'Quita Drawboard PDF y Phototastic Collage, apps que algunos equipos traen preinstaladas. Se reinstalan desde la Store.'
      Risk = 'Bajo'; Source = 'Win11Debloat'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Appx'; Name = '*DrawboardPDF*'; State = 'Absent'; StoreId = '9WZDNCRFHWQT' }
        @{ Type = 'Appx'; Name = '*PhototasticCollage*'; State = 'Absent'; StoreId = '9WZDNCRCWFTB' }
      )
    }
    @{
      Id = 'apps.oem'; Category = 'apps'
      Name = 'Apps de fabricantes'
      Detail = 'Quita las apps preinstaladas de Dell, Lenovo y Samsung. Se reinstalan desde la Store, pero las funciones propias del fabricante dejan de estar.'
      Risk = 'Medio'; Source = 'Win11Debloat'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Appx'; Name = 'DellInc.DellDigitalDelivery'; State = 'Absent'; StoreId = '9PPRLNT023WC' }
        @{ Type = 'Appx'; Name = 'E046963F.LenovoCompanion'; State = 'Absent'; StoreId = '9WZDNCRFJ4MV' }
        @{ Type = 'Appx'; Name = 'SAMSUNGELECTRONICSCoLtd.SamsungNotes'; State = 'Absent'; StoreId = '9NBLGGH43VHV' }
        @{ Type = 'Appx'; Name = 'SAMSUNGELECTRONICSCO.LTD.PCGallery'; State = 'Absent'; StoreId = '9NBLGGH4N9R9' }
        @{ Type = 'Appx'; Name = 'SAMSUNGELECTRONICSCO.LTD.SmartThingsWindows'; State = 'Absent'; StoreId = '9N3ZBH5V7HX6' }
      )
    }
    @{
      Id = 'apps.openssh-cliente'; Category = 'apps'
      Name = 'Cliente OpenSSH'
      Detail = 'Quita el cliente de línea de comandos de OpenSSH. Para reinstalarlo al deshacer se necesita Internet.'
      Risk = 'Medio'; Source = 'Velotic'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Capability'; Name = 'OpenSSH.Client' }
      )
    }
    @{
      Id = 'apps.powershell-ise'; Category = 'apps'
      Name = 'PowerShell ISE'
      Detail = 'Quita el editor de scripts de Windows PowerShell. Para reinstalarlo al deshacer se necesita Internet.'
      Risk = 'Medio'; Source = 'Velotic'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Capability'; Name = 'Microsoft.Windows.PowerShell.ISE' }
      )
    }
    @{
      Id = 'apps.vbscript'; Category = 'apps'
      Name = 'VBScript'
      Detail = 'Quita la compatibilidad con scripts y aplicaciones que usan VBScript. Para reinstalarla al deshacer se necesita Internet.'
      Risk = 'Medio'; Source = 'Velotic'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Capability'; Name = 'VBSCRIPT' }
      )
    }
    @{
      Id = 'apps.administracion-impresion'; Category = 'apps'
      Name = 'Administración de impresión'
      Detail = 'Quita la consola de administración de impresoras y colas de impresión. Para reinstalarla al deshacer se necesita Internet.'
      Risk = 'Medio'; Source = 'Velotic'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Capability'; Name = 'Print.Management.Console' }
      )
    }
    @{
      Id = 'edge.errores-cartera'; Category = 'edge'
      Name = 'Edge sin páginas de error ni donaciones'
      Detail = 'Edge deja de proponer páginas alternativas cuando una web falla y apaga las donaciones de la Cartera. Menos servicios web en el navegador.'
      Risk = 'Bajo'; Source = 'Win11Debloat, winutil, privacy.sexy'; Profiles = @('Seguro', 'Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true; Requires = 'Edge'
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'AlternateErrorPagesEnabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'WalletDonationEnabled'; Value = 0; Default = $null }
      )
    }
    @{
      Id = 'edge.telemetria-extra'; Category = 'edge'
      Name = 'Telemetría adicional de Edge'
      Detail = 'Apaga más envíos de datos de Edge a Microsoft y activa No rastrear. Edge funciona igual, con menos datos compartidos.'
      Risk = 'Bajo'; Source = 'Optimizer, privacy.sexy, winutil'; Profiles = @('Seguro', 'Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true; Requires = 'Edge'
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'MetricsReportingEnabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'Edge3PSerpTelemetryEnabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'SendSiteInfoToImproveServices'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'ExperimentationAndConfigurationServiceControl'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'EdgeAssetDeliveryServiceEnabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'ConfigureDoNotTrack'; Value = 1; Default = $null }
      )
    }
    @{
      Id = 'edge.barra-lateral-extra'; Category = 'edge'
      Name = 'Edge sin barra lateral extra ni Bing bar'
      Detail = 'Quita de Edge la barra lateral de apps, la barra de Bing, los juegos y el seguimiento de sitios. El navegador queda más limpio.'
      Risk = 'Bajo'; Source = 'Optimizer, winutil, privacy.sexy'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true; Requires = 'Edge'
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'WebWidgetAllowed'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'WebWidgetIsEnabledOnStartup'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'StandaloneHubsSidebarEnabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'SearchbarAllowed'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'SearchbarIsEnabledOnStartup'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'EdgeFollowEnabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'AllowGamesMenu'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'InAppSupportEnabled'; Value = 0; Default = $null }
      )
    }
    @{
      Id = 'edge.colecciones-insider'; Category = 'edge'
      Name = 'Edge sin Colecciones ni promoción Insider'
      Detail = 'Apaga las Colecciones de Edge y los anuncios de las versiones Insider. Pierdes la función de guardar páginas en colecciones.'
      Risk = 'Bajo'; Source = 'winutil, privacy.sexy'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true; Requires = 'Edge'
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'EdgeCollectionsEnabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'MicrosoftEdgeInsiderPromotionEnabled'; Value = 0; Default = $null }
      )
    }
    @{
      Id = 'edge.pagina-nueva-extra'; Category = 'edge'
      Name = 'Edge: pestaña nueva sin extras'
      Detail = 'Deja la pestaña nueva de Edge sin noticias, accesos rápidos, invitaciones a iniciar sesión ni pestañas promocionales. Queda solo el buscador.'
      Risk = 'Bajo'; Source = 'Win11Debloat, privacy.sexy'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true; Requires = 'Edge'
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'EdgeDiscoverEnabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'NewTabPageQuickLinksEnabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'SignInCtaOnNtpEnabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'PromotionalTabsEnabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'NewTabPageAllowedBackgroundTypes'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'NewTabPageHideDefaultTopSites'; Value = 1; Default = $null }
      )
    }
    @{
      Id = 'edge.ia-extra'; Category = 'edge'
      Name = 'IA adicional de Edge apagada'
      Detail = 'Apaga funciones de IA de Edge como los temas generados, el contexto de Copilot en la página y los servicios de pestañas. Menos IA en el navegador.'
      Risk = 'Bajo'; Source = 'Win11Debloat'; Profiles = @('Seguro', 'Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true; Requires = 'Edge'
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'AIGenThemesEnabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'EdgeEntraCopilotPageContext'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'GenAILocalFoundationalModelSettings'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'TabServicesEnabled'; Value = 0; Default = $null }
      )
    }
    @{
      Id = 'edge.busqueda-bing'; Category = 'edge'
      Name = 'Edge sin sugerencias de búsqueda web'
      Detail = 'Apaga las sugerencias de búsqueda, Bing en la barra de direcciones y los servicios web de Edge. Escribir direcciones deja de sugerir resultados.'
      Risk = 'Medio'; Source = 'privacy.sexy'; Profiles = @('Agresivo'); Group = $null; Restart = 'None'; Reversible = $true; Requires = 'Edge'
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'SearchSuggestEnabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'AddressBarMicrosoftSearchInBingProviderEnabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'RelatedMatchesCloudServiceEnabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'ResolveNavigationErrorsUseWebService'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'EdgeEnhanceImagesEnabled'; Value = 0; Default = $null }
      )
    }
    @{
      Id = 'edge.modo-ie'; Category = 'edge'
      Name = 'Modo Internet Explorer'
      Detail = 'Quita el componente de compatibilidad que usa el modo Internet Explorer de Microsoft Edge. Para reinstalarlo al deshacer se necesita Internet.'
      Risk = 'Medio'; Source = 'Velotic'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Capability'; Name = 'Browser.InternetExplorer' }
      )
    }
    @{
      Id = 'xbox.barra-nexus'; Category = 'xbox'
      Name = 'Game Bar sin integración Nexus'
      Detail = 'Desactiva la integración Nexus de la Game Bar. La barra funciona con su diseño clásico.'
      Risk = 'Bajo'; Source = 'AtlasOS, Win11Debloat, Optimizer'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true; Requires = 'GameBar'
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\GameBar'; Name = 'UseNexusForGameBarEnabled'; Value = 0; Default = 1 }
      )
    }
    @{
      Id = 'xbox.pantalla-completa'; Category = 'xbox'
      Name = 'Sin optimizaciones de pantalla completa'
      Detail = 'Desactiva las optimizaciones de pantalla completa de los juegos y la captura de audio y cursor. Menos retardo en algunos juegos, sin grabar con Game Bar.'
      Risk = 'Medio'; Source = 'AtlasOS, Optimizer'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\System\GameConfigStore'; Name = 'GameDVR_FSEBehaviorMode'; Value = 2; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\System\GameConfigStore'; Name = 'GameDVR_DSEBehavior'; Value = 2; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\System\GameConfigStore'; Name = 'GameDVR_HonorUserFSEBehaviorMode'; Value = 1; Default = 0 }
        @{ Type = 'Reg'; Path = 'HKCU:\System\GameConfigStore'; Name = 'GameDVR_DXGIHonorFSEWindowsCompatible'; Value = 1; Default = 0 }
        @{ Type = 'Reg'; Path = 'HKCU:\System\GameConfigStore'; Name = 'GameDVR_EFSEFeatureFlags'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR'; Name = 'AudioCaptureEnabled'; Value = 0; Default = 1 }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR'; Name = 'CursorCaptureEnabled'; Value = 0; Default = 1 }
      )
    }
    @{
      Id = 'xbox.tareas-guardado'; Category = 'xbox'
      Name = 'Tareas de guardado en la nube de Xbox'
      Detail = 'Apaga las tareas que sincronizan tus partidas guardadas de Xbox. Los juegos de Xbox ya no suben ni bajan partidas solos.'
      Risk = 'Bajo'; Source = 'Optimizer'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $true; Requires = 'XboxGameSave'
      Actions = @(
        @{ Type = 'Task'; Path = '\Microsoft\XblGameSave\'; Name = 'XblGameSaveTask'; State = 'Disabled' }
        @{ Type = 'Task'; Path = '\Microsoft\XblGameSave\'; Name = 'XblGameSaveTaskLogon'; State = 'Disabled' }
      )
    }
    @{
      Id = 'hardware.hibernar-menu'; Category = 'hardware'
      Name = 'Sin Hibernar en el menú de apagado'
      Detail = 'Quita la opción Hibernar del menú de apagado. La hibernación sigue disponible si la activas de otro modo.'
      Risk = 'Bajo'; Source = 'AtlasOS, winutil'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\FlyoutMenuSettings'; Name = 'ShowHibernateOption'; Value = 0; Default = 1 }
      )
    }
    @{
      Id = 'hardware.standby-moderno'; Category = 'hardware'
      Name = 'Suspensión S3 en vez de Modern Standby'
      Detail = 'Usa la suspensión S3 en lugar de Modern Standby. En equipos sin soporte para S3 la suspensión puede dejar de funcionar. Requiere reinicio.'
      Risk = 'Medio'; Source = 'Optimizer, winutil'; Profiles = @(); Group = $null; Restart = 'Reboot'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SYSTEM\CurrentControlSet\Control\Power'; Name = 'PlatformAoAcOverride'; Value = 0; Default = $null }
      )
    }
    @{
      Id = 'hardware.nvidia-telemetria'; Category = 'hardware'
      Name = 'Telemetría de NVIDIA'
      Detail = 'Detiene el servicio y las tareas con que los controladores de NVIDIA envían datos de uso. Los controladores y los juegos siguen igual.'
      Risk = 'Bajo'; Source = 'Optimizer, privacy.sexy'; Profiles = @('Equilibrado', 'Agresivo'); Group = $null; Restart = 'None'; Reversible = $true; Requires = 'NvidiaTelemetry'
      Actions = @(
        @{ Type = 'Service'; Name = 'NvTelemetryContainer'; Start = 'Disabled'; Default = 'Automatic' }
        @{ Type = 'Task'; Path = '\'; Name = 'NvTmMon_{B2FE1952-0186-46C3-BAEC-A80AA35AC5B8}'; State = 'Disabled' }
        @{ Type = 'Task'; Path = '\'; Name = 'NvTmRep_{B2FE1952-0186-46C3-BAEC-A80AA35AC5B8}'; State = 'Disabled' }
        @{ Type = 'Task'; Path = '\'; Name = 'NvTmRepOnLogon_{B2FE1952-0186-46C3-BAEC-A80AA35AC5B8}'; State = 'Disabled' }
      )
    }
    @{
      Id = 'hardware.indexado'; Category = 'hardware'
      Name = 'Indexado de búsqueda apagado'
      Detail = 'Detiene el servicio que indexa tus archivos. La búsqueda en Inicio y el Explorador será más lenta y sin contenido de los archivos.'
      Risk = 'Medio'; Source = 'Optimizer, winutil'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Service'; Name = 'WSearch'; Start = 'Disabled'; Default = 'Automatic' }
      )
    }
    @{
      Id = 'hardware.superfetch'; Category = 'hardware'
      Name = 'SysMain (Superfetch) apagado'
      Detail = 'Detiene el servicio que precarga en memoria las apps que más usas. Libera algo de RAM, pero las apps pueden abrir más lento, sobre todo en discos duros.'
      Risk = 'Medio'; Source = 'Optimizer'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Service'; Name = 'SysMain'; Start = 'Disabled'; Default = 'Automatic' }
      )
    }
    @{
      Id = 'hardware.sensores'; Category = 'hardware'
      Name = 'Servicios de sensores apagados'
      Detail = 'Detiene los servicios de sensores del equipo. La rotación automática y el brillo automático dejan de funcionar.'
      Risk = 'Medio'; Source = 'Optimizer'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Service'; Name = 'SensorService'; Start = 'Disabled'; Default = 'Manual' }
        @{ Type = 'Service'; Name = 'SensrSvc'; Start = 'Disabled'; Default = 'Manual' }
      )
    }
    @{
      Id = 'hardware.archivos-sin-conexion'; Category = 'hardware'
      Name = 'Archivos sin conexión apagados'
      Detail = 'Detiene el servicio de archivos sin conexión de carpetas de red. Solo importa si trabajas con carpetas de red sincronizadas.'
      Risk = 'Bajo'; Source = 'winutil'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Service'; Name = 'CscService'; Start = 'Disabled'; Default = 'Manual' }
      )
    }
    @{
      Id = 'interfaz.tema-oscuro'; Category = 'interfaz'
      Name = 'Tema oscuro'
      Detail = 'Pone Windows y las apps en modo oscuro. Descansa la vista con poca luz.'
      Risk = 'Bajo'; Source = 'Sophia Script, Win11Debloat, Optimizer, winutil'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'; Name = 'AppsUseLightTheme'; Value = 0; Default = 1 }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'; Name = 'SystemUsesLightTheme'; Value = 0; Default = 1 }
      )
    }
    @{
      Id = 'interfaz.snap-layouts'; Category = 'interfaz'
      Name = 'Sin Snap Layouts'
      Detail = 'Quita el panel de Snap Layouts que aparece al pasar el cursor sobre maximizar. Ajustar ventanas con Win+flechas sigue funcionando.'
      Risk = 'Bajo'; Source = 'AtlasOS, Win11Debloat, Optimizer'; Profiles = @(); Group = $null; Restart = 'Explorer'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'EnableSnapAssistFlyout'; Value = 0; Default = 1 }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'EnableSnapBar'; Value = 0; Default = 1 }
      )
    }
    @{
      Id = 'interfaz.menu-rapido'; Category = 'interfaz'
      Name = 'Menús sin retardo'
      Detail = 'Los menús se abren al instante, sin la pequeña pausa de siempre. Se nota más ágil la interfaz. Requiere reinicio.'
      Risk = 'Bajo'; Source = 'AtlasOS, Optimizer, winutil'; Profiles = @(); Group = $null; Restart = 'Reboot'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Control Panel\Desktop'; Name = 'MenuShowDelay'; Kind = 'String'; Value = '0'; Default = '400' }
      )
    }
    @{
      Id = 'interfaz.imprimir-pantalla'; Category = 'interfaz'
      Name = 'Imprimir pantalla no abre Recortes'
      Detail = 'La tecla Imprimir pantalla deja de abrir Recortes y vuelve a copiar la captura al portapapeles. Requiere reinicio.'
      Risk = 'Bajo'; Source = 'AtlasOS, Sophia Script, privacy.sexy'; Profiles = @(); Group = $null; Restart = 'Reboot'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Control Panel\Keyboard'; Name = 'PrintScreenKeyForSnippingEnabled'; Value = 0; Default = 1 }
      )
    }
    @{
      Id = 'interfaz.retardo-inicio'; Category = 'interfaz'
      Name = 'Sin retardo de apps de inicio'
      Detail = 'Las apps de inicio arrancan de inmediato al entrar, sin esperar unos segundos. El escritorio puede tardar un poco más en quedar fluido.'
      Risk = 'Bajo'; Source = 'AtlasOS, Win11Debloat'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Serialize'; Name = 'StartupDelayInMSec'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Serialize'; Name = 'WaitForIdleState'; Value = 0; Default = $null }
      )
    }
    @{
      Id = 'interfaz.ajustes-inicio'; Category = 'interfaz'
      Name = 'Configuración sin página de Inicio'
      Detail = 'Oculta la página de Inicio de Configuración, la que muestra sugerencias y cuentas. Las demás secciones no cambian.'
      Risk = 'Bajo'; Source = 'Win11Debloat, winutil'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer'; Name = 'SettingsPageVisibility'; Kind = 'String'; Value = 'hide:home'; Default = $null }
      )
    }
    @{
      Id = 'interfaz.barra-agrupar'; Category = 'interfaz'
      Name = 'Nunca agrupar botones de la barra'
      Detail = 'Cada ventana abierta tiene su propio botón en la barra de tareas, con su título. Con muchas ventanas la barra se llena.'
      Risk = 'Bajo'; Source = 'Sophia Script, Win11Debloat'; Profiles = @(); Group = $null; Restart = 'Explorer'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'TaskbarGlomLevel'; Value = 2; Default = 0 }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'MMTaskbarGlomLevel'; Value = 2; Default = 0 }
      )
    }
    @{
      Id = 'interfaz.inicio-lista'; Category = 'interfaz'
      Name = 'Todas las apps de Inicio en lista'
      Detail = 'Muestra Todas las apps de Inicio como una lista simple en orden alfabético. Más fácil de recorrer que las categorías.'
      Risk = 'Bajo'; Source = 'Sophia Script, Win11Debloat'; Profiles = @(); Group = $null; Restart = 'Explorer'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Start'; Name = 'AllAppsViewMode'; Value = 2; Default = $null }
      )
    }
    @{
      Id = 'interfaz.animaciones'; Category = 'interfaz'
      Name = 'Sin animaciones de ventanas'
      Detail = 'Quita las animaciones al minimizar, la de la barra y la vista previa Aero Peek. Las ventanas responden más rápido. Requiere reinicio.'
      Risk = 'Bajo'; Source = 'AtlasOS, winutil'; Profiles = @(); Group = $null; Restart = 'Reboot'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Control Panel\Desktop\WindowMetrics'; Name = 'MinAnimate'; Kind = 'String'; Value = '0'; Default = '1' }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'TaskbarAnimations'; Value = 0; Default = 1 }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\DWM'; Name = 'EnableAeroPeek'; Value = 0; Default = 1 }
      )
    }
    @{
      Id = 'interfaz.autoplay'; Category = 'interfaz'
      Name = 'Sin reproducción automática'
      Detail = 'Al conectar un USB o insertar un disco, Windows no lo abre ni lo ejecuta solo. Más seguro frente a dispositivos desconocidos.'
      Risk = 'Bajo'; Source = 'AtlasOS, Sophia Script'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\AutoplayHandlers'; Name = 'DisableAutoplay'; Value = 1; Default = 0 }
      )
    }
    @{
      Id = 'interfaz.casillas'; Category = 'interfaz'
      Name = 'Sin casillas de selección en el Explorador'
      Detail = 'Quita las casillas que aparecen junto a cada archivo al seleccionarlo. Para varios archivos usa Ctrl o Mayús.'
      Risk = 'Bajo'; Source = 'AtlasOS, Sophia Script'; Profiles = @(); Group = $null; Restart = 'Explorer'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'AutoCheckSelect'; Value = 0; Default = 1 }
      )
    }
    @{
      Id = 'interfaz.nombre-acceso-directo'; Category = 'interfaz'
      Name = 'Accesos directos sin sufijo'
      Detail = 'Los accesos directos nuevos no llevan el texto “- Acceso directo” en el nombre. Los que ya tienes no cambian.'
      Risk = 'Bajo'; Source = 'AtlasOS, Sophia Script'; Profiles = @(); Group = $null; Restart = 'Explorer'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\NamingTemplates'; Name = 'ShortcutNameTemplate'; Kind = 'String'; Value = '%s.lnk'; Default = $null }
      )
    }
    @{
      Id = 'interfaz.teclas-accesibilidad'; Category = 'interfaz'
      Name = 'Sin aviso de Filtro y Alternar teclas'
      Detail = 'Evita la ventana que aparece al mantener pulsada Mayús o al pulsar varias veces ciertas teclas. Dejas de activar sin querer esas ayudas.'
      Risk = 'Bajo'; Source = 'AtlasOS, Optimizer'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Control Panel\Accessibility\Keyboard Response'; Name = 'Flags'; Kind = 'String'; Value = '122'; Default = '126' }
        @{ Type = 'Reg'; Path = 'HKCU:\Control Panel\Accessibility\ToggleKeys'; Name = 'Flags'; Kind = 'String'; Value = '58'; Default = '62' }
      )
    }
    @{
      Id = 'interfaz.teclado-tactil'; Category = 'interfaz'
      Name = 'Teclado táctil sin autocorrección'
      Detail = 'El teclado táctil deja de corregir, predecir y completar palabras o insertar espacios solo. Escribes lo que tecleas.'
      Risk = 'Bajo'; Source = 'AtlasOS, Optimizer'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\TabletTip\1.7'; Name = 'EnableAutocorrection'; Value = 0; Default = 1 }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\TabletTip\1.7'; Name = 'EnableDoubleTapSpace'; Value = 0; Default = 1 }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\TabletTip\1.7'; Name = 'EnablePredictionSpaceInsertion'; Value = 0; Default = 1 }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\TabletTip\1.7'; Name = 'EnableSpellchecking'; Value = 0; Default = 1 }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\TabletTip\1.7'; Name = 'EnableTextPrediction'; Value = 0; Default = 1 }
      )
    }
    @{
      Id = 'interfaz.explorer-vinculos'; Category = 'interfaz'
      Name = 'Explorador sin seguimiento de vínculos'
      Detail = 'Los accesos directos ya no se buscan por todo el disco cuando su destino cambia de sitio, y se omiten avisos de poco espacio. Abre accesos más rápido, pero los rotos no se reparan solos.'
      Risk = 'Bajo'; Source = 'AtlasOS, Optimizer'; Profiles = @(); Group = $null; Restart = 'Explorer'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer'; Name = 'NoLowDiskSpaceChecks'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer'; Name = 'NoResolveSearch'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer'; Name = 'NoResolveTrack'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer'; Name = 'LinkResolveIgnoreLinkInfo'; Value = 1; Default = $null }
      )
    }
    @{
      Id = 'interfaz.nav-onedrive'; Category = 'interfaz'
      Name = 'Panel del Explorador sin OneDrive'
      Detail = 'Quita OneDrive del panel izquierdo del Explorador de archivos. OneDrive sigue funcionando y sus archivos siguen en su carpeta.'
      Risk = 'Bajo'; Source = 'Win11Debloat, privacy.sexy'; Profiles = @(); Group = $null; Restart = 'Explorer'; Reversible = $true; Requires = 'OneDrive'
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Classes\CLSID\{018D5C66-4533-4307-9B53-224DE2ED1FE6}'; Name = 'System.IsPinnedToNameSpaceTree'; Value = 0; Default = $null }
      )
    }
    @{
      Id = 'interfaz.bloqueo-camara'; Category = 'interfaz'
      Name = 'Sin cámara en la pantalla de bloqueo'
      Detail = 'Quita el acceso a la cámara desde la pantalla de bloqueo. Hace falta iniciar sesión para usarla.'
      Risk = 'Bajo'; Source = 'AtlasOS, privacy.sexy'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Personalization'; Name = 'NoLockScreenCamera'; Value = 1; Default = $null }
      )
    }
    @{
      Id = 'interfaz.alt-tab'; Category = 'interfaz'
      Name = 'Alt+Tab solo con ventanas'
      Detail = 'Alt+Tab muestra solo las ventanas abiertas, sin las pestañas de Edge. Más fácil cambiar entre programas.'
      Risk = 'Bajo'; Source = 'AtlasOS, Win11Debloat'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'MultiTaskingAltTabFilter'; Value = 3; Default = $null }
      )
    }
    @{
      Id = 'interfaz.inicio-sin-todas-apps'; Category = 'interfaz'
      Name = 'Inicio sin lista Todas las apps'
      Detail = 'Quita el botón Todas las apps de Inicio. Solo verás las apps ancladas; las demás se abren con la búsqueda.'
      Risk = 'Medio'; Source = 'Win11Debloat'; Profiles = @(); Group = $null; Restart = 'Explorer'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer'; Name = 'NoStartMenuMorePrograms'; Value = 1; Default = $null }
      )
    }
    @{
      Id = 'interfaz.ultimo-activo'; Category = 'interfaz'
      Name = 'Clic en la barra enfoca la última ventana'
      Detail = 'Al hacer clic en un icono con varias ventanas, se abre directamente la última que usaste. Más rápido que elegirla de la lista.'
      Risk = 'Bajo'; Source = 'Win11Debloat'; Profiles = @(); Group = $null; Restart = 'Explorer'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name = 'LastActiveClick'; Value = 1; Default = $null }
      )
    }
    @{
      Id = 'interfaz.letras-unidad'; Category = 'interfaz'
      Name = 'Sin letras de unidad'
      Detail = 'Oculta las letras de unidad (C:, D:) en el Explorador y muestra solo el nombre del disco. Más limpio, aunque cuesta distinguir discos con el mismo nombre.'
      Risk = 'Bajo'; Source = 'Win11Debloat'; Profiles = @(); Group = $null; Restart = 'Explorer'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer'; Name = 'ShowDriveLettersFirst'; Value = 2; Default = 0 }
      )
    }
    @{
      Id = 'sistema.rutas-largas'; Category = 'sistema'
      Name = 'Rutas de archivo largas'
      Detail = 'Permite rutas de más de 260 caracteres en las apps compatibles. Evita errores con carpetas muy anidadas. Requiere reinicio.'
      Risk = 'Bajo'; Source = 'AtlasOS, Sophia Script, Optimizer, winutil'; Profiles = @(); Group = $null; Restart = 'Reboot'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem'; Name = 'LongPathsEnabled'; Value = 1; Default = 0 }
      )
    }
    @{
      Id = 'sistema.storage-sense'; Category = 'sistema'
      Name = 'Sensor de almacenamiento apagado'
      Detail = 'Apaga la limpieza automática de archivos temporales y papelera de Sensor de almacenamiento. Tú decides cuándo liberar espacio.'
      Risk = 'Medio'; Source = 'Sophia Script, Win11Debloat, winutil'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\StorageSense\Parameters\StoragePolicy'; Name = '01'; Value = 0; Default = 1 }
      )
    }
    @{
      Id = 'sistema.bsod-detallado'; Category = 'sistema'
      Name = 'Pantalla azul con detalles'
      Detail = 'Muestra los detalles del error en la pantalla azul y el equipo se queda en ella en vez de reiniciarse. Útil para diagnosticar; requiere reinicio.'
      Risk = 'Bajo'; Source = 'AtlasOS, Sophia Script, winutil'; Profiles = @(); Group = $null; Restart = 'Reboot'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SYSTEM\CurrentControlSet\Control\CrashControl'; Name = 'DisplayParameters'; Value = 1; Default = 0 }
        @{ Type = 'Reg'; Path = 'HKLM:\SYSTEM\CurrentControlSet\Control\CrashControl'; Name = 'DisableEmoticon'; Value = 1; Default = 0 }
        @{ Type = 'Reg'; Path = 'HKLM:\SYSTEM\CurrentControlSet\Control\CrashControl'; Name = 'AutoReboot'; Value = 0; Default = 1 }
      )
    }
    @{
      Id = 'sistema.logon-detallado'; Category = 'sistema'
      Name = 'Mensajes detallados al iniciar y apagar'
      Detail = 'Muestra qué está haciendo Windows mientras inicia sesión y apaga. Útil para ver dónde se queda colgado.'
      Risk = 'Bajo'; Source = 'AtlasOS, Optimizer, winutil'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System'; Name = 'VerboseStatus'; Value = 1; Default = $null }
      )
    }
    @{
      Id = 'sistema.cierre-rapido'; Category = 'sistema'
      Name = 'Cierre rápido de apps colgadas'
      Detail = 'Windows cierra sin esperar las apps colgadas y las abiertas al apagar. Puedes perder trabajo sin guardar. Requiere reinicio.'
      Risk = 'Alto'; Source = 'AtlasOS, Optimizer'; Profiles = @(); Group = $null; Restart = 'Reboot'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKCU:\Control Panel\Desktop'; Name = 'AutoEndTasks'; Kind = 'String'; Value = '1'; Default = '0' }
        @{ Type = 'Reg'; Path = 'HKCU:\Control Panel\Desktop'; Name = 'HungAppTimeout'; Kind = 'String'; Value = '2000'; Default = '5000' }
        @{ Type = 'Reg'; Path = 'HKCU:\Control Panel\Desktop'; Name = 'WaitToKillAppTimeout'; Kind = 'String'; Value = '2000'; Default = '20000' }
      )
    }
    @{
      Id = 'sistema.reloj-utc'; Category = 'sistema'
      Name = 'Reloj de hardware en UTC'
      Detail = 'Windows guarda la hora del equipo en UTC. Solo para doble arranque con Linux; si no, el reloj saldrá mal. Requiere reinicio.'
      Risk = 'Medio'; Source = 'Optimizer, winutil'; Profiles = @(); Group = $null; Restart = 'Reboot'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SYSTEM\CurrentControlSet\Control\TimeZoneInformation'; Name = 'RealTimeIsUniversal'; Value = 1; Default = $null }
      )
    }
    @{
      Id = 'sistema.reinicio-sesion'; Category = 'sistema'
      Name = 'Sin inicio de sesión automático tras reiniciar'
      Detail = 'Tras reiniciar por una actualización, Windows no vuelve a abrir tu sesión ni tus apps solo. Tendrás que iniciar sesión tú.'
      Risk = 'Bajo'; Source = 'AtlasOS, Optimizer'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System'; Name = 'DisableAutomaticRestartSignOn'; Value = 1; Default = $null }
      )
    }
    @{
      Id = 'sistema.rsop'; Category = 'sistema'
      Name = 'Sin registro RSoP'
      Detail = 'Apaga el registro de directivas aplicadas (RSoP). Windows escribe menos datos de diagnóstico de directivas.'
      Risk = 'Bajo'; Source = 'AtlasOS, Optimizer'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\System'; Name = 'RSoPLogging'; Value = 0; Default = $null }
      )
    }
    @{
      Id = 'sistema.winsat'; Category = 'sistema'
      Name = 'Sin evaluación de rendimiento automática'
      Detail = 'Apaga la tarea que mide el rendimiento del equipo en segundo plano. Windows deja de hacer esas pruebas por su cuenta.'
      Risk = 'Bajo'; Source = 'Optimizer'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Task'; Path = '\Microsoft\Windows\Maintenance\'; Name = 'WinSAT'; State = 'Disabled' }
      )
    }
    @{
      Id = 'sistema.svchost-agrupar'; Category = 'sistema'
      Name = 'Agrupar servicios en menos svchost'
      Detail = 'Windows agrupa los servicios en menos procesos svchost y usa menos RAM. Si un servicio falla puede arrastrar a otros del mismo proceso. Requiere reinicio.'
      Risk = 'Medio'; Source = 'tinyOS, AtlasOS'; Profiles = @(); Group = $null; Restart = 'Reboot'; Reversible = $true
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SYSTEM\CurrentControlSet\Control'; Name = 'SvcHostSplitThresholdInKB'; Value = 2147483647; Default = 3670016 }
      )
    }
    @{
      Id = 'sistema.compactos'; Category = 'sistema'
      Name = 'Comprimir archivos del sistema (CompactOS)'
      Detail = 'Comprime los archivos de Windows y libera varios GB. Tarda varios minutos y gasta un poco de CPU al cargar archivos. Al deshacer, se descomprimen.'
      Risk = 'Medio'; Source = 'tinyOS, Velotic'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Custom'; Handler = 'CompactOS' }
      )
    }
    @{
      Id = 'sistema.almacenamiento-reservado'; Category = 'sistema'
      Name = 'Almacenamiento reservado'
      Detail = 'Desactiva el espacio que Windows reserva para actualizaciones y archivos temporales. Al deshacer, vuelve a activarlo.'
      Risk = 'Medio'; Source = 'Velotic'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'ReservedStorage' }
      )
    }
    @{
      Id = 'sistema.hello-face'; Category = 'sistema'
      Name = 'Reconocimiento facial de Windows Hello'
      Detail = 'Quita la opción de iniciar sesión con reconocimiento facial de Windows Hello. Para reinstalarla al deshacer se necesita Internet.'
      Risk = 'Medio'; Source = 'Velotic'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $true
      Actions = @(
        @{ Type = 'Capability'; Name = 'Hello.Face.20134' }
      )
    }
    @{
      Id = 'navegadores.brave'; Category = 'navegadores'
      Name = 'Brave sin extras'
      Detail = 'Apaga en Brave el chat de IA, las noticias, las recompensas, Talk, la VPN y la cartera. Brave queda como un navegador sencillo.'
      Risk = 'Bajo'; Source = 'Win11Debloat, winutil'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $true; Requires = 'Brave'
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\BraveSoftware\Brave'; Name = 'BraveAIChatEnabled'; Value = 0; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\BraveSoftware\Brave'; Name = 'BraveNewsDisabled'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\BraveSoftware\Brave'; Name = 'BraveRewardsDisabled'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\BraveSoftware\Brave'; Name = 'BraveTalkDisabled'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\BraveSoftware\Brave'; Name = 'BraveVPNDisabled'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\BraveSoftware\Brave'; Name = 'BraveWalletDisabled'; Value = 1; Default = $null }
      )
    }
    @{
      Id = 'navegadores.chrome-ia'; Category = 'navegadores'
      Name = 'Chrome sin IA'
      Detail = 'Apaga en Chrome las funciones de IA: Gemini, modo IA, ayuda para escribir, temas generados y comparar pestañas. Chrome queda sin asistentes de IA.'
      Risk = 'Bajo'; Source = 'Win11Debloat'; Profiles = @(); Group = $null; Restart = 'None'; Reversible = $true; Requires = 'Chrome'
      Actions = @(
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Google\Chrome'; Name = 'AIModeSettings'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Google\Chrome'; Name = 'ChromeSuggestionsSettings'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Google\Chrome'; Name = 'GeminiSettings'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Google\Chrome'; Name = 'GenAILocalFoundationalModelSettings'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Google\Chrome'; Name = 'SearchContentSharingSettings'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Google\Chrome'; Name = 'SmartTabSharingSettings'; Value = 1; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Google\Chrome'; Name = 'AutofillPredictionSettings'; Value = 2; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Google\Chrome'; Name = 'CreateThemesSettings'; Value = 2; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Google\Chrome'; Name = 'DevToolsGenAiSettings'; Value = 2; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Google\Chrome'; Name = 'FindAndFillWithGeminiSettings'; Value = 2; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Google\Chrome'; Name = 'HelpMeWriteSettings'; Value = 2; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Google\Chrome'; Name = 'HistorySearchSettings'; Value = 2; Default = $null }
        @{ Type = 'Reg'; Path = 'HKLM:\SOFTWARE\Policies\Google\Chrome'; Name = 'TabCompareSettings'; Value = 2; Default = $null }
      )
    }
  )
}
