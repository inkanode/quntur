$ErrorActionPreference = 'Stop'
# Load only the functions under test. Detection, actions and state writes are mocked.
$root = Split-Path -Parent $PSScriptRoot
. (Join-Path $root 'ui\requires.ps1')
$g = Join-Path $root 'guardian.ps1'
$ast = [Management.Automation.Language.Parser]::ParseFile($g, [ref]$null, [ref]$null)
$want = 'Get-Catalog', 'Get-RunIds', 'Get-Kind', 'Get-ActionKey', 'Get-Rec', 'Get-Adoptable', 'Test-Tweak', 'Invoke-Tweak', 'Undo-Tweak'
$fns = $ast.FindAll({ param($n) $n -is [Management.Automation.Language.FunctionDefinitionAst] -and $want -contains $n.Name }, $true)
if ($fns.Count -ne $want.Count) { throw "found $($fns.Count) of $($want.Count) functions" }
foreach ($f in $fns) { . ([scriptblock]::Create($f.Extent.Text)) }

function Assert($c, $m) { if (-not $c) { throw "FAIL: $m" } }
function Msg($k, $a) { @{ k = $k; a = $a } }
function Test-EdgePresent { $script:EdgeQueries++; $script:EdgeInstalled }
function Test-OneDrivePresent { $true }
function Test-PaintPresent { $true }
function Get-OffIds { }
function Get-KeepNames { }
function Test-Kept($t, $a) { $false }
function Test-RegAction($t, $a) { $script:Tests++; if ($script:OutOfPlace) { Msg 'mock' } }
function Set-RegAction($t, $a) { $script:Sets++ }
function Save-Snapshot($t) { $script:Snapshots++ }
function Undo-RegAction($t, $a, $rec) { $script:Restored += $rec.Value }
function Save-Json($file, $state) { $script:Saves++ }

$CatalogFile = Join-Path $root 'tweaks.psd1'
$catalog = Get-Catalog
$byId = @{}
foreach ($t in $catalog.Tweaks) {
  $byId[$t.Id] = $t
  if ($t.Requires) { Assert ($RequirementDefs.ContainsKey($t.Requires)) "unknown requirement for $($t.Id)" }
}
$edgeIds = @($catalog.Tweaks | Where-Object { $_.Category -eq 'edge' -and $_.Id -notin 'edge.quitar', 'edge.bloqueo', 'edge.modo-ie' })
foreach ($t in $edgeIds) { Assert ($t.Requires -eq 'Edge') "missing Edge requirement for $($t.Id)" }
foreach ($id in 'edge.quitar', 'edge.bloqueo', 'edge.modo-ie', 'apps.onedrive') {
  Assert (-not $byId[$id].Requires) "$id must remain independent"
}

# Isolate the generic check/apply loops from actual catalog actions.
$act = @{ Type = 'Reg'; Path = 'mock'; Name = 'Enabled' }
$edge = @{ Id = 'edge.ia'; Requires = 'Edge'; Actions = @($act) }
$byId[$edge.Id] = $edge
$sel = @('edge.ia', 'edge.anuncios', 'edge.quitar', 'edge.bloqueo', 'edge.modo-ie', 'interfaz.nav-onedrive', 'apps.onedrive')
$entries = New-Object 'System.Collections.Generic.List[object]'
$script:EdgeInstalled = $false; $script:EdgeQueries = 0
$run = @(Get-RunIds $byId $sel @() $entries)
Assert (($run -join ',') -eq 'edge.quitar,edge.bloqueo,edge.modo-ie,apps.onedrive') 'missing or selected-for-removal dependencies are skipped'
Assert ($script:EdgeQueries -eq 1) 'Edge presence is cached across rows'
Assert ($entries.Count -eq 2 -and -not @($entries | Where-Object { $_.c }).Count) 'one informational note per requirement'
Assert ($entries[0].m.k -eq 'note.requires' -and $entries[1].m.k -eq 'note.requires.removal') 'missing and removal reasons'

$script:Tests = 0; $script:Sets = 0; $script:Snapshots = 0; $script:OutOfPlace = $true
foreach ($id in (Get-RunIds $byId @($edge.Id) @() $entries)) {
  Test-Tweak $byId[$id] $null
  Invoke-Tweak $byId[$id] $null
}
Assert ($script:Tests -eq 0 -and $script:Sets -eq 0 -and $script:Snapshots -eq 0) 'a skip does not check, apply or snapshot'
$script:OutOfPlace = $false
$smallCatalog = @{ Tweaks = @($edge) }
Assert (-not @(Get-Adoptable $smallCatalog @()).Count) 'unavailable tweaks are not adopted'
$script:EdgeInstalled = $true; $script:ReqCache.Clear()
Assert (-not @(Get-Adoptable $smallCatalog @('edge.quitar')).Count) 'tweaks are not adopted alongside their remover'
Assert (@(Get-Adoptable $smallCatalog @()).Count -eq 1) 'adoption resumes with the app present'
Assert (-not @(Get-RunIds $byId @($edge.Id, 'edge.quitar') @() $entries).Contains($edge.Id)) 'installed Edge is skipped when removal is selected'
$script:OutOfPlace = $true
foreach ($id in (Get-RunIds $byId @($edge.Id) @() $entries)) { [void](Invoke-Tweak $byId[$id] $null) }
Assert ($script:Sets -eq 1 -and $script:Snapshots -eq 1) 'a run without the remover can apply and snapshot'
Assert (Get-UnmetRequirement $byId['ia.paint'] @('apps.basicas') @()) 'a selected Appx remover blocks its dependent'
Assert (-not (Get-UnmetRequirement $byId['ia.paint'] @('apps.basicas') @('Microsoft.Paint'))) 'keeping Paint overrides its remover'

$script:EdgeInstalled = $false; $script:ReqCache.Clear()
$script:Restored = @(); $script:Saves = 0
$State = @{}
Undo-Tweak $edge
Assert ($script:Restored.Count -eq 0) 'a skipped tweak without saved state does not undo a default'
$State[$edge.Id] = @{ (Get-ActionKey $act) = @{ Value = 7 } }
Undo-Tweak $edge
Assert (($script:Restored -join ',') -eq '7' -and $script:Saves -eq 1 -and -not $State.ContainsKey($edge.Id)) 'saved state is restored when its app is absent'
'OK requires'
