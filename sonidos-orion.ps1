# Genera los dos sonidos de ORION y los deja donde Handy los busca.
# Filosofia Silencio Sideral: susurros, no declaraciones. Cortos y limpios,
# porque se oyen decenas de veces al dia.
#
#   inicio -> dos armonicos que suben (E6 + B6), cristal
#   fin    -> dos que bajan (B5 + E5), se apaga solo
#
# Formato identico al original: 44100 Hz, estereo, PCM 16 bits.

$ff = "ffmpeg"
$out = "D:\dictado-local\marca\sonidos"
New-Item -ItemType Directory -Force $out | Out-Null

$fmt = "aformat=sample_fmts=s16:sample_rates=44100:channel_layouts=stereo"

# inicio: sube. fundamental fuerte, armonico suave encima.
& $ff -y -v error -f lavfi -i "sine=f=1318.51:d=0.55" -f lavfi -i "sine=f=1975.53:d=0.55" `
  -filter_complex "[0:a]volume=0.55[a];[1:a]volume=0.22[b];[a][b]amix=inputs=2:normalize=0,afade=t=in:st=0:d=0.008,afade=t=out:st=0.04:d=0.5:curve=exp,volume=0.75,$fmt" `
  "$out\orion_start.wav"

# fin: baja. mas grave y un pelo mas largo, para que cierre.
& $ff -y -v error -f lavfi -i "sine=f=987.77:d=0.7" -f lavfi -i "sine=f=659.26:d=0.7" `
  -filter_complex "[0:a]volume=0.5[a];[1:a]volume=0.28[b];[a][b]amix=inputs=2:normalize=0,afade=t=in:st=0:d=0.008,afade=t=out:st=0.05:d=0.64:curve=exp,volume=0.72,$fmt" `
  "$out\orion_stop.wav"

foreach ($f in @("orion_start.wav", "orion_stop.wav")) {
    $i = Get-Item "$out\$f"
    Write-Output ("  {0,-18} {1} KB" -f $f, [math]::Round($i.Length / 1KB, 1))
}

# Handy reproduce el tema "marimba" segun el ajuste sound_theme, asi que los
# sonidos nuevos ocupan ese lugar. Los originales estan en resources-originales.
$destinos = @(
    "$env:LOCALAPPDATA\Handy\resources",
    "D:\dictado-local\src\Handy\src-tauri\resources"
)
foreach ($d in $destinos) {
    if (-not (Test-Path $d)) { Write-Output "  (no existe: $d)"; continue }
    foreach ($par in @(@("orion_start.wav", "marimba_start.wav"), @("orion_stop.wav", "marimba_stop.wav"))) {
        $dst = Join-Path $d $par[1]
        if ((Test-Path $dst) -and -not (Test-Path ($dst + ".orig"))) { Copy-Item $dst ($dst + ".orig") -Force }
        Copy-Item "$out\$($par[0])" $dst -Force
    }
    Write-Output "  instalados en $d"
}
