# Deja Handy configurado: espanol, GPU, reescritor local con Ollama.
# Correr con Handy CERRADO. Hace copia de seguridad y es idempotente.

$cfg = Join-Path $env:APPDATA "com.pais.handy\settings_store.json"
if (-not (Test-Path $cfg)) { throw "No existe el settings de Handy: $cfg" }

$bak = "$cfg.bak-" + (Get-Date -Format "yyyyMMdd-HHmmss")
Copy-Item $cfg $bak
Write-Output "copia de seguridad: $bak"

$store = Get-Content $cfg -Raw -Encoding UTF8 | ConvertFrom-Json
$s = $store.settings

$cambios = [ordered]@{
    selected_model            = "turbo"
    selected_language         = "es"
    transcribe_gpu_device     = 1
    experimental_enabled      = $true
    post_process_enabled      = $true
    post_process_provider_id  = "custom"
    post_process_selected_prompt_id = "dictado_es"
    push_to_talk              = $true
    extra_recording_buffer_ms = 300
    vad_enabled               = $true
    audio_feedback            = $true
    autostart_enabled         = $true
    append_trailing_space     = $true
}
foreach ($k in $cambios.Keys) {
    Write-Output ("  {0,-33} {1} -> {2}" -f $k, $s.$k, $cambios[$k])
    $s.$k = $cambios[$k]
}

# modelo del reescritor en el proveedor 'custom' (Ollama, localhost:11434)
$s.post_process_models.custom = "qwen2.5:3b-instruct"
Write-Output "  post_process_models.custom        -> qwen2.5:3b-instruct"

# prompt en espanol (reemplaza el propio si ya estaba)
$texto = Get-Content "D:\dictado-local\prompt-dictado-es.txt" -Raw -Encoding UTF8
$nuevo = [PSCustomObject]@{ id = "dictado_es"; name = "Dictado en español"; prompt = $texto }
$otros = @($s.post_process_prompts | Where-Object { $_.id -ne "dictado_es" })
$s.post_process_prompts = @($otros + $nuevo)
Write-Output "  post_process_prompts              -> +Dictado en español"

# atajos: ctrl+space choca con el cambio de idioma de Windows y con los IDE
$s.bindings.transcribe.current_binding = "ctrl+alt+space"
$s.bindings.transcribe_with_post_process.current_binding = "ctrl+shift+space"
Write-Output "  binding transcribe                -> ctrl+alt+space"
Write-Output "  binding transcribe_with_post_process -> ctrl+shift+space"

$json = $store | ConvertTo-Json -Depth 100
[System.IO.File]::WriteAllText($cfg, $json, (New-Object System.Text.UTF8Encoding($false)))
Write-Output "`nescrito: $cfg"

# verificacion: releer y confirmar que quedo
$v = Get-Content $cfg -Raw -Encoding UTF8 | ConvertFrom-Json
Write-Output "`n--- VERIFICACION ---"
Write-Output "modelo=$($v.settings.selected_model) idioma=$($v.settings.selected_language) gpu=$($v.settings.transcribe_gpu_device)"
Write-Output "postproc=$($v.settings.post_process_enabled) proveedor=$($v.settings.post_process_provider_id) modelo_llm=$($v.settings.post_process_models.custom)"
Write-Output "prompt_sel=$($v.settings.post_process_selected_prompt_id) prompts=$(@($v.settings.post_process_prompts).Count)"
Write-Output "atajo_crudo=$($v.settings.bindings.transcribe.current_binding) atajo_pulido=$($v.settings.bindings.transcribe_with_post_process.current_binding)"
