# Viste a Handy con la marca ORION. Reversible: los originales quedaron en
# D:\dictado-local\resources-originales
#
# Sistema de color, respetando la regla dura: el cromado NUNCA se aplana.
#   reposo      -> Plata      (el simbolo orbital de siempre)
#   grabando    -> Betelgeuse (rojo, la estrella del hombro de Orion)
#   procesando  -> Oro
#   variantes _dark (barra de tareas clara) -> Grafito

$ff  = "ffmpeg"
$kit = "D:\ORION DOCS\BRAND\logos-por-color"
$res = "$env:LOCALAPPDATA\Handy\resources"

$mapa = @(
    @{ destino = "handy.png";                  color = "Plata" }
    @{ destino = "handy_warning.png";           color = "Ember-llama" }
    @{ destino = "recording.png";               color = "Betelgeuse-rojo" }
    @{ destino = "transcribing.png";            color = "Oro" }
    @{ destino = "tray_idle.png";               color = "Plata" }
    @{ destino = "tray_idle_dark.png";          color = "Grafito-claros" }
    @{ destino = "tray_recording.png";          color = "Betelgeuse-rojo" }
    @{ destino = "tray_recording_dark.png";     color = "Betelgeuse-rojo" }
    @{ destino = "tray_transcribing.png";       color = "Oro" }
    @{ destino = "tray_transcribing_dark.png";  color = "Oro" }
    @{ destino = "tray_idle_warning.png";       color = "Ember-llama" }
    @{ destino = "tray_idle_warning_dark.png";  color = "Ember-llama" }
)

foreach ($m in $mapa) {
    $src = Join-Path $kit ("ORION-" + $m.color + "-simbolo.png")
    if (-not (Test-Path $src)) { Write-Output ("  FALTA: " + $src); continue }
    $dst = Join-Path $res $m.destino
    & $ff -y -v error -i $src -vf "scale=64:64:flags=lanczos" -pix_fmt rgba $dst
    $kb = [math]::Round((Get-Item $dst).Length / 1KB, 1)
    Write-Output ("  {0,-28} <- {1,-16} {2} KB" -f $m.destino, $m.color, $kb)
}

Write-Output "`nlisto. Para revertir:"
Write-Output "  Copy-Item 'D:\dictado-local\resources-originales\*' '$res' -Recurse -Force"
