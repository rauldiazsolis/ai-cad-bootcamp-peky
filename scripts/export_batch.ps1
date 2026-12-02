<#
.SYNOPSIS
    Exporta un archivo .scad a Binary STL (uno o por cada perfil) y genera su preview PNG.
.EXAMPLE
    .\scripts\export_batch.ps1 -ScadPath "modulos\01-calibracion-fdm\batch_01_calibracion.scad" -PreviewPath "modulos\01-calibracion-fdm\preview_batch_01.png"
.EXAMPLE
    .\scripts\export_batch.ps1 -ScadPath "modulos\02-ingenieria-inversa\batch_02.scad" -Perfiles @("PLA_04", "PETG_04") -PreviewPath "modulos\02-ingenieria-inversa\preview_batch_02.png"
#>
param(
    [Parameter(Mandatory = $true)]
    [string]$ScadPath,

    [string[]]$Perfiles = @(),

    [string]$PreviewPath = ""
)

$ErrorActionPreference = "Stop"
$OpenScad = "C:\Program Files\OpenSCAD (Nightly)\openscad.com"

if (-not (Test-Path $OpenScad)) {
    throw "No se encontró openscad.com en $OpenScad"
}
if (-not (Test-Path $ScadPath)) {
    throw "No se encontró el archivo .scad: $ScadPath"
}

$dir = Split-Path -Parent $ScadPath
$base = [System.IO.Path]::GetFileNameWithoutExtension($ScadPath)

if ($Perfiles.Count -eq 0) {
    $outStl = Join-Path $dir "$base.stl"
    Write-Host "Exportando Binary STL: $outStl"
    & $OpenScad --backend=manifold --export-format binstl -o $outStl $ScadPath
} else {
    foreach ($p in $Perfiles) {
        $outStl = Join-Path $dir "${base}_${p}.stl"
        Write-Host "Exportando Binary STL ($p): $outStl"
        & $OpenScad --backend=manifold --export-format binstl -D "perfil_material=`"$p`"" -o $outStl $ScadPath
    }
}

if ($PreviewPath -ne "") {
    Write-Host "Generando preview PNG: $PreviewPath"
    & $OpenScad --backend=manifold --imgsize=1200,720 --autocenter --viewall --camera=0,0,0,55,0,25,240 --projection=p --colorscheme=Cornfield -o $PreviewPath $ScadPath
}

Write-Host "Exportación finalizada."

