<#
.SYNOPSIS
    Atajo PowerShell de scripts/export.py (la lógica vive en Python: un solo lugar, SPOT).
    Exporta un .scad a Binary STL (uno o uno por perfil), genera el preview PNG y verifica el STL.
.EXAMPLE
    .\scripts\export_batch.ps1 -ScadPath "modulos\01-calibracion-fdm\batch_01_calibracion.scad" -PreviewPath "modulos\01-calibracion-fdm\preview_batch_01.png"
.EXAMPLE
    .\scripts\export_batch.ps1 -ScadPath "modulos\02-ingenieria-inversa\batch_02.scad" -Perfiles @("PLA_04", "PETG_04")
.NOTES
    Requiere Python 3.9+ (winget install Python.Python.3.12). Ruta de OpenSCAD: variable OPENSCAD o instalación por defecto.
#>
param(
    [Parameter(Mandatory = $true)]
    [string]$ScadPath,

    [string[]]$Perfiles = @(),

    [string]$PreviewPath = ""
)

$ErrorActionPreference = "Stop"
$exporter = Join-Path $PSScriptRoot "export.py"
# Compatible con Windows PowerShell 5.1 (sin operador ??)
$python = Get-Command python -ErrorAction SilentlyContinue
if (-not $python) { $python = Get-Command py -ErrorAction SilentlyContinue }
if (-not $python) { throw "No se encontró Python (winget install Python.Python.3.12)." }

$dir = Split-Path -Parent $ScadPath
$base = [System.IO.Path]::GetFileNameWithoutExtension($ScadPath)

if ($Perfiles.Count -eq 0) {
    $args_ = @($exporter, $ScadPath)
    if ($PreviewPath -ne "") { $args_ += @("--preview", $PreviewPath) }
    & $python.Source @args_
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
} else {
    $first = $true
    foreach ($p in $Perfiles) {
        $args_ = @($exporter, $ScadPath, "-o", (Join-Path $dir "${base}_${p}.stl"), "-D", "perfil_material=$p")
        if ($first -and $PreviewPath -ne "") { $args_ += @("--preview", $PreviewPath) }
        & $python.Source @args_
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
        $first = $false
    }
}
