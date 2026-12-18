# Quntur: main window (WPF). All visible text comes from lang\*.psd1; this file is ASCII only.
# The engine (guardian.ps1) always runs as a child process; this interface never changes the system on its own.
param([switch]$Tray, [string]$Shot)
$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
$Guardian = Join-Path $Root 'guardian.ps1'
$IsShot = [bool]$Shot
# Edition: shared reader lives in guardian.ps1 (inherited when launched via -UI); standalone runs define it here.
if (-not (Get-Command Get-QunturEdition -CommandType Function -ErrorAction SilentlyContinue)) {
  function Get-QunturEdition {
    $f = Join-Path $Root 'edition.txt'
    if (-not (Test-Path -LiteralPath $f)) { return '' }
    try { $e = ([IO.File]::ReadAllText($f)).Trim().ToLowerInvariant() } catch { return '' }
    if ($e -eq 'portable' -or $e -eq 'installed') { return $e }
    return ''
  }
}
# Portable edition: startup task, tray task and Start Menu shortcut cannot be created (only turned off if they already exist).
$script:Edition = Get-QunturEdition
$script:Portable = ($script:Edition -eq 'portable')
$script:TrayTaskOn = $false

# ---------- Start-up: STA, administrator, single instance ----------
if ([Threading.Thread]::CurrentThread.GetApartmentState() -ne 'STA') {
  $a = @('-NoProfile', '-STA', '-ExecutionPolicy', 'Bypass', '-File', $PSCommandPath)
  if ($Tray) { $a += '-Tray' }
  if ($Shot) { $a += @('-Shot', $Shot) }
  & powershell.exe @a
  return
}
$IsAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $IsShot -and -not $IsAdmin) {
  $a = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-WindowStyle', 'Hidden', '-File', ('"{0}"' -f $Guardian), '-UI')
  if ($Tray) { $a += '-Tray' }
  try { Start-Process powershell.exe -ArgumentList $a -Verb RunAs } catch { }
  return
}
$ShowEvt = $null; $Mutex = $null
if (-not $IsShot) {
  $created = $false
  $Mutex = New-Object Threading.Mutex($true, 'Local\Quntur.UI', [ref]$created)
  $ShowEvt = New-Object Threading.EventWaitHandle($false, [Threading.EventResetMode]::AutoReset, 'Local\Quntur.UI.Show')
  if (-not $created) { [void]$ShowEvt.Set(); return }
}

Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase, System.Xaml, System.Windows.Forms, System.Drawing
$AppId = 'InkaNode.Quntur'

# Shared with setup.ps1: native types, design tokens, language loader, window helpers, task and shortcut scriptblocks.
. (Join-Path $PSScriptRoot 'common.ps1')
# Updater logic (versions, URLs, SHA256 checks, workers). Only this UI checks for updates; guardian.ps1 stays offline.
. (Join-Path $PSScriptRoot 'update.ps1')
if (-not $IsShot) {
  [Quntur.Native]::HideConsole()
  # Before creating the WPF application and any window: the taskbar button stops being grouped as PowerShell.
  [void][Quntur.Native]::SetProcessAppId($AppId)
}
$app = $null
if (-not $IsShot) {
  $app = [Windows.Application]::Current
  if (-not $app) { $app = New-Object Windows.Application }
  $app.ShutdownMode = 'OnExplicitShutdown'
}


. (Join-Path $PSScriptRoot 'requires.ps1')

# ---------- Catalog, configuration, revision, journal ----------
# tweaks.psd1 goes over the node limit of Import-PowerShellDataFile in PS 5.1: it is loaded in restricted language (literals only).
$CatalogData = & { $sb = [scriptblock]::Create([IO.File]::ReadAllText((Join-Path $Root 'tweaks.psd1'))); $sb.CheckRestrictedLanguage([string[]]@(), [string[]]@('null', 'true', 'false'), $false); & $sb }
$Tweaks = @($CatalogData.Tweaks)
$ById = @{}; foreach ($t in $Tweaks) { $ById[$t.Id] = $t }
$CatIds = @($CatalogData.Categories | ForEach-Object { $_.Id })
$CatName = @{}; foreach ($c in $CatalogData.Categories) { $CatName[$c.Id] = $c.Name }
$CatIcon = @{ privacidad = 0xE72E; ia = 0xE99A; publicidad = 0xE8EC; apps = 0xE71D; edge = 0xE774; xbox = 0xE7FC; hardware = 0xE7F4; interfaz = 0xE771; navegadores = 0xE909; sistema = 0xE770 }
$TwIcon = @{
  'telemetria.politicas' = 0xE9D9; 'telemetria.servicios' = 0xE90F; 'telemetria.tareas' = 0xE823; 'actividad.historial' = 0xE81C
  'publicidad.id' = 0xE77B; 'ia.copilot' = 0xE99A; 'ia.recall' = 0xE722; 'publicidad.sugerencias' = 0xE82F; 'publicidad.widgets' = 0xECA5
  'busqueda.web' = 0xE721; 'apps.bing' = 0xE909; 'apps.office' = 0xE715; 'apps.multimedia' = 0xE8B2; 'apps.telefono' = 0xE8EA
  'apps.teams' = 0xE716; 'apps.extras' = 0xE7B8; 'apps.onedrive' = 0xE753; 'edge.bloqueo' = 0xEA18; 'edge.quitar' = 0xE74D; 'xbox.app' = 0xE7FC
  'xbox.minimo' = 0xE7FC; 'xbox.quitado' = 0xE7FC; 'hardware.igpu' = 0xE7F4
  'privacidad.diagnostico-extra' = 0xE9D9; 'privacidad.errores-extra' = 0xE783; 'privacidad.pca' = 0xE7BA; 'privacidad.experimentacion' = 0xE9A0; 'privacidad.voz' = 0xE720; 'privacidad.entrada' = 0xE765; 'privacidad.idioma-web' = 0xE775; 'privacidad.recientes' = 0xE81C; 'privacidad.sincronizacion' = 0xE895; 'privacidad.ubicacion' = 0xE81D; 'privacidad.buscar-dispositivo' = 0xE707; 'privacidad.consentimiento-apps' = 0xE72E; 'privacidad.servicios-extra' = 0xE90F; 'ia.recall-usuario' = 0xE722; 'ia.paint' = 0xE790; 'ia.notepad' = 0xE70B; 'publicidad.spotlight' = 0xE7B5; 'publicidad.inicio-recomendado' = 0xE8FC; 'publicidad.avisos-sugeridos' = 0xE7E7; 'publicidad.telefono-inicio' = 0xE8EA; 'publicidad.lapiz' = 0xEDC6; 'edge.ia' = 0xE99A; 'edge.anuncios' = 0xE8EC; 'edge.telemetria' = 0xE9D9; 'edge.predeterminado' = 0xE774
  'apps.3d-realidad' = 0xF158; 'apps.bing-extra' = 0xE721; 'apps.skype-mensajes' = 0xE8BD; 'apps.notas-office-extra' = 0xE70B; 'apps.utilidades-extra' = 0xE722; 'apps.pcmanager-familia' = 0xE716; 'apps.windows365-rdp' = 0xE8AF; 'apps.patrocinadas' = 0xE7BF; 'apps.teams-bloqueo' = 0xE72E; 'xbox.dvr' = 0xE714; 'xbox.barra-avisos' = 0xE7E7; 'xbox.apps-extra' = 0xE7FC; 'hardware.inicio-rapido' = 0xE7E8; 'hardware.wpbt' = 0xE950; 'hardware.metadatos' = 0xE772; 'hardware.sleepstudy' = 0xE83F; 'interfaz.chat' = 0xE8F2; 'interfaz.barra-botones' = 0xE721; 'interfaz.barra-izquierda' = 0xE76B; 'interfaz.finalizar-tarea' = 0xE711; 'interfaz.explorer-vista' = 0xE8B7; 'interfaz.ventanas' = 0xE737; 'interfaz.transparencia' = 0xE790; 'interfaz.navegacion-explorer' = 0xE91B; 'interfaz.explorer-detalles' = 0xE8FD; 'interfaz.pantalla-bloqueo' = 0xE72E; 'interfaz.menu-clasico' = 0xE700
  'edge.game-assist' = 0xE7FC; 'privacidad.portapapeles' = 0xE77F; 'hardware.hibernacion' = 0xE708; 'interfaz.explorer-inicio' = 0xE80F; 'interfaz.inicio-nube' = 0xE753; 'interfaz.unidades-duplicadas' = 0xE88E; 'interfaz.mouse-precision' = 0xE962; 'interfaz.sticky-keys' = 0xE765
  'apps.servicios-sin-uso' = 0xE713; 'apps.fax' = 0xE749
  'apps.basicas' = 0xE8A9; 'apps.codecs' = 0xE8B2; 'apps.paint3d' = 0xE790; 'apps.patrocinadas-extra' = 0xE7BF
  'sistema.almacenamiento-reservado' = 0xE8B7; 'apps.openssh-cliente' = 0xE756; 'apps.powershell-ise' = 0xE756; 'apps.vbscript' = 0xE756
  'edge.modo-ie' = 0xE774; 'sistema.hello-face' = 0xE77B; 'apps.administracion-impresion' = 0xE749
  'privacidad.telemetria-cv' = 0xE9D9; 'privacidad.ubicacion-acceso' = 0xE707; 'privacidad.apps-segundo-plano' = 0xE71D; 'privacidad.mfu' = 0xE81C; 'privacidad.sincronizacion-extra' = 0xE895; 'privacidad.experiencias-compartidas' = 0xE8C8; 'privacidad.consejos-en-linea' = 0xE946; 'privacidad.mrt-informes' = 0xEA18; 'privacidad.compat-motor' = 0xE713; 'privacidad.licencia-ticket' = 0xE8D7; 'privacidad.dev-telemetria' = 0xE943; 'privacidad.insider' = 0xE7BA; 'privacidad.oobe' = 0xE73E; 'privacidad.explorer-web' = 0xE838; 'privacidad.asistencia-remota' = 0xE716; 'privacidad.tareas-ceip-extra' = 0xE9D9; 'privacidad.tareas-office' = 0xE8A7; 'privacidad.servicios-diag' = 0xE9D9; 'privacidad.errores-microsoft' = 0xE7BA; 'privacidad.portapapeles-historial' = 0xE77F; 'privacidad.voz-activacion' = 0xE720; 'privacidad.ubicacion-politicas' = 0xE707; 'privacidad.recientes-al-salir' = 0xE81C; 'privacidad.medios-metadatos' = 0xE8B2; 'privacidad.consentimiento-capacidades' = 0xE77B; 'privacidad.tareas-familia' = 0xE716; 'privacidad.ceip-sqm-ruta' = 0xE9D9; 'busqueda.bing-extra' = 0xE721; 'busqueda.nube' = 0xE753; 'busqueda.destacados' = 0xE721; 'busqueda.historial' = 0xE81C; 'busqueda.cortana' = 0xE720; 'busqueda.remoto' = 0xE774; 'ia.copilot-barra' = 0xE99A; 'ia.consentimiento-ia' = 0xE99A; 'publicidad.contenido-suscrito' = 0xE789; 'publicidad.inicio-recomendado-hklm' = 0xE80F; 'publicidad.notificaciones-off' = 0xE7ED; 'publicidad.centro-notificaciones' = 0xE7ED; 'publicidad.spotlight-equipo' = 0xE91B; 'publicidad.bloqueo-sugerencias' = 0xE72E; 'publicidad.experiencias-personalizadas' = 0xE789; 'publicidad.id-equipo' = 0xE8D7; 'publicidad.cdp-promo' = 0xE7BF; 'publicidad.widgets-boton' = 0xE7C4; 'publicidad.widgets-politica' = 0xE7C4; 'apps.recortes' = 0xE8C8; 'apps.groupme' = 0xE716; 'apps.promo-terceros' = 0xE7BF; 'apps.oem' = 0xE74C; 'edge.errores-cartera' = 0xE774; 'edge.telemetria-extra' = 0xE9D9; 'edge.barra-lateral-extra' = 0xE774; 'edge.colecciones-insider' = 0xE8F1; 'edge.pagina-nueva-extra' = 0xE80F; 'edge.ia-extra' = 0xE99A; 'edge.busqueda-bing' = 0xE721; 'xbox.barra-nexus' = 0xE7FC; 'xbox.pantalla-completa' = 0xE7F4; 'xbox.tareas-guardado' = 0xE753; 'hardware.hibernar-menu' = 0xE7E8; 'hardware.standby-moderno' = 0xE708; 'hardware.nvidia-telemetria' = 0xE9D9; 'hardware.indexado' = 0xE721; 'hardware.superfetch' = 0xE950; 'hardware.sensores' = 0xE706; 'hardware.archivos-sin-conexion' = 0xE8B7; 'interfaz.tema-oscuro' = 0xE790; 'interfaz.snap-layouts' = 0xE7C4; 'interfaz.menu-rapido' = 0xE713; 'interfaz.imprimir-pantalla' = 0xE91B; 'interfaz.retardo-inicio' = 0xE7E8; 'interfaz.ajustes-inicio' = 0xE713; 'interfaz.barra-agrupar' = 0xE7C4; 'interfaz.inicio-lista' = 0xE71D; 'interfaz.animaciones' = 0xE771; 'interfaz.autoplay' = 0xE8B2; 'interfaz.casillas' = 0xE73E; 'interfaz.nombre-acceso-directo' = 0xE8E5; 'interfaz.teclas-accesibilidad' = 0xE765; 'interfaz.teclado-tactil' = 0xE765; 'interfaz.explorer-vinculos' = 0xE838; 'interfaz.nav-onedrive' = 0xE753; 'interfaz.bloqueo-camara' = 0xE72E; 'interfaz.alt-tab' = 0xE7C4; 'interfaz.inicio-sin-todas-apps' = 0xE71D; 'interfaz.ultimo-activo' = 0xE7C4; 'interfaz.letras-unidad' = 0xE8B7; 'sistema.rutas-largas' = 0xE8B7; 'sistema.storage-sense' = 0xE74D; 'sistema.bsod-detallado' = 0xE7BA; 'sistema.logon-detallado' = 0xE946; 'sistema.cierre-rapido' = 0xE7E8; 'sistema.reloj-utc' = 0xE787; 'sistema.reinicio-sesion' = 0xE72E; 'sistema.rsop' = 0xE713; 'sistema.winsat' = 0xE9D9; 'sistema.svchost-agrupar' = 0xE770; 'sistema.compactos' = 0xE8B7; 'navegadores.brave' = 0xE909; 'navegadores.chrome-ia' = 0xE99A
}
$RevKey = @{
  'ia.copilot' = 'rev.copilot'; 'publicidad.widgets' = 'rev.widgets'; 'busqueda.web' = 'rev.bing'; 'apps.bing' = 'rev.store'
  'apps.office' = 'rev.store'; 'apps.multimedia' = 'rev.store'; 'apps.telefono' = 'rev.store1'; 'apps.teams' = 'rev.teams'
  'apps.extras' = 'rev.store'; 'edge.quitar' = 'rev.edge'; 'xbox.app' = 'rev.store'
}
$ConfigFile = Join-Path $Root 'config.json'
$RevisionFile = Join-Path $Root 'revision.json'
$LogFile = Join-Path $Root 'guardian.log'
$JournalFile = Join-Path $Root 'registro.jsonl'
$Profiles = 'Seguro', 'Equilibrado', 'Agresivo'

function Read-JsonFile([string]$f) {
  if (Test-Path $f) { try { Get-Content -LiteralPath $f -Raw -Encoding UTF8 | ConvertFrom-Json } catch { $null } }
}
function Write-JsonFile([string]$f, $obj) {
  $tmp = "$f.tmp"
  [IO.File]::WriteAllText($tmp, (ConvertTo-Json -InputObject $obj -Depth 10), (New-Object Text.UTF8Encoding $false))
  Move-Item -LiteralPath $tmp -Destination $f -Force
}
# Same rule as Get-Selection in the engine: known ids and, per group, the first one in the catalog.
function Get-Selection($want) {
  $seen = @{}
  @(foreach ($t in $Tweaks) {
      if ($want -notcontains $t.Id) { continue }
      if ($t.Group) { if ($seen[$t.Group]) { continue }; $seen[$t.Group] = $true }
      $t.Id
    })
}
function Read-Config {
  $o = Read-JsonFile $ConfigFile
  $lang = 'auto'; $tray = $true; $prof = $null
  if ($o) {
    $want = @(@($o.enabled) | Where-Object { $ById.ContainsKey([string]$_) })
    if ($o.lang -and ($LangCodes -contains [string]$o.lang)) { $lang = [string]$o.lang }
    if ($null -ne $o.tray) { $tray = [bool]$o.tray }
    if ($Profiles -contains [string]$o.profile) { $prof = [string]$o.profile }
  }
  else {
    $want = @(foreach ($t in $Tweaks) {
        if ($t.Id -ne 'xbox.minimo' -and -not @($t.Actions | Where-Object { $_.Type -in 'ReservedStorage', 'Capability' }).Count) { $t.Id }
      })
  }
  $script:Cfg = @{ profile = $prof; lang = $lang; tray = $tray }
  if ($o -and $o.update) { $script:UpdCfg = ConvertTo-QunturUpdateCfg $o.update }
  # "off": ids turned off on purpose (the engine does not re-adopt them even if they are already in place on the system)
  $script:OffSet = New-Object 'System.Collections.Generic.HashSet[string]'
  if ($o -and $o.off) { foreach ($i in @($o.off)) { if ($ById.ContainsKey([string]$i)) { [void]$script:OffSet.Add([string]$i) } } }
  # "keep": apps kept inside a tweak that removes several (name exactly as in the catalog); an old config.json does not have it
  $script:KeepSet = New-Object 'System.Collections.Generic.HashSet[string]' (, [StringComparer]::Ordinal)
  if ($o -and $o.keep) { foreach ($i in @($o.keep)) { if ($i -is [string] -and $i) { [void]$script:KeepSet.Add($i) } } }
  $script:Applied = New-Object 'System.Collections.Generic.HashSet[string]'
  foreach ($i in (Get-Selection $want)) { [void]$script:Applied.Add($i) }
  $script:Target = New-Object 'System.Collections.Generic.HashSet[string]' (, $script:Applied)
}
function Get-ProfileIds([string]$p) { @($Tweaks | Where-Object { $_.Profiles -contains $p } | ForEach-Object { $_.Id }) }
function Get-ProfileOf($set) {
  foreach ($p in $Profiles) {
    $ids = Get-ProfileIds $p
    if ($ids.Count -eq $set.Count -and -not @($ids | Where-Object { -not $set.Contains($_) }).Count) { return $p }
  }
  'Personalizado'
}
function Save-Config($set) {
  $ids = @($Tweaks | Where-Object { $set.Contains($_.Id) } | ForEach-Object { $_.Id })
  $p = Get-ProfileOf $set
  $prof = if ($p -eq 'Personalizado') { $null } else { $p }
  # What was applied and is no longer in $set was turned off on purpose: it goes to "off". What is active again leaves "off".
  foreach ($t in $Tweaks) {
    if ($set.Contains($t.Id)) { [void]$script:OffSet.Remove($t.Id) }
    elseif ($script:Applied.Contains($t.Id)) { [void]$script:OffSet.Add($t.Id) }
  }
  $offIds = @($Tweaks | Where-Object { $script:OffSet.Contains($_.Id) } | ForEach-Object { $_.Id })
  $keepIds = [string[]]@($script:KeepSet)
  Write-JsonFile $ConfigFile ([ordered]@{ version = 2; profile = $prof; enabled = $ids; off = $offIds; keep = $keepIds; lang = $script:Cfg.lang; tray = $script:Cfg.tray; update = (Get-UpdateOut) })
  $script:Cfg.profile = $prof
}
# Engine notes: objects { k, a } (language key and arguments); the text is only built here, in the current language.
# A note that is a plain string (old revision.json) is shown as it is.
function Format-Note($n) {
  if ($n -is [string]) { return $n }
  $v = @{}
  if ($n.a) { foreach ($p in $n.a.PSObject.Properties) { $v[$p.Name] = $p.Value } }
  if ($v.ContainsKey('id') -and $v['id']) {
    $id = [string]$v['id']
    $v['tw'] = T "tw.$id.name" $null $(if ($ById.ContainsKey($id)) { $ById[$id].Name } else { $id })
  }
  T ([string]$n.k) $v
}
# revision.json: in check mode the notes are what is out of place
function Read-Revision {
  $script:Out = @{}; $script:LastAt = $null
  $o = Read-JsonFile $RevisionFile
  if (-not $o) { return }
  try { $script:LastAt = [datetime]::ParseExact([string]$o.at, 'yyyy-MM-ddTHH:mm:ss', [Globalization.CultureInfo]::InvariantCulture) } catch { }
  if ($o.mode -eq 'check' -and $o.notes) {
    foreach ($p in $o.notes.PSObject.Properties) { if ($ById.ContainsKey($p.Name)) { $script:Out[$p.Name] = @($p.Value) } }
  }
}
function Get-OutCount([string]$id) {
  if ($script:Applied.Contains($id) -and $script:Out.ContainsKey($id) -and -not (Get-UnmetRequirement $ById[$id] $script:Target $script:KeepSet)) { @($script:Out[$id]).Count } else { 0 }
}
function Get-OutIds { @($Tweaks | Where-Object { (Get-OutCount $_.Id) -gt 0 } | ForEach-Object { $_.Id }) }
function Get-Diff {
  @{ Add = @($Tweaks | Where-Object { $script:Target.Contains($_.Id) -and -not $script:Applied.Contains($_.Id) } | ForEach-Object { $_.Id })
     Del = @($Tweaks | Where-Object { $script:Applied.Contains($_.Id) -and -not $script:Target.Contains($_.Id) } | ForEach-Object { $_.Id }) }
}
# Log panel: built from registro.jsonl (data), not from guardian.log, so it follows the app language.
function Read-LogText {
  $rows = @()
  if (Test-Path -LiteralPath $JournalFile) { try { $rows = @(Get-Content -LiteralPath $JournalFile -Tail 30 -Encoding UTF8) } catch { $rows = @() } }
  $cul = try { [Globalization.CultureInfo]::GetCultureInfo($script:Lang) } catch { [Globalization.CultureInfo]::CurrentUICulture }
  $lines = New-Object System.Collections.Generic.List[string]
  foreach ($r in $rows) {
    $o = try { $r | ConvertFrom-Json } catch { $null }
    if (-not $o -or @('check', 'fix', 'undo') -notcontains [string]$o.mode) { continue }
    $when = try { [datetime]::ParseExact([string]$o.at, 'yyyy-MM-ddTHH:mm:ss', [Globalization.CultureInfo]::InvariantCulture).ToString('g', $cul) } catch { [string]$o.at }
    $lines.Add($when + ' ' + (T "run.$($o.mode)" @{ n = [int]$o.n }))
    foreach ($n in @($o.notes)) { if ($n) { $lines.Add('   ' + (Format-Note $n)) } }
  }
  if (-not $lines.Count) { return (T 'log.empty') }
  (@($lines | Select-Object -Last 60)) -join "`n"
}

# ---------- Interface state ----------
$VM = [Quntur.Bag]::new()
$Rows = @{}; $CatBags = @{}; $NavBags = @()
$script:Page = 'inicio'; $script:Selected = $null; $script:Query = ''; $script:Busy = $false; $script:Live = $false
$script:Compact = $false; $script:Drawer = $false; $script:DlgMode = $null; $script:DlgIds = @(); $script:DlgSolo = $false
$script:Quitting = $false; $script:MicaOn = $false; $script:Dark = $true; $script:Opener = $null
$script:OptTask = $false; $script:OptStart = $false
# Updater: UpdCfg mirrors config.json "update"; UpdInfo = the newer release found (or $null); UpdBusy = '' | 'check' | 'apply'.
$script:AppVersion = Get-QunturVersion $Root
$script:UpdOk = [bool](Get-QunturAssetName $script:Edition)
$script:UpdCfg = ConvertTo-QunturUpdateCfg $null
$script:UpdInfo = $null; $script:UpdBusy = ''; $script:UpdErr = $false; $script:UpdBarOff = $false; $script:UpdAuto = $false; $script:UpdSetting = $false
$script:UpdSt = @{ k = 'upd.st.idle'; a = $null }

# Option switches: ready = no run/probe in flight. In portable a switch is also locked unless its task/shortcut already exists.
function Set-OptReady([bool]$ready) {
  $note = $script:Portable
  $VM.Begin()
  $VM['OptReady'] = $ready
  $VM['OptTaskEn'] = ($ready -and (-not $script:Portable -or $script:OptTask))
  $VM['OptTrayEn'] = ($ready -and (-not $script:Portable -or $script:TrayTaskOn))
  $VM['OptStartEn'] = ($ready -and (-not $script:Portable -or $script:OptStart))
  $VM['NoteTaskVis'] = (Vis ($note -and -not $script:OptTask))
  $VM['NoteTrayVis'] = (Vis ($note -and -not $script:TrayTaskOn))
  $VM['NoteStartVis'] = (Vis ($note -and -not $script:OptStart))
  $VM.End()
}
Read-Config
Read-Revision
$script:Lang = if ($Cfg.lang -eq 'auto') { Get-SystemLang } else { $Cfg.lang }

# ---------- Window ----------
$win = Import-QunturXaml (Join-Path $PSScriptRoot 'ui.xaml')
$win.DataContext = $VM
$ui = @{}
foreach ($n in 'Root', 'Body', 'NavCol', 'Search', 'NavList', 'NavHost', 'NavInd', 'Content', 'DetailCol', 'PageScroll', 'CatList', 'RowList', 'XboxList',
  'LangBox', 'TogTask', 'TogTray', 'TogStart', 'BtnOpenDir', 'BtnOpenLog', 'BtnWeb', 'Detail', 'BtnFixOne', 'BtnDetClose', 'BtnDiscard', 'BtnReview',
  'BtnLog', 'LogBox', 'Toast', 'BtnToastClose', 'DlgOverlay', 'DlgScroll', 'DlgAdd', 'DlgDel', 'DlgHardBar', 'BtnDlgOk', 'BtnDlgCancel', 'BtnMin', 'BtnMax',
  'AppList', 'DetailScroll', 'BtnClose', 'BtnCheck', 'BtnRam', 'BtnMx', 'MxList', 'BtnFix', 'HeroBg', 'HeroIc', 'SegHost', 'SegInd', 'SegSeguro', 'SegEquilibrado', 'SegAgresivo',
  'UpdSrcBox', 'TogUpdAuto', 'BtnUpdCheck', 'BtnUpdApply', 'BtnUpdFile', 'BtnUpdDir', 'BtnUpdBar', 'BtnUpdDismiss') {
  $ui[$n] = $win.FindName($n)
}
# Window icon (taskbar and Alt+Tab). WPF (WIC) reads the PNG frames of the .ico; if that fails the 256 px PNG is used.
$IconOk = Set-WindowIcon $win @($Ico, (Join-Path $Root 'brand\quntur-256.png'))

# ---------- Theme and Mica ----------
$OsBuild = [Environment]::OSVersion.Version.Build
function Set-Theme([bool]$dark) {
  $script:Dark = $dark
  Set-ThemeResources $win $dark $script:MicaOn
  $script:StatusBrushDirty = $true
}
# Window identity in the shell: same AppUserModelID as Quntur.lnk and the relaunch icon, whatever the origin
# (shortcut, tray task or guardian.ps1 -UI). It has to run once the HWND exists.
function Set-AppIdentity {
  try {
    $h = (New-Object Windows.Interop.WindowInteropHelper $win).EnsureHandle()
    $cmd = '"{0}" -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "{1}" -UI' -f $PsExe, $Guardian
    [Quntur.LinkId]::SetWindowProps($h, $AppId, $cmd, ($Ico + ',0'), 'Quntur')
  } catch { Write-UiLog ('window app id: ' + $_.Exception.Message) }
}
function Initialize-Backdrop { $script:MicaOn = Enable-Backdrop $win $script:Dark }

# ---------- Rows, navigation and pages ----------
function Get-TwName($t) { T "tw.$($t.Id).name" $null $t.Name }
function Get-TwDesc($t) { T "tw.$($t.Id).desc" $null $t.Detail }
function Get-CatText($id, $part) { T "cat.$id.$part" $null $(if ($part -eq 'name') { $CatName[$id] } else { '' }) }
function Get-RevNote($t) { if ($t.Reversible) { '' } else { T $(if ($RevKey.ContainsKey($t.Id)) { $RevKey[$t.Id] } else { 'rev.store' }) } }

function Initialize-Rows {
  foreach ($t in $Tweaks) { $b = [Quntur.Bag]::new(); $b['Id'] = $t.Id; $b['Icon'] = (Glyph $TwIcon[$t.Id]); $b['Selected'] = $false; $Rows[$t.Id] = $b }
  foreach ($c in $CatIds) { $b = [Quntur.Bag]::new(); $b['Id'] = $c; $b['Icon'] = (Glyph $CatIcon[$c]); $CatBags[$c] = $b }
  $ui.CatList.ItemsSource = [object[]]@(foreach ($c in $CatIds) { $CatBags[$c] })
}
# Detail column only on pages with a list (Home and Settings use the full width)
function Set-DetailCol { if (-not $script:Compact) { $ui.DetailCol.Width = [Windows.GridLength]::new($(if ($script:Page -eq 'inicio' -or $script:Page -eq 'ajustes') { 0 } else { 320 })) } }
function Update-Row($t) {
  $id = $t.Id; $b = $Rows[$id]
  $req = Get-UnmetRequirement $t $script:Target $script:KeepSet
  $a = $script:Applied.Contains($id); $g = $script:Target.Contains($id) -and -not $req; $n = Get-OutCount $id
  $ico = ''; $reason = ''
  if ($req) {
    $kind = 'off'; $txt = T 'mx.na'
    $reason = T $req.Key @{ app = $req.App }
  }
  elseif ($a -ne $g) { $kind = 'pend'; $txt = T $(if ($g) { 'st.add' } else { 'st.del' }) }
  elseif (-not $a) { $kind = 'off'; $txt = T 'st.off' }
  elseif ($n -gt 0) { $kind = 'out'; $txt = T 'st.out' @{ n = $n }; $ico = Glyph 0xE7BA }
  else { $kind = 'ok'; $txt = T 'st.ok'; $ico = Glyph 0xE73E }
  $b.Begin()
  $b['Name'] = Get-TwName $t; $b['Desc'] = Get-TwDesc $t
  $b['RequirementReason'] = $reason; $b['RequirementVis'] = (Vis ([bool]$req))
  $b['Idle'] = (-not $script:Busy -and -not $req)
  $b['Checked'] = $g; $b['ToggleText'] = T $(if ($g) { 'tog.on' } else { 'tog.off' })
  $b['SKind'] = $kind; $b['SText'] = $txt; $b['SIcon'] = $ico; $b['SIconVis'] = (Vis ($ico -ne ''))
  $b['OutVis'] = (Vis ($n -gt 0 -and $g)); $b['OutIcon'] = ($n -gt 0 -and $g)
  $b['RiskKind'] = $t.Risk; $b['RiskText'] = T "risk.$($t.Risk)"; $b['RiskTip'] = T "risk.tip.$($t.Risk)"
  $b['Selected'] = ($script:Selected -eq $id)
  $b.End()
}
function Update-AllRows { foreach ($t in $Tweaks) { Update-Row $t } }
function Get-CatOut([string]$c) { @($Tweaks | Where-Object { $_.Category -eq $c -and (Get-OutCount $_.Id) -gt 0 }).Count }
function Get-TotalOut { @(Get-OutIds).Count }

function Update-Nav {
  $items = New-Object System.Collections.Generic.List[object]
  $items.Add(@('inicio', (T 'nav.home'), 0xE80F, 0))
  foreach ($c in $CatIds) { $items.Add(@($c, (Get-CatText $c 'name'), $CatIcon[$c], (Get-CatOut $c))) }
  $items.Add(@('sep', '', 0, 0))
  $items.Add(@('ajustes', (T 'nav.settings'), 0xE713, 0))
  if ($NavBags.Count -ne $items.Count) {
    $script:NavBags = @(foreach ($i in $items) { [Quntur.Bag]::new() })
    $ui.NavList.ItemsSource = [object[]]$script:NavBags
  }
  for ($k = 0; $k -lt $items.Count; $k++) {
    $i = $items[$k]; $b = $NavBags[$k]; $sep = ($i[0] -eq 'sep')
    $b.Begin()
    $b['Id'] = $i[0]; $b['Name'] = $i[1]; $b['Icon'] = $(if ($sep) { '' } else { Glyph $i[2] })
    $b['Current'] = ($i[0] -eq $script:Page); $b['Count'] = [string]$i[3]; $b['CountVis'] = (Vis ($i[3] -gt 0 -and -not $script:Compact))
    $b['LblVis'] = (Vis (-not $script:Compact)); $b['ItemVis'] = (Vis (-not $sep)); $b['SepVis'] = (Vis $sep)
    $b.End()
  }
}
function Get-WhenText {
  if (-not $script:LastAt) { return '-' }
  if ($script:LastAt.Date -eq (Get-Date).Date) { return (T 'last.now' @{ h = $script:LastAt.ToString('HH:mm') }) }
  $script:LastAt.ToString('g')
}
function Update-Home {
  $n = Get-TotalOut
  $prof = Get-ProfileOf $script:Target; $pa = Get-ProfileOf $script:Applied
  $when = Get-WhenText
  $selectable = @($Tweaks | Where-Object { -not $_.Group }).Count + @($Tweaks | Where-Object { $_.Group } | ForEach-Object { $_.Group } | Select-Object -Unique).Count
  $VM.Begin()
  if ($n -gt 0) {
    $VM['HeroTitle'] = T 'home.out' @{ n = $n }; $VM['HeroDesc'] = T 'home.out.d' @{ when = $when }; $VM['HeroIcon'] = (Glyph 0xE7BA)
    $ui.HeroBg.SetResourceReference([Windows.Shapes.Shape]::FillProperty, 'CautionBg'); $ui.HeroIc.SetResourceReference([Windows.Controls.TextBlock]::ForegroundProperty, 'Caution')
    $VM['FixText'] = T 'home.fix' @{ n = $n }; $VM['FixVis'] = (Vis $true)
  }
  else {
    $VM['HeroTitle'] = T 'home.ok'; $VM['HeroDesc'] = T 'home.ok.d' @{ when = $when }; $VM['HeroIcon'] = (Glyph 0xEA18)
    $ui.HeroBg.SetResourceReference([Windows.Shapes.Shape]::FillProperty, 'SuccessBg'); $ui.HeroIc.SetResourceReference([Windows.Controls.TextBlock]::ForegroundProperty, 'Success')
    $VM['FixVis'] = (Vis $false)
  }
  $active = @($Tweaks | Where-Object { $script:Applied.Contains($_.Id) -and -not (Get-UnmetRequirement $_ $script:Target $script:KeepSet) }).Count
  $VM['ProfApplied'] = T 'home.prof.d' @{ p = (T "prof.$pa"); a = $active; t = $selectable }
  $VM['ProfNote'] = T "prof.d.$prof"
  foreach ($p in $Profiles) { $VM["Is$p"] = ($prof -eq $p) }
  $VM.End()
  foreach ($c in $CatIds) {
    $list = @($Tweaks | Where-Object { $_.Category -eq $c -and -not $_.Group })
    $on = @($list | Where-Object { $script:Applied.Contains($_.Id) -and -not (Get-UnmetRequirement $_ $script:Target $script:KeepSet) }).Count; $o = Get-CatOut $c; $b = $CatBags[$c]
    $b.Begin()
    $b['Name'] = Get-CatText $c 'name'; $b['Desc'] = Get-CatText $c 'desc'
    if ($o -gt 0) { $b['SKind'] = 'out'; $b['SText'] = T 'st.out' @{ n = $o }; $b['SIcon'] = (Glyph 0xE7BA); $b['SIconVis'] = (Vis $true) }
    else { $b['SKind'] = $(if ($on) { 'ok' } else { 'off' }); $b['SText'] = T 'home.cat.on' @{ on = $on; n = $list.Count }; $b['SIcon'] = (Glyph 0xE73E); $b['SIconVis'] = (Vis ($on -gt 0)) }
    $b.End()
  }
}
function Update-Pending {
  $d = Get-Diff; $n = $d.Add.Count + $d.Del.Count
  $busyApply = ($script:Busy -and $script:BusyKind -ne 'check')
  $VM.Begin()
  $VM['PendVis'] = (Vis ($n -gt 0 -or $busyApply))
  if ($n -gt 0) {
    $parts = @(); if ($d.Add.Count) { $parts += T 'pend.add' @{ n = $d.Add.Count } }; if ($d.Del.Count) { $parts += T 'pend.del' @{ n = $d.Del.Count } }
    $VM['PendTitle'] = T 'pend.n' @{ n = $n }; $VM['PendDetail'] = (($parts -join ', ') + '. ' + (T 'pend.note'))
  }
  $VM.End()
}
function Update-Detail {
  $t = if ($script:Selected) { $ById[$script:Selected] } else { $null }
  $isList = ($script:Page -ne 'inicio' -and $script:Page -ne 'ajustes')
  $VM.Begin()
  if ($t) {
    $n = Get-OutCount $t.Id
    $VM['DRow'] = $Rows[$t.Id]; $VM['DName'] = Get-TwName $t; $VM['DIcon'] = (Glyph $TwIcon[$t.Id]); $VM['DDesc'] = Get-TwDesc $t
    $VM['DOutVis'] = (Vis ($n -gt 0)); $VM['DNotes'] = [object[]]@($(if ($script:Out.ContainsKey($t.Id)) { @($script:Out[$t.Id]) | ForEach-Object { Format-Note $_ } } else { @() }))
    $VM['DUndo'] = $(if ($t.Reversible) { (T 'det.yes') + ' ' + (T 'saved') } else { Get-RevNote $t })
    $VM['DRestart'] = T $(if ($t.Restart -eq 'None') { 'det.norestart' } else { 'det.yes' })
    $VM['DActs'] = [object[]](Get-ActRows $t)
    $ka = @(Get-KeepActs $t)
    $kept = @($ka | Where-Object { $script:KeepSet.Contains([string]$_.Name) }).Count
    $VM['DApps'] = [object[]]@(Get-AppRows $t); $VM['DAppsVis'] = (Vis ($ka.Count -gt 0))
    $VM['DAppsHead'] = (T 'det.apps') + $(if ($kept -gt 0) { ' - ' + (T 'det.apps.kept' @{ n = $kept }) } else { '' })
  }
  $show = ($isList -and (-not $script:Compact -or ($script:Drawer -and $t)))
  $VM['DetailVis'] = (Vis $show); $VM['DEmptyVis'] = (Vis (-not $t)); $VM['DFullVis'] = (Vis ([bool]$t)); $VM['DCloseVis'] = (Vis $script:Compact)
  $VM.End()
}
# Apps that a tweak removes (Appx 'Absent') when there are 2 or more and it is not a Group tweak: each one can be kept (checkbox list in the detail)
function Get-KeepActs($t) {
  if ($t.Group) { return }
  $l = @($t.Actions | Where-Object { $_.Type -eq 'Appx' -and $_.State -eq 'Absent' })
  if ($l.Count -ge 2) { $l }
}
# One row per app: checked = Quntur removes it, unchecked = it is kept. Friendly name if installed (AppInfo), otherwise the package name without asterisks.
function Get-AppRows($t) {
  foreach ($a in @(Get-KeepActs $t)) {
    $n = [string]$a.Name
    $info = if ($null -ne $script:AppInfo) { $script:AppInfo[$n] } else { $null }
    $inst = ($null -eq $script:AppInfo) -or ($info -and $info.Installed)
    $plain = $n -replace '\*', ''
    $title = if ($info -and $info.Title) { [string]$info.Title } else { $plain }
    $sub = if (-not $inst) { T 'app.absent' } elseif ($title -ne $plain) { $plain } else { '' }
    $b = [Quntur.Bag]::new()
    $b['Pkg'] = $n; $b['Name'] = $title; $b['Sub'] = $sub; $b['SubVis'] = (Vis ($sub -ne ''))
    $b['Checked'] = (-not $script:KeepSet.Contains($n)); $b['Idle'] = (-not $script:Busy); $b['Dim'] = [double]$(if ($inst) { 1.0 } else { 0.5 })
    $b
  }
}
# Actions of the tweak, grouped by type (technical text taken from the catalog)
function Get-ActRows($t) {
  $groups = [ordered]@{}
  foreach ($a in $t.Actions) {
    $k = if ($a.Type -eq 'Custom') { $a.Handler } else { $a.Type }
    if (-not $groups.Contains($k)) { $groups[$k] = New-Object System.Collections.Generic.List[object] }
    $groups[$k].Add($a)
  }
  foreach ($k in $groups.Keys) {
    $l = $groups[$k]; $n = $l.Count
    switch ($k) {
      'Reg' {
        $lab = T 'act.reg' @{ n = $n }
        $txt = (@($l | Select-Object -First 3 | ForEach-Object { ($_.Path -replace ':', '') + '\' + $_.Name + ' = ' + $_.Value }) -join "`n") + $(if ($n -gt 3) { "`n..." } else { '' })
      }
      'Service' {
        $lab = T 'act.svc' @{ n = $n }
        $txt = (@($l | ForEach-Object { $_.Name + ': ' + (T $(switch ($_.Start) { 'Disabled' { 'sv.dis' } 'Manual' { 'sv.man' } default { 'sv.auto' } })) }) -join "`n")
      }
      'Task' { $lab = T 'act.task' @{ n = $n }; $txt = (@($l | Select-Object -First 3 | ForEach-Object { $_.Path + $_.Name }) -join "`n") + $(if ($n -gt 3) { "`n..." } else { '' }) }
      'Appx' {
        $lab = T 'act.app' @{ n = $n }
        $txt = (@($l | Select-Object -First 4 | ForEach-Object { $_.Name }) -join ', ') + $(if ($n -gt 4) { ', ...' } else { '' })
      }
      'EdgeRemove' { $lab = T 'act.uninst'; $txt = 'setup.exe --uninstall --msedge --channel=stable --system-level' }
      'OneDriveRemove' { $lab = T 'act.uninst'; $txt = 'OneDriveSetup.exe /uninstall' }
      'IGpu' { $lab = T 'act.dev'; $txt = 'pnputil /disable-device' }
      'Hibernate' { $lab = T 'act.cmd'; $txt = 'powercfg /hibernate off' }
      'DupDrives' { $lab = T 'act.reg' @{ n = 1 }; $txt = 'HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Desktop\NameSpace\DelegateFolders\{F5FB2C77-...} (-)' }
      default { $lab = $k; $txt = '' }
    }
    $b = [Quntur.Bag]::new(); $b['Label'] = $lab; $b['LabelVis'] = (Vis $true); $b['Text'] = $txt; $b
  }
}

function Update-Texts {
  $es = Get-Dict 'es'
  $VM.Begin()
  foreach ($k in $es.Keys) { $VM["t.$k"] = T $k }
  Update-Ram
  Update-Metrics
  $VM.End()
}
function Update-LangBox {
  $opts = @(, @('auto', (T 'lang.auto' @{ l = $LangName[(Get-SystemLang)] }))) + @($LangCodes | ForEach-Object { , @($_, $LangName[$_]) })
  $bags = foreach ($o in $opts) { $b = [Quntur.Bag]::new(); $b['Code'] = $o[0]; $b['Name'] = $o[1]; $b }
  $script:LangSetting = $true
  $ui.LangBox.ItemsSource = [object[]]@($bags)
  $ui.LangBox.SelectedIndex = [math]::Max(0, [array]::IndexOf(@($opts | ForEach-Object { $_[0] }), $script:Cfg.lang))
  $script:LangSetting = $false
}
# Portable has no tray task of its own: the tray counts as on only while a tray task really exists.
function Get-TrayOn { [bool]$script:Cfg.tray -and (-not $script:Portable -or $script:TrayTaskOn) }
function Update-Options {
  $tr = Get-TrayOn
  if ($script:NI) { $script:NI.Visible = $tr }
  $VM.Begin()
  $VM['OptTask'] = $script:OptTask; $VM['OptTaskText'] = T $(if ($script:OptTask) { 'tog.on' } else { 'tog.off' })
  $VM['OptTray'] = $tr; $VM['OptTrayText'] = T $(if ($tr) { 'tog.on' } else { 'tog.off' })
  $VM['OptStart'] = $script:OptStart; $VM['OptStartText'] = T $(if ($script:OptStart) { 'tog.on' } else { 'tog.off' })
  $VM.End()
}
function Update-Log {
  $VM['LogText'] = Read-LogText
  $ui.LogBox.ScrollToEnd()
}

function Get-Matches {
  $q = $script:Query.ToLowerInvariant()
  @($Tweaks | Where-Object { -not $_.Group -and ((Get-TwName $_) + ' ' + (Get-TwDesc $_)).ToLowerInvariant().Contains($q) })
}
function Update-Page {
  $isList = ($script:Page -ne 'inicio' -and $script:Page -ne 'ajustes')
  $VM.Begin()
  $VM['VisHome'] = (Vis ($script:Page -eq 'inicio')); $VM['VisSettings'] = (Vis ($script:Page -eq 'ajustes')); $VM['VisList'] = (Vis $isList)
  if ($script:Page -eq 'buscar') {
    $m = Get-Matches
    $VM['ListTitle'] = T 'res.title' @{ q = $script:Query }; $VM['ListLead'] = ''; $VM['LeadVis'] = (Vis $false); $VM['XboxVis'] = (Vis $false)
    $ui.RowList.ItemsSource = [object[]]@($m | ForEach-Object { $Rows[$_.Id] })
    $VM['NoneVis'] = (Vis ($m.Count -eq 0))
  }
  elseif ($isList) {
    $c = $script:Page
    $VM['ListTitle'] = Get-CatText $c 'name'; $VM['ListLead'] = (Get-CatText $c 'desc') + '.'; $VM['LeadVis'] = (Vis $true); $VM['NoneVis'] = (Vis $false)
    $list = @($Tweaks | Where-Object { $_.Category -eq $c })
    if ($c -eq 'xbox') {
      $VM['XboxVis'] = (Vis $true)
      $list = @($list | Where-Object { -not $_.Group })
    }
    else { $VM['XboxVis'] = (Vis $false) }
    $ui.RowList.ItemsSource = [object[]]@($list | ForEach-Object { $Rows[$_.Id] })
  }
  $VM.End()
  Set-DetailCol
  if ($script:Page -eq 'xbox') { Update-Xbox }
}
function Update-Xbox {
  $g = @($Tweaks | Where-Object { $_.Group -eq 'xbox' })
  $cur = $g | Where-Object { $script:Target.Contains($_.Id) } | Select-Object -First 1
  $bags = @(foreach ($t in $g) {
      $b = [Quntur.Bag]::new(); $b['Id'] = $t.Id; $b['Name'] = Get-TwName $t; $b['Desc'] = Get-TwDesc $t
      $b['Checked'] = $script:Target.Contains($t.Id); $b['Idle'] = (-not $script:Busy); $b
    })
  $none = [Quntur.Bag]::new(); $none['Id'] = 'none'; $none['Name'] = T 'xbox.none'; $none['Desc'] = T 'xbox.none.d'; $none['Checked'] = (-not $cur); $none['Idle'] = (-not $script:Busy)
  $ui.XboxList.ItemsSource = [object[]]($bags + $none)
  $VM['XboxStatus'] = $(if ($cur) { $Rows[$cur.Id] } else { $null })
}

function Refresh-All {
  Update-AllRows; Update-Nav; Update-Home; Update-Pending; Update-Page; Update-Detail; Update-Options; Update-UpdateUi; Update-Log
  Update-TrayText
  if ($script:Live) { Request-Indicators } else { Move-Indicators }
}
function Switch-Language {
  Update-Texts; Update-LangBox; Update-UpdSrcBox; Refresh-All
  $VM['DevBuild'] = T 'dev.build' @{ b = $script:BuildStr }
}

# ---------- Sliding indicators (nav and profile) ----------
function Move-Slider($host_, $ind, $target, [bool]$horizontal) {
  if (-not $target -or $target.ActualWidth -eq 0) { $ind.Opacity = 0; return }
  $pt = $target.TransformToAncestor($host_).Transform([Windows.Point]::new(0, 0))
  $tr = $ind.RenderTransform
  if ($horizontal) {
    $ind.Width = $target.ActualWidth; $to = $pt.X; $prop = [Windows.Media.TranslateTransform]::XProperty
  }
  else { $to = $pt.Y + $target.ActualHeight / 2 - 8; $prop = [Windows.Media.TranslateTransform]::YProperty }
  $ind.Opacity = 1
  if ($script:Live) {
    $an = New-Object Windows.Media.Animation.DoubleAnimation($to, [Windows.Duration][TimeSpan]::FromMilliseconds(250))
    $an.EasingFunction = New-Object Windows.Media.Animation.CubicEase
    $tr.BeginAnimation($prop, $an)
  }
  else { $tr.BeginAnimation($prop, $null); $tr.SetValue($prop, [double]$to) }
}
function Move-Indicators {
  if ($script:Live) { $ui.NavHost.UpdateLayout() }
  $idx = [array]::IndexOf(@($NavBags | ForEach-Object { $_['Id'] }), $script:Page)
  if ($idx -lt 0 -and $script:Page -eq 'buscar') { $idx = -1 }
  $cp = if ($idx -ge 0) { $ui.NavList.ItemContainerGenerator.ContainerFromIndex($idx) } else { $null }
  Move-Slider $ui.NavHost $ui.NavInd $cp $false
  $sel = @($ui.SegSeguro, $ui.SegEquilibrado, $ui.SegAgresivo) | Where-Object { $_.IsChecked } | Select-Object -First 1
  if ($script:Live) { $ui.SegHost.UpdateLayout() }
  Move-Slider $ui.SegHost $ui.SegInd $sel $true
}
function Request-Indicators {
  [void]$win.Dispatcher.BeginInvoke([Windows.Threading.DispatcherPriority]::Loaded, [Action]{ Move-Indicators })
}

# ---------- Navigation and responsive layout ----------
function Set-Layout([double]$w = 0) {
  if ($w -le 0) { $w = $win.ActualWidth }
  $compact = ($w -gt 0 -and $w -lt 1100)
  if ($compact -eq $script:Compact -and $script:LayoutDone) { return }
  $script:Compact = $compact; $script:LayoutDone = $true
  $ui.NavCol.Width = [Windows.GridLength]::new($(if ($compact) { 64 } else { 288 }))
  $VM['NavFull'] = (Vis (-not $compact)); $VM['MxCols'] = $(if ($compact) { 2 } else { 4 })
  if ($compact) {
    $ui.DetailCol.Width = [Windows.GridLength]::new(0)
    [Windows.Controls.Grid]::SetColumn($ui.Detail, 0); [Windows.Controls.Grid]::SetColumnSpan($ui.Detail, 2)
    $ui.Detail.HorizontalAlignment = 'Right'; $ui.Detail.Width = 340; $ui.Detail.SetResourceReference([Windows.Controls.Border]::BackgroundProperty, 'Dialog')
  }
  else {
    Set-DetailCol
    [Windows.Controls.Grid]::SetColumn($ui.Detail, 1); [Windows.Controls.Grid]::SetColumnSpan($ui.Detail, 1)
    $ui.Detail.HorizontalAlignment = 'Stretch'; $ui.Detail.Width = [double]::NaN; $ui.Detail.SetResourceReference([Windows.Controls.Border]::BackgroundProperty, 'Layer')
    $script:Drawer = $false
  }
  Update-Nav; Update-Detail
  if ($script:Live) { Request-Indicators } else { Move-Indicators }
}
function Go-Page([string]$id, [bool]$fromSearch = $false) {
  if (-not $fromSearch -and $script:Query) { $script:NoSearch = $true; $ui.Search.Text = ''; $script:NoSearch = $false; $script:Query = '' }
  $script:Page = $id; $script:Selected = $null; $script:Drawer = $false
  Update-AllRows; Update-Nav; Update-Page; Update-Detail
  $ui.PageScroll.ScrollToTop()
  if ($script:Live) {
    $an = New-Object Windows.Media.Animation.DoubleAnimation(0.0, 1.0, [Windows.Duration][TimeSpan]::FromMilliseconds(167))
    $ui.PageScroll.BeginAnimation([Windows.UIElement]::OpacityProperty, $an)
    Request-Indicators
  }
  else { Move-Indicators }
}
function Select-Tweak([string]$id) {
  $script:Selected = $id; $script:Drawer = $true
  foreach ($t in $Tweaks) { $Rows[$t.Id]['Selected'] = ($t.Id -eq $id) }
  Update-Detail
}

# ---------- Notices ----------
$ToastTimer = New-Object Windows.Threading.DispatcherTimer
$ToastTimer.Interval = [TimeSpan]::FromSeconds(5)
$ToastTimer.add_Tick({ $ToastTimer.Stop(); $VM['ToastVis'] = (Vis $false) })
function Show-Toast([string]$title, [string]$text) {
  if ($script:NI -and -not $win.IsVisible) {
    try { $script:NI.ShowBalloonTip(5000, $title, $text, [Windows.Forms.ToolTipIcon]::Info) } catch { }
    return
  }
  $VM.Begin(); $VM['ToastTitle'] = $title; $VM['ToastText'] = $text; $VM['ToastVis'] = (Vis $true); $VM.End()
  $ToastTimer.Stop(); $ToastTimer.Start()
}

# ---------- Free RAM (manual only: window button and tray item) ----------
$script:RamBusy = $false; $script:RamMsg = ''
function Update-Ram {
  $VM.Begin()
  $VM['RamIdle'] = (-not $script:RamBusy)
  $VM['RamBtnText'] = $(if ($script:RamBusy) { T 'ram.busy' } else { T 'ram.btn' })
  $VM['RamResult'] = $script:RamMsg; $VM['RamResultVis'] = (Vis ([bool]$script:RamMsg))
  $VM.End()
}
function Start-FreeRam {
  if ($script:RamBusy) { return }
  $script:RamBusy = $true; $script:RamMsg = ''; Update-Ram
  Start-Async ${function:Invoke-FreeRam} @() {
    param($res, $errs)
    $script:RamBusy = $false
    if ($errs -or -not $res.Count) { $script:RamMsg = T 'ram.fail'; Update-Ram; Show-Toast 'Quntur' $script:RamMsg; return }
    $script:RamMsg = T 'ram.done' @{ n = [int]$res[0] }; Update-Ram; Show-Toast (T 'tray.ram') $script:RamMsg
  }
}

# ---------- Before and now (metrics.json: "first" is taken once, by itself; "last" only when you click Measure now) ----------
$MetricsFile = Join-Path $Root 'metrics.json'
$script:MxBusy = $false; $script:MxAuto = $false; $script:Mx = $null; $script:MxMsg = ''
$MxSpec = @(
  @{ k = 'RamMB'; l = 'mx.ram'; div = 1024; u = ' GB'; d = 1 }
  @{ k = 'Procs'; l = 'mx.procs'; div = 1; u = ''; d = 0 }
  @{ k = 'DiskGB'; l = 'mx.disk'; div = 1; u = ' GB'; d = 1 }
  @{ k = 'BootS'; l = 'mx.boot'; div = 1; u = ' s'; d = 1 }
)
# A missing, corrupt or empty file counts as missing.
# A snapshot is valid only with a parseable date and numeric values (BootS may be null); anything else counts as missing.
function Test-MetricsSnap($s) {
  if (-not ($s -is [pscustomobject])) { return $false }
  $d = [datetime]::MinValue
  if (-not [datetime]::TryParse([string]$s.Date, [ref]$d)) { return $false }
  foreach ($k in 'RamMB', 'Procs', 'DiskGB', 'BootS') { $v = $s.$k; if ($null -eq $v) { if ($k -eq 'BootS') { continue } else { return $false } }; if (-not ($v -is [ValueType]) -or $v -is [bool]) { return $false } }
  $true
}
function Read-Metrics {
  $j = Read-JsonFile $MetricsFile
  if (-not ($j -is [pscustomobject] -and (Test-MetricsSnap $j.first))) { return $null }
  [pscustomobject]@{ first = $j.first; last = $(if (Test-MetricsSnap $j.last) { $j.last } else { $null }) }
}
# Never writes in -Shot.
function Save-Metrics {
  if ($script:IsShotRun -or -not $script:Mx) { return }
  $h = [ordered]@{ first = $script:Mx.first }
  if ($script:Mx.last) { $h['last'] = $script:Mx.last }
  try { Write-JsonFile $MetricsFile $h } catch { Write-UiLog "metrics.json: $($_.Exception.Message)" }
}
function Format-Mx($s, $v) {
  if ($null -eq $v) { return (T 'mx.na') }
  ([double]$v / $s.div).ToString('N' + $s.d, [Globalization.CultureInfo]::CurrentCulture) + $s.u
}
function Update-Metrics {
  $m = $script:Mx; $c = [Globalization.CultureInfo]::CurrentCulture
  $bags = New-Object System.Collections.Generic.List[object]
  if ($m) {
    foreach ($s in $MxSpec) {
      $a = $m.first.($s.k); $b = $(if ($m.last) { $m.last.($s.k) } else { $null })
      $txt = Format-Mx $s $a; $delta = ''; $kind = ''
      if ($m.last) {
        $txt += ' ' + [char]0x2192 + ' ' + (Format-Mx $s $b)
        if ($null -ne $a -and $null -ne $b) {
          $d = [math]::Round(([double]$b - [double]$a) / $s.div, $s.d)
          # Every metric improves when it goes down.
          if ($d -eq 0) { $delta = T 'mx.same'; $kind = 'zero' }
          else { $delta = $d.ToString($(if ($s.d) { '+0.0;-0.0' } else { '+0;-0' }), $c) + $s.u; $kind = $(if ($d -lt 0) { 'good' } else { 'bad' }) }
        }
      }
      $bag = [Quntur.Bag]::new(); $bag['Label'] = T $s.l; $bag['Value'] = $txt; $bag['Delta'] = $delta; $bag['DeltaKind'] = $kind; $bag['DeltaVis'] = (Vis ([bool]$delta))
      $bags.Add($bag)
    }
  }
  $ui.MxList.ItemsSource = [object[]]$bags.ToArray()
  $lead = $(if ($m) { T 'mx.lead' @{ date = ([datetime]$m.first.Date).ToString('d', $c) } } else { '' })
  $VM.Begin()
  $VM['MxIdle'] = (-not $script:MxBusy)
  $VM['MxBtnText'] = $(if ($script:MxBusy) { T 'mx.busy' } else { T 'mx.btn' })
  $VM['MxLead'] = $lead; $VM['MxLeadVis'] = (Vis ([bool]$lead))
  $VM['MxResult'] = $script:MxMsg; $VM['MxResultVis'] = (Vis ([bool]$script:MxMsg))
  $VM.End()
}
# Off the UI thread. With no valid file the measurement becomes "first"; otherwise it only replaces "last".
function Start-Measure([bool]$auto = $false) {
  if ($script:MxBusy) { return }
  $script:MxBusy = $true; $script:MxAuto = $auto; $script:MxMsg = ''; Update-Metrics
  Start-Async ${function:Get-QunturMetrics} @() {
    param($res, $errs)
    $script:MxBusy = $false
    if ($errs -or -not $res.Count) {
      if (-not $script:MxAuto) { $script:MxMsg = T 'mx.fail'; Show-Toast 'Quntur' $script:MxMsg }
      Update-Metrics; return
    }
    $cur = Read-Metrics
    $script:Mx = $(if ($cur) { [pscustomobject]@{ first = $cur.first; last = $res[0] } } else { [pscustomobject]@{ first = $res[0]; last = $null } })
    Save-Metrics
    if (-not $script:MxAuto) { $script:MxMsg = T 'mx.done' @{ date = (Get-Date).ToString('g', [Globalization.CultureInfo]::CurrentCulture) } }
    Update-Metrics
  }
}
# At start-up: show the saved values, or take "first" in the background. -Shot uses in-memory samples if CIM is denied.
function Start-Metrics {
  if ($script:IsShotRun) {
    try { $cur = Get-QunturMetrics }
    catch {
      if ($_.CategoryInfo.Category -ne 'PermissionDenied') { throw }
      $cur = [pscustomobject]@{ RamMB = 3100; Procs = 124; DiskGB = 51.8; BootS = 23.2; Date = (Get-Date -f s) }
    }
    $old = [pscustomobject]@{ RamMB = $cur.RamMB + 900; Procs = $cur.Procs + 14; DiskGB = [math]::Round($cur.DiskGB + 3.2, 1); BootS = 31.4; Date = (Get-Date).AddDays(-12).ToString('yyyy-MM-ddTHH:mm:sszzz', [Globalization.CultureInfo]::InvariantCulture) }
    $script:Mx = [pscustomobject]@{ first = $old; last = $cur }; Update-Metrics; return
  }
  $script:Mx = Read-Metrics
  if ($script:Mx) { Update-Metrics } else { Start-Measure $true }
}
# ---------- Engine and background tasks ----------
$script:Steps = New-Object 'System.Collections.Generic.Queue[object]'
$ProgressFile = Join-Path $Root 'progreso.json'
$script:UndoTotal = 0; $script:UndoDone = 0; $script:CurTok = @(); $script:PgShown = ''
$script:Proc = $null; $script:StepI = 0; $script:StepN = 0; $script:OnDone = $null; $script:BusyKind = ''
$script:Jobs = New-Object System.Collections.Generic.List[object]
$script:UndoErrors = [ordered]@{}
function Join-Args([string[]]$tok) {
  ($tok | ForEach-Object { if ($_ -match '^[A-Za-z0-9._\-]+$') { $_ } else { '"' + ($_ -replace '"', '\"') + '"' } }) -join ' '
}
function Set-Busy([bool]$on, [string]$kind) {
  $script:Busy = $on; $script:BusyKind = $kind
  $chk = ($on -and $kind -eq 'check'); $apl = ($on -and $kind -ne 'check')
  $VM.Begin()
  $VM['Idle'] = (-not $on); Set-OptReady (-not $on -and -not $script:OptBusy)
  $VM['CheckText'] = (T 'home.checking')
  $VM['CheckIdleVis'] = (Vis (-not $chk)); $VM['CheckBusyVis'] = (Vis $chk)
  $VM['PendIdleVis'] = (Vis (-not $apl)); $VM['PendBusyVis'] = (Vis $apl)
  $VM.End()
  foreach ($b in $Rows.Values) { $b['Idle'] = (-not $on -and -not $b['RequirementReason']) }
  if ($script:Page -eq 'xbox') { Update-Xbox }
  if ($script:Selected) { Update-Detail }
  Update-Pending
  Update-UpdateUi
}
# Name of a guardian.ps1 step before it reports per-tweak progress (no count: steps are not tweaks).
function Get-StepName($tok) {
  $f = if (@($tok).Count) { [string]@($tok)[0] } else { '' }
  switch ($f) { '-Check' { T 'home.checking' } '-Adopt' { T 'home.checking' } '-Deshacer' { T 'pg.undoing' } default { T 'pg.applying' } }
}
# Reads progreso.json (written by the step's own guardian.ps1) and shows "<name> (i of n)". Undo steps are summed over the whole run.
function Update-Progress {
  if (-not $script:Busy -or -not $script:Proc) { return }
  try {
    $p = [IO.File]::ReadAllText($ProgressFile) | ConvertFrom-Json
    if (-not $p -or [int]$p.pid -ne $script:Proc.Id) { return }
    $i = [int]$p.i; $n = [int]$p.n; $mode = [string]$p.mode
    if ($n -le 0) { return }
    if ($mode -eq 'undo' -and $script:UndoTotal -gt $n) { $i += $script:UndoDone; $n = $script:UndoTotal }
    $i = [math]::Min($i, $n)
    $name = switch ($mode) { 'check' { T 'home.checking' } 'undo' { T 'pg.undoing' } default { T 'pg.applying' } }
    $txt = T 'pg.item' @{ name = $name; i = $i; n = $n }
    if ($txt -eq $script:PgShown) { return }
    $script:PgShown = $txt
    $VM.Begin(); $VM['PgText'] = $txt; $VM['CheckText'] = $txt; $VM['PgValue'] = [double]($i / $n); $VM.End()
  } catch {}
}
function Start-NextStep {
  if (@($script:CurTok).Count -and [string]@($script:CurTok)[0] -eq '-Deshacer') { $script:UndoDone += @($script:CurTok).Count - 1 }
  if ($script:Steps.Count -eq 0) { $script:CurTok = @(); Complete-Run; return }
  $tok = $script:Steps.Dequeue(); $script:StepI++; $script:CurTok = @(); $script:PgShown = ''
  if (-not @($tok).Count -and $script:UndoErrors.Count) {
    $cfg = Read-JsonFile $ConfigFile
    $ids = @($cfg.enabled | Where-Object { $_ -and -not $script:UndoErrors.Contains($_) })
    if (-not $ids.Count) { Start-NextStep; return }
    $tok = @('-Solo', ($ids -join ','))
  }
  $script:CurTok = @($tok)
  Remove-Item -LiteralPath $ProgressFile -Force -ErrorAction SilentlyContinue
  $name = Get-StepName $tok
  $VM.Begin()
  $VM['PgText'] = $name; $VM['CheckText'] = $name
  $VM['PgValue'] = 0.0
  $VM.End()
  $psi = New-Object Diagnostics.ProcessStartInfo
  $psi.FileName = $PsExe
  $psi.Arguments = Join-Args (@('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $Guardian) + @($tok))
  $psi.CreateNoWindow = $true; $psi.UseShellExecute = $false; $psi.WorkingDirectory = $Root
  try { $script:Proc = [Diagnostics.Process]::Start($psi) } catch { $script:Proc = $null; $script:Steps.Clear(); Complete-Run }
}
function Complete-Run {
  $done = $script:OnDone; $script:OnDone = $null; $ctx = $script:RunCtx
  $VM['PgValue'] = 1.0
  Set-Busy $false ''
  Read-Config; Read-Revision
  $script:ReqCache.Clear()
  if ($done) { & $done $ctx }
  if ($script:UndoErrors.Count) { Show-Toast 'Quntur' (($script:UndoErrors.Values | ForEach-Object { $_ }) -join [Environment]::NewLine) }
  Refresh-All
  Start-AppInfo
}
function Start-Run($steps, [string]$kind, [scriptblock]$done = $null, $ctx = $null) {
  if ($script:Busy) { return }
  $script:UndoErrors = [ordered]@{}
  $script:Steps.Clear(); foreach ($s in $steps) { $script:Steps.Enqueue(@($s)) }
  $script:UndoTotal = 0; $script:UndoDone = 0; $script:CurTok = @()
  foreach ($s in $script:Steps) { if (@($s).Count -and [string]@($s)[0] -eq '-Deshacer') { $script:UndoTotal += @($s).Count - 1 } }
  $script:StepN = $script:Steps.Count; $script:StepI = 0; $script:OnDone = $done; $script:RunCtx = $ctx
  Set-Busy $true $kind
  Start-NextStep
}
# One -Deshacer per id: with -File, "a,b" arrives as a single string and the engine does not split it.
function Start-Apply($newSet, [scriptblock]$done, $ctx = $null) {
  $old = $script:Applied
  $removed = @($Tweaks | Where-Object { $old.Contains($_.Id) -and -not $newSet.Contains($_.Id) } | ForEach-Object { $_.Id })
  # Keep DISM tweaks selected until undo succeeds so a failed restore can be retried.
  $staged = New-Object 'System.Collections.Generic.HashSet[string]' (, $newSet)
  foreach ($id in $removed) {
    if (@($ById[$id].Actions | Where-Object { $_.Type -in 'ReservedStorage', 'Capability' }).Count) { [void]$staged.Add($id) }
  }
  Save-Config $staged
  $steps = @(); foreach ($id in $removed) { if ($id -match '^[A-Za-z0-9._\-]+$') { $steps += , @('-Deshacer', $id) } }
  $steps += , @(); $steps += , @('-Check')
  Start-Run $steps 'apply' $done $ctx
}
function Start-Check { Start-Run @(, @('-Check')) 'check' $null }
# Keep / remove again an app of a tweak: the engine does it (-Conservar / -NoConservar, one name per step) and then -Check.
# If the app was already removed, -Conservar reinstalls it; if that is not possible (no StoreId) the engine leaves the note note.app.manual in registro.jsonl.
function Set-Keep([string]$name, [bool]$keep) {
  if ($script:Busy -or $name -notmatch '^[A-Za-z0-9._*\-]+$') { Update-Detail; return }
  if ($keep) { [void]$script:KeepSet.Add($name) } else { [void]$script:KeepSet.Remove($name) }
  Update-Detail
  Start-Run @(@($(if ($keep) { '-Conservar' } else { '-NoConservar' }), $name), @('-Check')) 'apply' { param($c) Show-KeepNotes $c.since } @{ since = (Get-Date -f s) }
}
function Show-KeepNotes([string]$since) {
  if (-not (Test-Path -LiteralPath $JournalFile)) { return }
  $rows = try { @(Get-Content -LiteralPath $JournalFile -Tail 8 -Encoding UTF8) } catch { @() }
  $msgs = @(foreach ($r in $rows) {
      $o = try { $r | ConvertFrom-Json } catch { $null }
      if (-not $o -or [string]$o.mode -ne 'fix' -or [string]::CompareOrdinal([string]$o.at, $since) -lt 0) { continue }
      foreach ($n in @($o.notes)) { if ($n -and [string]$n.k -eq 'note.app.manual') { Format-Note $n } }
    })
  if ($msgs.Count) { Show-Toast 'Quntur' ($msgs -join ' ') }
}
function Start-Fix([int]$n, [string]$only = '') {
  $first = if ($only -match '^[A-Za-z0-9._\-]+$') { @('-Solo', $only) } else { @() }
  Start-Run @($first, @('-Check')) 'fix' { param($c) Show-Toast (T 'toast.done') (T 'toast.fixed' @{ n = $c.n }) } @{ n = $n }
}
# Tasks and shortcuts (background: the task modules are slow to load)
function Start-Async([scriptblock]$work, [object[]]$argList, [scriptblock]$done) {
  $ps = [powershell]::Create()
  [void]$ps.AddScript($work.ToString())
  foreach ($a in $argList) { [void]$ps.AddArgument($a) }
  $script:Jobs.Add(@{ Ps = $ps; H = $ps.BeginInvoke(); Done = $done })
}
# One-time migration of installs that used the previous name (tray and shortcut). The engine task is not migrated here: -Install runs the engine.
$script:MigQ = New-Object System.Collections.Generic.Queue[object]
function Step-Migrate {
  if ($script:MigQ.Count -eq 0) { Start-Probe; return }
  $s = $script:MigQ.Dequeue()
  Start-Async $s[0] $s[1] { param($res, $errs) if ($errs) { $script:MigQ.Clear() }; Step-Migrate }
}
function Start-Migrate($oldTray, $oldLnk) {
  $script:Migrated = $true; $script:OptBusy = $true; Set-OptReady $false
  $user = "$env:USERDOMAIN\$env:USERNAME"
  # Portable never creates the tray task or the shortcut: legacy ones are only removed.
  if ($oldTray) { if (-not $script:Portable) { $script:MigQ.Enqueue(@($TrayTaskSb, @($Guardian, $user))) }; $script:MigQ.Enqueue(@($UnregSb, @('Kuntur bandeja'))) } # legacy
  if ($oldLnk) { if (-not $script:Portable) { $sp = Get-ShortcutSpec $Root $Guardian $Ico; $script:MigQ.Enqueue(@($LinkSb, @($StartLnk, $sp.Target, $sp.Guardian, $sp.Icon, $sp.Dir))) }; $script:MigQ.Enqueue(@($UnlinkSb, @($OldLnk))) }
  Step-Migrate
}
function Apply-Probe($r) {
  if ($r) { $script:OptTask = [bool]($r.Task -or $r.OldTask); $script:TrayTaskOn = [bool]($r.Tray -or $r.OldTray) }
  $oldLnk = Test-Path $OldLnk
  $script:OptStart = ((Test-Path $StartLnk) -or $oldLnk)
  $script:OptBusy = $false; Set-OptReady (-not $script:Busy)
  Update-Options
  if ($r -and -not $script:IsShotRun -and -not $script:Migrated -and ($r.OldTray -or $oldLnk)) { Start-Migrate $r.OldTray $oldLnk }
}
# Installed apps that match each name of the checkbox list: friendly name from the Start menu (Get-StartApps) or from the manifest
$AppInfoSb = {
  param([string[]]$pats)
  $out = @()
  try {
    $pk = @(Get-AppxPackage -AllUsers -ErrorAction SilentlyContinue)
    if (-not $pk.Count) { $pk = @(Get-AppxPackage -ErrorAction SilentlyContinue) }
    $start = @{}
    try { foreach ($s in @(Get-StartApps -ErrorAction SilentlyContinue)) { $f = ([string]$s.AppID -split '!')[0]; if ($f -and -not $start.ContainsKey($f)) { $start[$f] = [string]$s.Name } } } catch { }
    foreach ($pat in $pats) {
      $hit = @($pk | Where-Object { $_.Name -like $pat })
      $title = ''
      foreach ($h in $hit) { $f = [string]$h.PackageFamilyName; if ($start.ContainsKey($f)) { $title = $start[$f]; break } }
      if (-not $title) {
        foreach ($h in $hit) {
          try { $dn = [string](Get-AppxPackageManifest -Package $h.PackageFullName).Package.Properties.DisplayName; if ($dn -and $dn -notlike 'ms-resource:*') { $title = $dn; break } } catch { }
        }
      }
      $out += @{ Pattern = $pat; Installed = [bool]$hit.Count; Title = $title }
    }
  } catch { }
  $out
}
function Apply-AppInfo($res) {
  $m = @{}
  foreach ($r in @($res)) { if ($r -and $r.Pattern) { $m[[string]$r.Pattern] = @{ Installed = [bool]$r.Installed; Title = [string]$r.Title } } }
  if (-not $m.Count) { return }
  $script:AppInfo = $m
  if ($script:Selected -and @(Get-KeepActs $ById[$script:Selected]).Count) { Update-Detail }
}
function Start-AppInfo {
  $pats = [string[]]@($Tweaks | ForEach-Object { Get-KeepActs $_ } | ForEach-Object { [string]$_.Name } | Select-Object -Unique)
  if (-not $pats.Count) { return }
  if ($script:IsShotRun) { Apply-AppInfo (& $AppInfoSb $pats); return }
  Start-Async $AppInfoSb @(, $pats) { param($res) Apply-AppInfo $res }
}
function Start-Probe {
  if ($script:IsShotRun) { Apply-Probe (& $ProbeSb); return }
  $script:OptBusy = $true; Set-OptReady $false
  Start-Async $ProbeSb @() { param($res) Apply-Probe ($res | Select-Object -First 1) }
}
function Set-Option([string]$name, [bool]$on) {
  if ($script:Busy -or $script:OptBusy) { Update-Options; return }
  if ($on -and $script:Portable) { Update-Options; return } # portable: only turning off is allowed
  $script:OptBusy = $true; Set-OptReady $false
  $user = "$env:USERDOMAIN\$env:USERNAME"
  $after = { param($res, $errs) $script:OptBusy = $false; Start-Probe; if ($errs) { Show-Toast 'Quntur' ([string]$errs[0]) } }
  switch ($name) {
    'task' {
      if ($on) { $script:OptBusy = $false; Start-Run @(@('-Install'), @('-Check')) 'fix' { param($c) Start-Probe } }
      else { Start-Async $UnregSb @(,@('Quntur', 'Kuntur')) $after } # legacy
    }
    'tray' {
      $script:Cfg.tray = $on; Save-Config $script:Applied
      # If it started without the tray there is no icon yet: it is created when turned on.
      if ($on -and -not $script:NI -and -not $script:IsShotRun) { Initialize-Tray; Update-TrayText } elseif ($script:NI) { $script:NI.Visible = $on }
      if ($on) { Start-Async $TrayTaskSb @($Guardian, $user) $after } else { Start-Async $UnregSb @(,@('Quntur bandeja', 'Kuntur bandeja')) $after } # legacy
    }
    'start' {
      if ($on) { $sp = Get-ShortcutSpec $Root $Guardian $Ico; Start-Async $LinkSb @($StartLnk, $sp.Target, $sp.Guardian, $sp.Icon, $sp.Dir) $after } else { Start-Async $UnlinkSb @($StartLnk) $after }
    }
  }
  Update-Options
}
# ---------- Updates ----------
# Network and file work run off the UI thread (Start-Async). Nothing is ever installed without the user clicking "Update to X.Y.Z".
$UpdLib = Join-Path $PSScriptRoot 'update.ps1'
function Get-UpdateOut { [ordered]@{ source = $script:UpdCfg.source; path = $script:UpdCfg.path; auto = $script:UpdCfg.auto; last = $script:UpdCfg.last } }
# Writes only the "update" key of config.json, so the rest stays exactly as the engine last wrote it.
# With no config.json yet nothing is written: the engine creates it on its first run (a file without "enabled" would read as "nothing enabled").
function Save-UpdateCfg {
  if ($script:IsShotRun) { return }
  $o = Read-JsonFile $ConfigFile
  if (-not $o) { return }
  $h = [ordered]@{}
  foreach ($p in $o.PSObject.Properties) { $h[$p.Name] = $p.Value }
  $h['update'] = Get-UpdateOut
  Write-JsonFile $ConfigFile $h
}
function Set-UpdChecked { $script:UpdCfg.last = Format-QunturStamp (Get-Date); Save-UpdateCfg }
function Update-UpdateUi {
  $info = $script:UpdInfo; $busy = [bool]$script:UpdBusy
  $VM.Begin()
  $VM['AboutVer'] = T 'about.ver' @{ v = $script:AppVersion }
  $VM['UpdVerText'] = T 'upd.cur' @{ v = $script:AppVersion }
  $VM['UpdStatus'] = T $(if ($script:UpdOk) { $script:UpdSt.k } else { 'upd.st.nosrc' }) $script:UpdSt.a
  $VM['UpdCheckText'] = T $(if ($script:UpdBusy -eq 'check') { 'upd.checking' } elseif ($script:UpdErr) { 'upd.retry' } else { 'upd.check' })
  $VM['UpdCheckEn'] = ($script:UpdOk -and -not $busy)
  $VM['UpdSrcEn'] = ($script:UpdOk -and -not $busy)
  $VM['UpdAutoEn'] = $script:UpdOk
  $VM['UpdLocalVis'] = (Vis ($script:UpdCfg.source -eq 'local'))
  $VM['UpdPathText'] = $(if ($script:UpdCfg.path) { $script:UpdCfg.path } else { T 'upd.path.none' })
  $VM['UpdAuto'] = [bool]$script:UpdCfg.auto; $VM['UpdAutoText'] = T $(if ($script:UpdCfg.auto) { 'tog.on' } else { 'tog.off' })
  $VM['UpdApplyText'] = $(if ($info) { T 'upd.apply' @{ v = $info.Version } } else { '' })
  $VM['UpdApplyVis'] = (Vis ([bool]$info))
  $VM['UpdApplyEn'] = ([bool]$info -and -not $busy -and -not $script:Busy)
  $VM['UpdBarVis'] = (Vis ([bool]$info -and -not $script:UpdBarOff))
  $VM['UpdBarTitle'] = $(if ($info) { T 'upd.bar.t' @{ v = $info.Version } } else { '' })
  $VM.End()
}
function Set-UpdStatus([string]$k, $a = $null) { $script:UpdSt = @{ k = $k; a = $a }; Update-UpdateUi }
function Update-UpdSrcBox {
  $opts = @(@('github', (T 'upd.src.github')), @('local', (T 'upd.src.local')))
  $bags = foreach ($o in $opts) { $b = [Quntur.Bag]::new(); $b['Code'] = $o[0]; $b['Name'] = $o[1]; $b }
  $script:UpdSetting = $true
  $ui.UpdSrcBox.ItemsSource = [object[]]@($bags)
  $ui.UpdSrcBox.SelectedIndex = [math]::Max(0, [array]::IndexOf(@('github', 'local'), $script:UpdCfg.source))
  $script:UpdSetting = $false
}
# Short message with a retry (the check button turns into "Try again"); the technical detail goes to quntur-ui-error.log.
function Show-UpdateError($r) {
  $script:UpdErr = $true
  if ($r -and $r.Detail) { Write-UiLog ('update: ' + $r.Detail) }
  Set-UpdStatus $(if ($r -and $r.Err) { [string]$r.Err } else { 'upd.err.net' })
}
function Start-UpdateCheck([bool]$auto = $false) {
  if (-not $script:UpdOk -or $script:UpdBusy) { return }
  $script:UpdBusy = 'check'; $script:UpdErr = $false; $script:UpdAuto = $auto
  Set-UpdStatus 'upd.st.checking'
  $cfg = @{ source = [string]$script:UpdCfg.source; path = [string]$script:UpdCfg.path }
  Start-Async $UpdCheckSb @($UpdLib, $cfg, [string]$script:Edition, [string]$script:AppVersion) { param($res, $errs)
    $script:UpdBusy = ''
    $r = @($res | Where-Object { $_ -is [hashtable] }) | Select-Object -Last 1
    if (-not $r) { $script:UpdInfo = $null; Show-UpdateError @{ Err = 'upd.err.net'; Detail = [string]($errs | Select-Object -First 1) }; return }
    switch ($r.State) {
      'new' {
        $script:UpdInfo = $r; $script:UpdBarOff = $false; Set-UpdChecked
        Set-UpdStatus 'upd.st.new' @{ v = $r.Version }
        if ($script:UpdAuto -and -not $win.IsVisible) { Show-Toast 'Quntur' (T 'upd.bar.t' @{ v = $r.Version }) }
      }
      'current' {
        $script:UpdInfo = $null; Set-UpdChecked
        Set-UpdStatus $(if ($script:UpdCfg.source -eq 'local') { 'upd.st.localold' } else { 'upd.st.current' }) @{ v = $script:AppVersion }
      }
      default { $script:UpdInfo = $null; Show-UpdateError $r }
    }
  }
}
function Start-UpdateApply {
  $info = $script:UpdInfo
  if (-not $info -or $script:UpdBusy -or $script:Busy) { return }
  $script:UpdBusy = 'apply'; $script:UpdErr = $false
  Set-UpdStatus 'upd.st.downloading' @{ v = $info.Version }
  Start-Async $UpdApplySb @($UpdLib, $info, [string]$script:Edition, [string]$script:AppVersion, [string]$env:QUNTUR_EXE) { param($res, $errs)
    $script:UpdBusy = ''
    $r = @($res | Where-Object { $_ -is [hashtable] }) | Select-Object -Last 1
    if ($r -and $r.Ok) { Exit-App; return }
    Show-UpdateError $(if ($r) { $r } else { @{ Err = 'upd.err.apply'; Detail = [string]($errs | Select-Object -First 1) } })
  }
}
function Set-UpdatePath([string]$p) {
  if (-not $p) { return }
  $script:UpdCfg.path = $p; $script:UpdInfo = $null; Save-UpdateCfg
  Start-UpdateCheck
}
$PollTimer = New-Object Windows.Threading.DispatcherTimer
$PollTimer.Interval = [TimeSpan]::FromMilliseconds(300)
$PollTimer.add_Tick({
    if ($script:Proc -and $script:Proc.HasExited) {
      if ($script:CurTok[0] -eq '-Deshacer' -and $script:Proc.ExitCode) {
        $report = try {
          Get-Content -LiteralPath $JournalFile -Tail 8 -Encoding UTF8 | ForEach-Object {
            $row = $_ | ConvertFrom-Json
            if ($row.pid -eq $script:Proc.Id -and $row.mode -eq 'undo') { $row }
          } | Select-Object -Last 1
        } catch { $null }
        $id = $script:CurTok[1]
        $errors = @($report.notes | Where-Object { $_.k -eq 'note.fail' } | ForEach-Object { Format-Note $_ })
        if (-not $errors.Count) { $errors = @(T 'note.fail' @{ name = (T "tw.$id.name"); err = "PowerShell: $($script:Proc.ExitCode)" }) }
        $script:UndoErrors[$id] = $errors
      }
      $script:Proc.Dispose(); $script:Proc = $null; Start-NextStep
    }
    elseif ($script:Proc) { Update-Progress }
    for ($i = $script:Jobs.Count - 1; $i -ge 0; $i--) {
      $j = $script:Jobs[$i]
      if ($j.H.IsCompleted) {
        $script:Jobs.RemoveAt($i)
        $res = @(); $errs = @()
        try { $res = @($j.Ps.EndInvoke($j.H)); $errs = @($j.Ps.Streams.Error | ForEach-Object { $_.ToString() }) } catch { $errs = @($_.Exception.Message) }
        $j.Ps.Dispose()
        if ($j.Done) { & $j.Done $res $errs }
      }
    }
    if ($ShowEvt -and $ShowEvt.WaitOne(0)) { Show-Window }
  })

# ---------- Confirmation dialog ----------
function Open-Dialog([string]$mode, $ids, [bool]$solo = $false) {
  $script:DlgMode = $mode; $script:DlgSolo = $solo
  $VM.Begin()
  if ($mode -eq 'apply') {
    $d = Get-Diff; $n = $d.Add.Count + $d.Del.Count
    $VM['DlgTitle'] = T 'dlg.apply' @{ n = $n }
    $ui.DlgAdd.ItemsSource = [object[]]@($d.Add | ForEach-Object { $Rows[$_] }); $ui.DlgDel.ItemsSource = [object[]]@($d.Del | ForEach-Object { $Rows[$_] })
    $VM['DlgAddHead'] = (Vis ($d.Add.Count -gt 0)); $VM['DlgDelHead'] = (Vis ($d.Del.Count -gt 0)); $VM['DlgIntroVis'] = (Vis $false)
    $hard = @($d.Add | ForEach-Object { $ById[$_] } | Where-Object { -not $_.Reversible })
    $VM['DlgHardVis'] = (Vis ($hard.Count -gt 0))
    if ($hard.Count) {
      $VM['DlgHardText'] = (@($hard | ForEach-Object { (Get-TwName $_) + ': ' + (Get-RevNote $_) }) -join ' ')
      $crit = [bool]@($hard | Where-Object { $_.Risk -eq 'Alto' }).Count
      $ui.DlgHardBar.SetResourceReference([Windows.Controls.Border]::BackgroundProperty, $(if ($crit) { 'CriticalBg' } else { 'CautionBg' }))
      $VM['DlgHardBrush'] = $win.FindResource($(if ($crit) { 'Critical' } else { 'Caution' }))
    }
    $VM['DlgNote'] = (T 'saved') + ' ' + (T 'dlg.note'); $VM['DlgOkText'] = T 'dlg.ok.apply'
  }
  else {
    $script:DlgIds = @($ids)
    $VM['DlgTitle'] = $(if ($script:DlgIds.Count -eq 1) { T 'dlg.fix1' @{ name = (Get-TwName $ById[$script:DlgIds[0]]) } } else { T 'dlg.fixn' @{ n = $script:DlgIds.Count } })
    $ui.DlgAdd.ItemsSource = [object[]]@($script:DlgIds | ForEach-Object { $Rows[$_] }); $ui.DlgDel.ItemsSource = $null
    $VM['DlgAddHead'] = (Vis $false); $VM['DlgDelHead'] = (Vis $false); $VM['DlgIntro'] = T 'dlg.fixnote'; $VM['DlgIntroVis'] = (Vis $true)
    $VM['DlgHardVis'] = (Vis $false); $VM['DlgNote'] = T 'saved'; $VM['DlgOkText'] = T 'dlg.ok.fix'
  }
  $VM['DlgVis'] = (Vis $true)
  $VM.End()
  $script:Opener = [Windows.Input.Keyboard]::FocusedElement
  $ui.Body.IsEnabled = $false
  $ui.DlgScroll.MaxHeight = [math]::Max(200, $win.ActualHeight * 0.6)
  if ($script:Live) { [void]$win.Dispatcher.BeginInvoke([Windows.Threading.DispatcherPriority]::Input, [Action]{ [void]$ui.BtnDlgOk.Focus() }) }
}
function Close-Dialog {
  $VM['DlgVis'] = (Vis $false); $ui.Body.IsEnabled = $true; $script:DlgMode = $null
  if ($script:Opener -is [Windows.UIElement] -and $script:Opener.IsVisible) { [void]$script:Opener.Focus() }
}
function Confirm-Dialog {
  $mode = $script:DlgMode; $ids = $script:DlgIds; $solo = $script:DlgSolo
  Close-Dialog
  if ($mode -eq 'apply') {
    $d = Get-Diff; $n = $d.Add.Count + $d.Del.Count
    Start-Apply $script:Target { param($c) Show-Toast (T 'toast.done') (T 'toast.applied' @{ n = $c.n }) } @{ n = $n }
  }
  else {
    $n = (@($ids | ForEach-Object { Get-OutCount $_ }) | Measure-Object -Sum).Sum
    if ($solo -and @($ids).Count -eq 1) { Start-Fix ([int]$n) ([string]@($ids)[0]) } else { Start-Fix ([int]$n) }
  }
}

# ---------- Tray ----------
$script:NI = $null
function Update-TrayText {
  if (-not $script:NI) { return }
  $n = Get-TotalOut
  $tip = if ($n -gt 0) { T 'tray.tip.out' @{ n = $n } } else { T 'tray.tip.ok' }
  $script:NI.Text = $tip.Substring(0, [math]::Min(63, $tip.Length))
  $m = $script:NIMenu
  $m.Items[0].Text = T 'tray.open'; $m.Items[1].Text = T 'act.check'; $m.Items[2].Text = T 'tray.games'; $m.Items[3].Text = T 'tray.ram'; $m.Items[3].ToolTipText = T 'ram.tip'; $m.Items[3].Enabled = (-not $script:RamBusy)
  $m.Items[5].Text = T 'tray.log'; $m.Items[6].Text = T 'tray.exit'
  $m.Items[2].Checked = $script:Applied.Contains('xbox.minimo')
}
function Show-Window {
  if (-not $win.IsVisible) { $win.Show() }
  if ($win.WindowState -eq 'Minimized') { $win.WindowState = 'Normal' }
  [void]$win.Activate()
}
function Set-GamesMode([bool]$on) {
  if ($script:Busy) { return }
  $keep = New-Object 'System.Collections.Generic.HashSet[string]' (, $script:Target)
  $new = New-Object 'System.Collections.Generic.HashSet[string]' (, $script:Applied)
  [void]$new.Remove('xbox.minimo'); [void]$new.Remove('xbox.quitado')
  [void]$new.Add($(if ($on) { 'xbox.minimo' } else { 'xbox.quitado' }))
  $d1 = @($new | Where-Object { -not $script:Applied.Contains($_) }).Count + @($script:Applied | Where-Object { -not $new.Contains($_) }).Count
  Start-Apply $new {
    param($c)
    foreach ($x in 'xbox.minimo', 'xbox.quitado') { if ($script:Applied.Contains($x)) { [void]$c.keep.Add($x) } else { [void]$c.keep.Remove($x) } }
    $script:Target = $c.keep
    Show-Toast (T 'toast.done') (T 'toast.applied' @{ n = $c.n })
  } @{ keep = $keep; n = $d1 }
}
function Initialize-Tray {
  $ni = New-Object Windows.Forms.NotifyIcon
  # quntur.ico has PNG frames, which System.Drawing.Icon (.NET Framework) cannot decode: the icon is built from the PNG
  # of the system small-icon size (it follows the display scale).
  $px = [Windows.Forms.SystemInformation]::SmallIconSize.Width
  $png = @(16, 20, 24, 32, 40, 48, 64 | Where-Object { $_ -ge $px } | ForEach-Object { Join-Path $Root "brand\quntur-$_.png" } | Where-Object { Test-Path $_ }) | Select-Object -First 1
  if ($png) {
    $bmp = [Drawing.Bitmap]::new([Drawing.Bitmap]::new($png), $px, $px)
    $ni.Icon = [Drawing.Icon]::FromHandle($bmp.GetHicon())
  }
  else { $ni.Icon = [Drawing.SystemIcons]::Application }
  $menu = New-Object Windows.Forms.ContextMenuStrip
  foreach ($i in 0..6) { if ($i -eq 4) { [void]$menu.Items.Add((New-Object Windows.Forms.ToolStripSeparator)) } else { [void]$menu.Items.Add((New-Object Windows.Forms.ToolStripMenuItem)) } }
  $menu.Items[0].add_Click({ Show-Window; Go-Page 'inicio' })
  $menu.Items[1].add_Click({ Start-Check })
  $menu.Items[2].add_Click({ Set-GamesMode (-not $script:Applied.Contains('xbox.minimo')) })
  $menu.Items[3].add_Click({ Start-FreeRam })
  $menu.Items[5].add_Click({ Show-Window; $VM['LogVis'] = (Vis $true); $VM['LogChev'] = (Glyph 0xE70E); [void]$ui.LogBox.Focus() })
  $menu.Items[6].add_Click({ Exit-App })
  $menu.add_Opening({ Update-TrayText })
  $ni.ContextMenuStrip = $menu
  $ni.add_MouseClick({ param($s, $e) if ($e.Button -eq [Windows.Forms.MouseButtons]::Left) { Show-Window } })
  $script:NIMenu = $menu; $script:NI = $ni
  $ni.Visible = [bool]$script:Cfg.tray
}
function Exit-App {
  $script:Quitting = $true
  if ($script:NI) { $script:NI.Visible = $false; $script:NI.Dispose(); $script:NI = $null }
  if ($script:Watch) { $script:Watch.Stop() }
  $win.Close()
  if ([Windows.Application]::Current) { [Windows.Application]::Current.Shutdown() }
}

# ---------- Events ----------
function Wire($name, [scriptblock]$h) { $ui[$name].add_Click($h) }
$BtnBase = [Windows.Controls.Primitives.ButtonBase]
# Option groups (navigation, profile, Xbox): Checked covers click, keyboard and SelectionItem.Select (Narrator/UIA),
# which does not raise Click. When the binding only syncs the value, it matches the state and does nothing.
$CheckedEvt = [Windows.Controls.Primitives.ToggleButton]::CheckedEvent
$ui.NavList.AddHandler($CheckedEvt, [Windows.RoutedEventHandler]{ param($s, $e)
    $id = [string]$e.OriginalSource.Tag; if ($id -and $id -ne $script:Page) { Go-Page $id } })
$ui.CatList.AddHandler($BtnBase::ClickEvent, [Windows.RoutedEventHandler]{ param($s, $e)
    $id = $e.OriginalSource.Tag; if ($id) { Go-Page ([string]$id) } })
$ui.RowList.AddHandler($BtnBase::ClickEvent, [Windows.RoutedEventHandler]{ param($s, $e)
    $src = $e.OriginalSource; $id = [string]$src.Tag
    if (-not $id -or -not $ById.ContainsKey($id)) { return }
    if ($src -isnot [Windows.Controls.Primitives.ToggleButton]) { Select-Tweak $id } })
# Tweak switches: Checked/Unchecked cover click, keyboard and automation (Narrator).
# Ignore events raised when the binding syncs the row's displayed value.
$RowToggle = [Windows.RoutedEventHandler]{ param($s, $e)
    $src = $e.OriginalSource
    if ($src -isnot [Windows.Controls.Primitives.ToggleButton]) { return }
    $id = [string]$src.Tag
    if (-not $id -or -not $ById.ContainsKey($id)) { return }
    $want = [bool]$src.IsChecked
    if ($want -eq $Rows[$id]['Checked']) { return }
    if (-not $Rows[$id]['Idle']) { Update-Row $ById[$id]; return }
    if ($want) { [void]$script:Target.Add($id) } else { [void]$script:Target.Remove($id) }
    Update-Row $ById[$id]
    foreach ($t in $Tweaks) {
      if ($t.Requires -and $RequirementDefs[$t.Requires].Remover -eq $id) { Update-Row $t }
    }
    Update-Home; Update-Pending; Update-Nav; Update-Detail
    Request-Indicators }
$ui.RowList.AddHandler([Windows.Controls.Primitives.ToggleButton]::CheckedEvent, $RowToggle)
$ui.RowList.AddHandler([Windows.Controls.Primitives.ToggleButton]::UncheckedEvent, $RowToggle)
# App checkboxes in the detail: checked = Quntur removes it. Like the rows, it only acts if it differs from the state saved in keep.
$AppToggle = [Windows.RoutedEventHandler]{ param($s, $e)
    $src = $e.OriginalSource
    if ($src -isnot [Windows.Controls.CheckBox] -or -not $script:Selected) { return }
    $n = [string]$src.Tag
    if (-not $n -or -not (@(Get-KeepActs $ById[$script:Selected]) | Where-Object { $_.Name -ceq $n })) { return }
    $keep = -not [bool]$src.IsChecked
    if ($keep -eq $script:KeepSet.Contains($n)) { return }
    if ($script:Busy) { Update-Detail; return }
    Set-Keep $n $keep }
$ui.AppList.AddHandler([Windows.Controls.Primitives.ToggleButton]::CheckedEvent, $AppToggle)
$ui.AppList.AddHandler([Windows.Controls.Primitives.ToggleButton]::UncheckedEvent, $AppToggle)
$ui.XboxList.AddHandler($CheckedEvt, [Windows.RoutedEventHandler]{ param($s, $e)
    $id = [string]$e.OriginalSource.Tag; if (-not $id) { return }
    $cur = @('xbox.minimo', 'xbox.quitado' | Where-Object { $script:Target.Contains($_) }) + 'none'
    if ($id -eq $cur[0]) { return }
    if ($script:Busy) { Update-Xbox; return }
    [void]$script:Target.Remove('xbox.minimo'); [void]$script:Target.Remove('xbox.quitado')
    if ($ById.ContainsKey($id)) { [void]$script:Target.Add($id) }
    Update-AllRows; Update-Xbox; Update-Home; Update-Pending; Update-Detail })
foreach ($p in 'Seguro', 'Equilibrado', 'Agresivo') {
  $ui["Seg$p"].add_Checked({ param($s, $e)
      if ([string]$s.Tag -eq (Get-ProfileOf $script:Target)) { return }
      if ($script:Busy) { Update-Home; return }
      $script:Target = New-Object 'System.Collections.Generic.HashSet[string]' (, [string[]](Get-ProfileIds ([string]$s.Tag)))
      Update-AllRows; Update-Home; Update-Pending; Update-Nav; Update-Page; Update-Detail
      Request-Indicators })
}
$ui.Search.add_TextChanged({
    if ($script:NoSearch) { return }
    $script:Query = $ui.Search.Text.Trim()
    $script:Selected = $null
    if ($script:Query) { $script:Page = 'buscar' } elseif ($script:Page -eq 'buscar') { $script:Page = 'inicio' }
    Update-AllRows; Update-Nav; Update-Page; Update-Detail; Request-Indicators })
Wire 'BtnCheck' { Start-Check }
Wire 'BtnRam' { Start-FreeRam }
Wire 'BtnMx' { Start-Measure }
Wire 'BtnFix' { Open-Dialog 'fix' (Get-OutIds) }
Wire 'BtnFixOne' { if ($script:Selected -and (Get-OutCount $script:Selected) -gt 0) { Open-Dialog 'fix' @($script:Selected) $true } }
Wire 'BtnDetClose' { $script:Drawer = $false; Update-Detail }
Wire 'BtnReview' { Open-Dialog 'apply' $null }
Wire 'BtnDiscard' { $script:Target = New-Object 'System.Collections.Generic.HashSet[string]' (, $script:Applied); Update-AllRows; Update-Home; Update-Pending; Update-Nav; Update-Page; Update-Detail; Request-Indicators }
Wire 'BtnDlgOk' { Confirm-Dialog }
Wire 'BtnDlgCancel' { Close-Dialog }
Wire 'BtnToastClose' { $ToastTimer.Stop(); $VM['ToastVis'] = (Vis $false) }
Wire 'BtnLog' {
  $open = ($VM['LogVis'] -ne [Windows.Visibility]::Visible)
  $VM['LogVis'] = (Vis $open); $VM['LogChev'] = (Glyph $(if ($open) { 0xE70E } else { 0xE70D }))
  Update-Log }
Wire 'BtnOpenDir' { Start-Process -FilePath 'explorer.exe' -ArgumentList ('"{0}"' -f $Root) }
Wire 'BtnOpenLog' { if (Test-Path $LogFile) { Start-Process -FilePath $LogFile } else { Start-Process -FilePath 'explorer.exe' -ArgumentList ('"{0}"' -f $Root) } }
Wire 'BtnWeb' { Start-Process 'https://inkanode.com' }
Wire 'BtnUpdCheck' { Start-UpdateCheck }
Wire 'BtnUpdApply' { Start-UpdateApply }
Wire 'BtnUpdBar' { Start-UpdateApply }
Wire 'BtnUpdDismiss' { $script:UpdBarOff = $true; Update-UpdateUi }
Wire 'BtnUpdFile' {
  $dlg = [Windows.Forms.OpenFileDialog]::new()
  try {
    $dlg.Title = T 'upd.browse'; $dlg.Filter = 'Quntur (*.exe)|*.exe'; $dlg.CheckFileExists = $true
    if ($dlg.ShowDialog() -eq [Windows.Forms.DialogResult]::OK) { Set-UpdatePath $dlg.FileName }
  } finally { $dlg.Dispose() }
}
Wire 'BtnUpdDir' {
  $dlg = [Windows.Forms.FolderBrowserDialog]::new()
  try {
    $dlg.Description = T 'upd.folder'
    if ($dlg.ShowDialog() -eq [Windows.Forms.DialogResult]::OK) { Set-UpdatePath $dlg.SelectedPath }
  } finally { $dlg.Dispose() }
}
Wire 'BtnMin' { $win.WindowState = 'Minimized' }
Wire 'BtnMax' { $win.WindowState = $(if ($win.WindowState -eq 'Maximized') { 'Normal' } else { 'Maximized' }) }
Wire 'BtnClose' { $win.Close() }
# Like the rows: only acts if the requested value differs from the real state
function Wire-Toggle($name, [scriptblock]$h) { $ui[$name].add_Checked($h); $ui[$name].add_Unchecked($h) }
Wire-Toggle 'TogTask' { $v = [bool]$ui.TogTask.IsChecked; if ($v -ne [bool]$script:OptTask) { Set-Option 'task' $v } }
Wire-Toggle 'TogTray' { $v = [bool]$ui.TogTray.IsChecked; if ($v -ne (Get-TrayOn)) { Set-Option 'tray' $v } }
Wire-Toggle 'TogStart' { $v = [bool]$ui.TogStart.IsChecked; if ($v -ne [bool]$script:OptStart) { Set-Option 'start' $v } }
Wire-Toggle 'TogUpdAuto' { $v = [bool]$ui.TogUpdAuto.IsChecked; if ($v -ne [bool]$script:UpdCfg.auto) { $script:UpdCfg.auto = $v; Save-UpdateCfg; Update-UpdateUi } }
$ui.UpdSrcBox.add_SelectionChanged({
    if ($script:UpdSetting -or -not $ui.UpdSrcBox.SelectedItem) { return }
    $code = [string]$ui.UpdSrcBox.SelectedItem['Code']
    if ($code -eq $script:UpdCfg.source) { return }
    $script:UpdCfg.source = $code; $script:UpdInfo = $null; $script:UpdErr = $false
    Save-UpdateCfg; Set-UpdStatus 'upd.st.idle'
    if ($code -eq 'github' -or $script:UpdCfg.path) { Start-UpdateCheck } })
$ui.LangBox.add_SelectionChanged({
    if ($script:LangSetting -or -not $ui.LangBox.SelectedItem) { return }
    $code = [string]$ui.LangBox.SelectedItem['Code']
    if ($code -eq $script:Cfg.lang) { return }
    $script:Cfg.lang = $code
    $script:Lang = if ($code -eq 'auto') { Get-SystemLang } else { $code }
    Save-Config $script:Applied
    Switch-Language })
$win.add_StateChanged({
    $VM['MaxGlyph'] = (Glyph $(if ($win.WindowState -eq 'Maximized') { 0xE923 } else { 0xE922 }))
    $ui.Root.Margin = $(if ($win.WindowState -eq 'Maximized') { [Windows.Thickness]::new(7) } else { [Windows.Thickness]::new(0) }) })
$win.add_SizeChanged({ Set-Layout })
$win.add_PreviewKeyDown({ param($s, $e)
    if ($e.Key -eq 'Escape') {
      if ($script:DlgMode) { Close-Dialog; $e.Handled = $true }
      elseif ($script:Compact -and $script:Drawer) { $script:Drawer = $false; Update-Detail; $e.Handled = $true }
    } })
$win.add_Closing({ param($s, $e)
    if (-not $script:Quitting -and (Get-TrayOn) -and $script:NI) { $e.Cancel = $true; $win.Hide() } })
$win.add_Closed({
    if ($script:NI) { $script:NI.Visible = $false; $script:NI.Dispose(); $script:NI = $null }
    if ($script:Watch) { $script:Watch.Stop() }
    if ([Windows.Application]::Current) { [Windows.Application]::Current.Shutdown() } })

# ---------- Screenshot (development only) ----------
function Save-Png([Windows.FrameworkElement]$el, [string]$path, [int]$w, [int]$h) {
  $el.Width = $w; $el.Height = $h
  # drain the dispatcher queue (bindings and list containers) before measuring
  $el.Dispatcher.Invoke([Action]{ }, [Windows.Threading.DispatcherPriority]::ContextIdle)
  $el.Measure([Windows.Size]::new($w, $h)); $el.Arrange([Windows.Rect]::new(0, 0, $w, $h))
  Move-Indicators
  $el.Measure([Windows.Size]::new($w, $h)); $el.Arrange([Windows.Rect]::new(0, 0, $w, $h))
  $el.Dispatcher.Invoke([Action]{ }, [Windows.Threading.DispatcherPriority]::ContextIdle)
  $el.UpdateLayout()
  $rtb = New-Object Windows.Media.Imaging.RenderTargetBitmap($w, $h, 96, 96, [Windows.Media.PixelFormats]::Pbgra32)
  $rtb.Render($el)
  $enc = New-Object Windows.Media.Imaging.PngBitmapEncoder
  $enc.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($rtb))
  $fs = [IO.File]::Create($path); try { $enc.Save($fs) } finally { $fs.Dispose() }
}
function Invoke-Shot {
  $base = [IO.Path]::Combine([IO.Path]::GetDirectoryName($Shot), [IO.Path]::GetFileNameWithoutExtension($Shot))
  $r = $ui.Root
  $win.Width = 1100; $win.Height = 720
  Set-Layout 1100
  Refresh-All
  Save-Png $r $Shot 1100 720
  Go-Page 'ajustes'; Save-Png $r "$base-ajustes.png" 1100 720
  # Updates section (below the fold) with a made-up newer release, in memory only
  $ui.PageScroll.ScrollToVerticalOffset(430); Save-Png $r "$base-ajustes2.png" 1100 720
  $script:UpdInfo = @{ Version = '0.2.0'; Kind = 'github' }; Update-UpdateUi; Save-Png $r "$base-update.png" 1100 720
  $script:UpdInfo = $null; Update-UpdateUi
  Go-Page 'privacidad'; Select-Tweak 'telemetria.tareas'; Save-Png $r "$base-privacidad.png" 1100 720
  Go-Page 'apps'; Select-Tweak 'apps.patrocinadas'; Save-Png $r "$base-apps.png" 1100 720
  $ui.DetailScroll.ScrollToVerticalOffset(300); Save-Png $r "$base-apps2.png" 1100 720
  Go-Page 'xbox'; Save-Png $r "$base-xbox.png" 1100 720
  Go-Page 'edge'; Save-Png $r "$base-edge.png" 1100 720
  # dialog with a made-up diff (in memory only)
  Go-Page 'inicio'
  [void]$script:Applied.Remove('apps.teams'); [void]$script:Applied.Remove('edge.quitar'); [void]$script:Target.Remove('busqueda.web'); [void]$script:Target.Remove('telemetria.tareas')
  foreach ($id in 'apps.teams', 'edge.quitar') { [void]$script:Target.Add($id) }
  [void]$script:Applied.Add('busqueda.web'); [void]$script:Applied.Add('telemetria.tareas')
  Refresh-All
  Open-Dialog 'apply' $null
  Save-Png $r "$base-dialogo.png" 1100 720
  Close-Dialog
  Save-Png $r "$base-pendiente.png" 1100 720
  # light variant
  Set-Theme (-not $script:Dark); Save-Png $r "$base-claro.png" 1100 720
  # narrow window
  $win.Width = 940; Set-Layout 940; Refresh-All; Save-Png $r "$base-estrecha.png" 940 640
}

# ---------- Start-up sequence ----------
$script:IsShotRun = $IsShot
$script:Watch = $null; $script:OptBusy = $false; $script:LangSetting = $false; $script:NoSearch = $false; $script:LayoutDone = $false
$bk = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion' -ErrorAction SilentlyContinue
$osName = [string]$bk.ProductName
if ($OsBuild -ge 22000) { $osName = $osName -replace 'Windows 10', 'Windows 11' }
$script:BuildStr = '{0}.{1}' -f $bk.CurrentBuild, $bk.UBR
$VM['DevName'] = $env:COMPUTERNAME; $VM['DevOs'] = ($osName + ' ' + $bk.DisplayVersion).Trim()
$VM['AdminVis'] = (Vis ($IsAdmin -or $IsShot)); $VM['MaxGlyph'] = (Glyph 0xE922)
$VM['LogVis'] = (Vis $false); $VM['LogChev'] = (Glyph 0xE70D); $VM['ToastVis'] = (Vis $false); $VM['DlgVis'] = (Vis $false)
$VM['PendVis'] = (Vis $false); $VM['PendIdleVis'] = (Vis $true); $VM['PendBusyVis'] = (Vis $false); $VM['PgValue'] = 0.0
$VM['CheckText'] = (T 'home.checking'); $VM['CheckIdleVis'] = (Vis $true); $VM['CheckBusyVis'] = (Vis $false); $VM['Idle'] = $true; Set-OptReady $true
$VM['NavFull'] = (Vis $true); $VM['FolderPath'] = $Root; $VM['DetailVis'] = (Vis $false); $VM['DCloseVis'] = (Vis $false)
Initialize-Rows
Set-Theme (Get-AppsDark)
Update-Texts; Update-LangBox; Update-UpdSrcBox
$VM['DevBuild'] = T 'dev.build' @{ b = $script:BuildStr }
Start-Probe
Start-Metrics
Start-AppInfo
Refresh-All

if ($IsShot) {
  try { Invoke-Shot } catch { Write-Error $_; exit 1 }
  return
}

# WPF application (it only closes through Exit-App or when the window closes without a tray icon)
$app.add_DispatcherUnhandledException({ param($s, $e)
    try { Add-Content -Path (Join-Path $env:TEMP 'quntur-ui-error.log') -Value ('{0} {1}' -f (Get-Date -f s), $e.Exception.Message) } catch { }
    $e.Handled = $true })
Initialize-Backdrop
Set-AppIdentity
Set-Theme (Get-AppsDark)
$script:Watch = New-Object Quntur.ThemeWatch $win.Dispatcher
$script:Watch.add_Changed([Action]{ $d = Get-AppsDark; if ($d -ne $script:Dark) { Set-Theme $d; Refresh-All } })
if ($Cfg.tray) { Initialize-Tray }
# On open: the engine adopts the tweaks that were already in place on the system (it runs elevated, reads HKLM and Appx of all users)
Start-Run @(, @('-Adopt')) 'check' $null
$script:Live = $true
$PollTimer.Start()
# Updater housekeeping (leftover <exe>.old, old temp folders) and the automatic check: on by default, at most once per 24 h.
if ($script:UpdOk) {
  Start-Async $UpdCleanSb @($UpdLib, [string]$env:QUNTUR_EXE) $null
  if ($script:UpdCfg.auto -and (Test-QunturDue $script:UpdCfg.last (Get-Date))) { Start-UpdateCheck $true }
}
if ($Tray -and $Cfg.tray) { [void](New-Object Windows.Interop.WindowInteropHelper $win).EnsureHandle() } else { $win.Show() }
Update-TrayText
$win.Dispatcher.BeginInvoke([Windows.Threading.DispatcherPriority]::Loaded, [Action]{ Set-Layout; Request-Indicators }) | Out-Null
try { [void]$app.Run() } finally {
  if ($script:NI) { $script:NI.Visible = $false; $script:NI.Dispose() }
  if ($script:Watch) { $script:Watch.Stop() }
  if ($Mutex) { try { $Mutex.ReleaseMutex() } catch { } }
}
