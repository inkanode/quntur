$ErrorActionPreference = 'Stop'
$g = Join-Path (Split-Path -Parent $PSScriptRoot) 'guardian.ps1'
$ast = [Management.Automation.Language.Parser]::ParseFile($g, [ref]$null, [ref]$null)
$want = 'Get-RegKind', 'Get-RegValueName', 'Read-RegValue', 'Get-RegTopMissing', 'Get-RegState', 'Test-RegAction', 'Write-RegValue', 'Set-RegAction', 'Remove-RegCreated', 'Remove-RegValue', 'Undo-RegAction'
$fns = $ast.FindAll({ param($n) $n -is [Management.Automation.Language.FunctionDefinitionAst] -and $want -contains $n.Name }, $true)
if ($fns.Count -ne $want.Count) { throw "found $($fns.Count) of $($want.Count) functions" }
foreach ($f in $fns) { . ([scriptblock]::Create($f.Extent.Text)) }
function Msg($k, $a) { @{ k = $k; a = $a } }
function Assert($c, $m) { if (-not $c) { throw "FAIL: $m" } }

$base = 'HKCU:\Software\QunturSelfTest'
if (Test-Path $base) { Remove-Item $base -Recurse -Force }
New-Item $base -Force | Out-Null
New-ItemProperty $base -Name Keep -Value 'x' -PropertyType String | Out-Null
$t = @{ Id = 'test' }
try {
  # DWORD on a missing value in an existing key
  $a = @{ Type = 'Reg'; Path = $base; Name = 'D1'; Value = 0; Default = $null }
  $rec = Get-RegState $a
  Assert ($null -ne (Test-RegAction $t $a)) 'dword out of place before set'
  Set-RegAction $t $a
  Assert ($null -eq (Test-RegAction $t $a)) 'dword in place after set'
  Undo-RegAction $t $a $rec
  Assert (-not (Read-RegValue $a).Exists) 'dword removed on undo'

  # String that replaces a previous value and restores it
  New-ItemProperty $base -Name S1 -Value 'Allow' -PropertyType String | Out-Null
  $a = @{ Type = 'Reg'; Path = $base; Name = 'S1'; Kind = 'String'; Value = 'Deny'; Default = 'Allow' }
  $rec = Get-RegState $a
  Set-RegAction $t $a
  Assert ((Get-ItemPropertyValue $base S1) -ceq 'Deny') 'string set'
  Assert ($null -eq (Test-RegAction $t $a)) 'string in place'
  Undo-RegAction $t $a $rec
  Assert ((Get-ItemPropertyValue $base S1) -ceq 'Allow') 'string restored'

  # Empty (Default) in a new deep key: undo deletes the keys it created
  $deep = "$base\CLSID\{x}\InprocServer32"
  $a = @{ Type = 'Reg'; Path = $deep; Name = '(Default)'; Kind = 'String'; Value = ''; Default = $null }
  $rec = Get-RegState $a
  Assert ($rec.Created -eq "$base\CLSID") "created top = $($rec.Created)"
  Set-RegAction $t $a
  $k = Get-Item $deep; $dv = $k.GetValue(''); $k.Close()
  Assert ($dv -ceq '') 'default value set to empty string'
  Assert ($null -eq (Test-RegAction $t $a)) 'default in place'
  Undo-RegAction $t $a $rec
  Assert (-not (Test-Path "$base\CLSID")) 'created keys removed'
  Assert ((Get-ItemPropertyValue $base Keep) -eq 'x') 'pre-existing key and value untouched'

  # Created key that gained another value: it is not deleted
  $a = @{ Type = 'Reg'; Path = "$base\P"; Name = 'D2'; Value = 1; Default = $null }
  $rec = Get-RegState $a
  Set-RegAction $t $a
  New-ItemProperty "$base\P" -Name Other -Value 1 -PropertyType DWord | Out-Null
  Undo-RegAction $t $a $rec
  Assert (Test-Path "$base\P") 'key with foreign value kept'
  Assert (-not (Read-RegValue $a).Exists) 'own value removed'
  'OK reg'
}
finally { Remove-Item $base -Recurse -Force -ErrorAction SilentlyContinue }

