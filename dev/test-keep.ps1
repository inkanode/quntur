$ErrorActionPreference = 'Stop'
# Engine "keep" test with a temporary config.json: touches neither config.json, estado.json nor the system.
$g = Join-Path (Split-Path -Parent $PSScriptRoot) 'guardian.ps1'
$ast = [Management.Automation.Language.Parser]::ParseFile($g, [ref]$null, [ref]$null)
$want = 'ConvertTo-Hash', 'Read-Json', 'Get-KeepNames', 'Test-Kept', 'Test-AppxAction', 'Set-AppxAction'
$fns = $ast.FindAll({ param($n) $n -is [Management.Automation.Language.FunctionDefinitionAst] -and $want -contains $n.Name }, $true)
if ($fns.Count -ne $want.Count) { throw "found $($fns.Count) of $($want.Count) functions" }
foreach ($f in $fns) { . ([scriptblock]::Create($f.Extent.Text)) }
function Msg($k, $a) { @{ k = $k; a = $a } }
function Assert($c, $m) { if (-not $c) { throw "FAIL: $m" } }
$script:Installed = @([pscustomobject]@{ Name = 'Netflix.App' }, [pscustomobject]@{ Name = 'Other.App' })
function Get-AppxAll { $script:Installed }
function Get-ProvPkg($n) { }
$script:Removed = 0
function Get-AppxPackage { [CmdletBinding()] param([switch]$AllUsers, $Name) $script:Installed | Where-Object { $_.Name -like $Name } }
function Remove-AppxPackage { [CmdletBinding()] param([Parameter(ValueFromPipeline)]$p, [switch]$AllUsers) process { $script:Removed++ } }

$tmp = Join-Path $env:TEMP 'quntur-test-keep.json'
$ConfigFile = $tmp
try {
  $t = @{ Id = 'x'; Group = $null }
  $a = @{ Type = 'Appx'; Name = '*Netflix*'; State = 'Absent'; StoreId = $null }
  $b = @{ Type = 'Appx'; Name = 'Other.App'; State = 'Absent'; StoreId = $null }

  # old config without "keep"
  Set-Content $tmp '{"version":2,"enabled":["x"],"off":[]}'
  $script:KeepCache = $null
  Assert (-not (Test-Kept $t $a)) 'no keep key: nothing kept'
  Assert ($null -ne (Test-AppxAction $t $a)) 'no keep key: app out of place'

  # with "keep"
  Set-Content $tmp '{"version":2,"enabled":["x"],"off":[],"keep":["*Netflix*"]}'
  $script:KeepCache = $null
  Assert (Test-Kept $t $a) 'kept by exact catalog name'
  Assert ($null -eq (Test-AppxAction $t $a)) 'kept app: Test returns no note'
  Assert ($null -ne (Test-AppxAction $t $b)) 'not kept app still out of place'
  $script:Removed = 0; Set-AppxAction $t $a
  Assert ($script:Removed -eq 0) 'kept app: Set does nothing'
  Set-AppxAction $t $b
  Assert ($script:Removed -eq 1) 'not kept app: Set removes it'

  # Group and State Present do not use keep
  $tg = @{ Id = 'xbox.minimo'; Group = 'xbox' }
  Assert (-not (Test-Kept $tg $a)) 'group tweak ignores keep'
  Assert ($null -ne (Test-AppxAction $tg $a)) 'group tweak: app still out of place'
  $pr = @{ Type = 'Appx'; Name = '*Netflix*'; State = 'Present'; StoreId = $null }
  Assert (-not (Test-Kept $t $pr)) 'Present action ignores keep'
  'OK keep'
}
finally { Remove-Item $tmp -ErrorAction SilentlyContinue }
