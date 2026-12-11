# Downloads the third-party files the generator needs into the repository (vendor\ and fonts\) and checks them
# against vendor\SHA256SUMS. The site then uses only files from this repository (no CDN, no download at deploy time).
# Usage (PowerShell 7, from any folder):
#   .\scripts\update-vendor.ps1                 # download the pinned versions below and verify them
#   .\scripts\update-vendor.ps1 -WriteHashes    # after changing a version: download and write new SHA256SUMS
# Requires Windows 10/11 (includes tar.exe) or another system with tar.
param([switch]$WriteHashes)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
Set-Location (Split-Path -Parent $PSScriptRoot)

# Pinned versions
$OpenScadPlayground = '2.4.0'      # contains OpenSCAD 2025.03.25 (git ce5039f8a) as WebAssembly, GPL-2.0-or-later
$OpenScadCommit = 'ce5039f8a'      # source of the OpenSCAD license text
$Three = '0.170.0'                 # MIT
$Fflate = '0.8.2'                  # MIT
$GoogleFonts = '0971bed9ebd93c249db44ee5a31ec097da47fe24'   # commit of github.com/google/fonts
$GF = "https://raw.githubusercontent.com/google/fonts/$GoogleFonts"
$fonts = Get-Content fonts/fonts.json -Raw | ConvertFrom-Json

function Get-Npm([string]$name, [string]$version, [string]$dir) {
    $tgz = Join-Path $tmp "$name.tgz"
    Invoke-WebRequest -UseBasicParsing -Uri "https://registry.npmjs.org/$name/-/$name-$version.tgz" -OutFile $tgz
    New-Item -ItemType Directory -Path $dir | Out-Null
    tar -xzf $tgz -C $dir
    if ($LASTEXITCODE -ne 0) { throw "tar could not extract $name." }
    Join-Path $dir 'package'
}
function Copy-New([string]$from, [string]$to) {
    $d = Split-Path -Parent $to
    if (-not (Test-Path $d)) { New-Item -ItemType Directory -Path $d -Force | Out-Null }
    Copy-Item $from $to -Force
}

$tmp = Join-Path ([IO.Path]::GetTempPath()) ("scad-vendor-" + [Guid]::NewGuid())
New-Item -ItemType Directory -Path $tmp | Out-Null
try {
    # Old local engine folder (before the files were kept in the repository)
    if (Test-Path engine) { Remove-Item engine -Recurse -Force; Write-Host 'Removed the old engine folder.' }
    foreach ($d in 'vendor/openscad', 'vendor/three', 'vendor/fflate') { if (Test-Path $d) { Remove-Item $d -Recurse -Force } }
    Get-ChildItem fonts -File | Where-Object { $_.Name -notin 'fonts.json' } | Remove-Item -Force

    Write-Host "OpenSCAD (openscad-playground $OpenScadPlayground) ..."
    $p = Get-Npm 'openscad-playground' $OpenScadPlayground (Join-Path $tmp 'osp')
    Copy-New "$p/dist/wasm/openscad.js" 'vendor/openscad/openscad.js'
    Copy-New "$p/dist/wasm/openscad.wasm" 'vendor/openscad/openscad.wasm'
    Invoke-WebRequest -UseBasicParsing -Uri "https://raw.githubusercontent.com/openscad/openscad/$OpenScadCommit/COPYING" -OutFile 'vendor/openscad/COPYING'
    Expand-Archive -Path "$p/dist/libraries/fonts.zip" -DestinationPath (Join-Path $tmp 'pgfonts') -Force
    Copy-Item (Join-Path $tmp 'pgfonts/fonts.conf') fonts/
    Copy-Item (Join-Path $tmp 'pgfonts/LICENSE') fonts/LICENSE-Liberation-Noto.txt

    Write-Host "three.js $Three ..."
    $p = Get-Npm 'three' $Three (Join-Path $tmp 'three')
    Copy-New "$p/build/three.module.js" 'vendor/three/three.module.js'
    foreach ($f in 'controls/OrbitControls.js', 'loaders/STLLoader.js', 'environments/RoomEnvironment.js') {
        Copy-New "$p/examples/jsm/$f" "vendor/three/addons/$f"
    }
    Copy-New "$p/LICENSE" 'vendor/three/LICENSE'

    Write-Host "fflate $Fflate ..."
    $p = Get-Npm 'fflate' $Fflate (Join-Path $tmp 'fflate')
    Copy-New "$p/esm/browser.js" 'vendor/fflate/browser.js'
    Copy-New "$p/LICENSE" 'vendor/fflate/LICENSE'

    Write-Host 'Fonts ...'
    foreach ($f in $fonts) {
        foreach ($file in $f.styles.PSObject.Properties.Value) {
            if ($f.source -eq 'playground') { Copy-Item (Join-Path $tmp "pgfonts/$file") "fonts/$file" }
            else { Invoke-WebRequest -UseBasicParsing -Uri "$GF/$($f.source)/$file" -OutFile "fonts/$file" }
        }
        if ($f.license) {
            $target = ($f.family -replace ' ', '') + '-' + $f.license
            Invoke-WebRequest -UseBasicParsing -Uri "$GF/$($f.source)/$($f.license)" -OutFile "fonts/$target"
        }
    }
} finally {
    Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
}

# Checksums of all downloaded files (sorted, forward slashes, like sha256sum)
$files = @(Get-ChildItem vendor -Recurse -File | Where-Object { $_.Name -ne 'SHA256SUMS' -and $_.Name -ne 'README.md' }) +
         @(Get-ChildItem fonts -File | Where-Object { $_.Name -ne 'fonts.json' })
$root = (Get-Location).Path
$lines = $files | ForEach-Object {
    $rel = [IO.Path]::GetRelativePath($root, $_.FullName) -replace '\\', '/'
    '{0}  {1}' -f (Get-FileHash $_.FullName -Algorithm SHA256).Hash.ToLowerInvariant(), $rel
} | Sort-Object { $_.Substring(66) } -Culture ([Globalization.CultureInfo]::InvariantCulture)
$sums = 'vendor/SHA256SUMS'
if ($WriteHashes) {
    [IO.File]::WriteAllText((Join-Path $root $sums), ($lines -join "`n") + "`n", (New-Object Text.UTF8Encoding $false))
    Write-Host "Wrote $sums ($($lines.Count) files)."
} else {
    $expected = (Get-Content $sums) | Where-Object { $_ }
    $diff = Compare-Object $expected $lines
    if ($diff) {
        $diff | ForEach-Object { Write-Host ("{0} {1}" -f $_.SideIndicator, $_.InputObject) }
        throw "The downloaded files do not match $sums (<= expected, => downloaded). Nothing has been committed."
    }
    Write-Host "All $($lines.Count) files match $sums."
}
$size = (($files | Measure-Object Length -Sum).Sum) / 1MB
Write-Host ("Vendor files ready: {0:N1} MB in .\vendor and .\fonts" -f $size)
