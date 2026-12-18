# Builds two exes from the same launcher (launcher\Quntur.cs), each with the app files embedded as a zip resource:
#   dist\Quntur-portable.exe (edition.txt = portable)   dist\Quntur-setup.exe (edition.txt = installed)
# edition.txt exists only inside each zip (generated here, not a source file).
# Only the .NET Framework csc.exe that ships with Windows. Usage: powershell -File dev\build-exe.ps1
# The version comes from the root VERSION file (single source of truth): it is compiled into the exes (0.1.0 -> file version 0.1.0.0,
# product version 0.1.0), shipped as VERSION in the zip, and dist\SHA256SUMS.txt lists the SHA256 of both exes (sha256sum format).
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$csc = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
if (-not (Test-Path $csc)) { throw "csc.exe not found: $csc" }
Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
$version = ([IO.File]::ReadAllText((Join-Path $root 'VERSION'))).Trim()
if ($version -notmatch '^\d+\.\d+\.\d+$') { throw "VERSION must look like 1.2.3, got: $version" }

# App files (whitelist): engine, catalog, ui (ui.ps1/ui.xaml/theme.xaml/common.ps1 and the installer window setup.ps1/setup.xaml, all picked up by the ui\ walk),
# languages, brand assets the UI loads.
# Never packed: dev, dist, launcher, user data (config/estado/revision/registro/juegos.on/progreso.json), *.log, screenshots.
$files = New-Object Collections.Generic.List[string]
foreach ($f in 'guardian.ps1', 'tweaks.psd1') { $files.Add($f) }
foreach ($d in 'ui', 'lang') {
  Get-ChildItem (Join-Path $root $d) -File -Recurse | ForEach-Object { $files.Add($_.FullName.Substring($root.Length + 1)) }
}
$files.Add('VERSION')
$files.Add('brand\quntur.ico')
Get-ChildItem (Join-Path $root 'brand') -File -Filter 'quntur-*.png' | ForEach-Object { $files.Add($_.FullName.Substring($root.Length + 1)) }
$files = $files | Where-Object { $_ -notmatch '\.log$' } | Sort-Object -Unique
foreach ($need in 'ui\setup.ps1', 'ui\setup.xaml', 'ui\theme.xaml', 'ui\common.ps1', 'ui\requires.ps1', 'ui\update.ps1', 'VERSION') { if ($files -notcontains $need) { throw "not in the package whitelist: $need" } }
foreach ($f in $files) { if (-not (Test-Path (Join-Path $root $f))) { throw "missing app file: $f" } }

$tmp = Join-Path ([IO.Path]::GetTempPath()) ('quntur-build-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $tmp | Out-Null
try {
  # The UI self-elevates (ui.ps1 relaunches itself with RunAs), so the exe stays asInvoker.
  $manifest = Join-Path $tmp 'Quntur.manifest'
  $xml = @'
<?xml version="1.0" encoding="utf-8"?>
<assembly manifestVersion="1.0" xmlns="urn:schemas-microsoft-com:asm.v1">
  <trustInfo xmlns="urn:schemas-microsoft-com:asm.v3">
    <security>
      <requestedPrivileges>
        <requestedExecutionLevel level="asInvoker" uiAccess="false" />
      </requestedPrivileges>
    </security>
  </trustInfo>
  <compatibility xmlns="urn:schemas-microsoft-com:compatibility.v1">
    <application>
      <supportedOS Id="{8e0f7a12-bfb3-4fe8-b9a5-48fd50a15a9a}" />
    </application>
  </compatibility>
</assembly>
'@
  [IO.File]::WriteAllText($manifest, ($xml -replace "`r`n", "`n"), (New-Object Text.UTF8Encoding($false)))

  # Version attributes, generated from VERSION and compiled next to the launcher source.
  $verCs = Join-Path $tmp 'Version.cs'
  $verText = "using System.Reflection;`n[assembly: AssemblyVersion(`"$version.0`")]`n[assembly: AssemblyFileVersion(`"$version.0`")]`n[assembly: AssemblyInformationalVersion(`"$version`")]`n"
  [IO.File]::WriteAllText($verCs, $verText, (New-Object Text.UTF8Encoding($false)))

  $dist = Join-Path $root 'dist'
  New-Item -ItemType Directory -Force -Path $dist | Out-Null
  $editions = @(@('portable', 'Quntur-portable.exe'), @('installed', 'Quntur-setup.exe'))
  foreach ($ed in $editions) {
    $zipPath = Join-Path $tmp ('app-' + $ed[0] + '.zip')
    $fs = [IO.File]::Open($zipPath, 'Create')
    $zip = New-Object IO.Compression.ZipArchive($fs, [IO.Compression.ZipArchiveMode]::Create)
    try {
      foreach ($f in $files) {
        $e = $zip.CreateEntry(($f -replace '\\', '/'), [IO.Compression.CompressionLevel]::Optimal)
        $out = $e.Open()
        $bytes = [IO.File]::ReadAllBytes((Join-Path $root $f))
        $out.Write($bytes, 0, $bytes.Length)
        $out.Dispose()
      }
      $e = $zip.CreateEntry('edition.txt', [IO.Compression.CompressionLevel]::Optimal)
      $out = $e.Open()
      $bytes = [Text.Encoding]::ASCII.GetBytes($ed[0])
      $out.Write($bytes, 0, $bytes.Length)
      $out.Dispose()
    } finally { $zip.Dispose(); $fs.Dispose() }

    $exeTmp = Join-Path $dist ($ed[1] + '.tmp')
    $exe = Join-Path $dist $ed[1]
    $cscArgs = @('/nologo', '/target:winexe', '/platform:anycpu', '/optimize+', "/out:$exeTmp",
      "/win32icon:$(Join-Path $root 'brand\quntur.ico')", "/win32manifest:$manifest",
      "/resource:$zipPath,app.zip",
      '/reference:System.Windows.Forms.dll', '/reference:System.IO.Compression.dll', '/reference:System.IO.Compression.FileSystem.dll',
      (Join-Path $root 'launcher\Quntur.cs'), $verCs)
    & $csc @cscArgs
    if ($LASTEXITCODE) { throw "csc failed ($LASTEXITCODE)" }
    Move-Item -Force $exeTmp $exe
    Write-Output ("OK {0} ({1}, {2} files + edition.txt, {3:N0} bytes, version {4})" -f $exe, $ed[0], @($files).Count, (Get-Item $exe).Length, $version)
  }

  # SHA256SUMS.txt (sha256sum format, LF): the updater checks downloads against it. Upload it with the exes to the same release.
  $sums = foreach ($ed in $editions) {
    $h = (Get-FileHash -LiteralPath (Join-Path $dist $ed[1]) -Algorithm SHA256).Hash.ToLowerInvariant()
    "$h  $($ed[1])"
  }
  [IO.File]::WriteAllText((Join-Path $dist 'SHA256SUMS.txt'), (($sums -join "`n") + "`n"), (New-Object Text.UTF8Encoding($false)))
  Write-Output ("OK {0}" -f (Join-Path $dist 'SHA256SUMS.txt'))
} finally { Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue }
