# -*- coding: utf-8 -*-
"""Pasa un WAV por el circuito completo: Whisper Turbo y luego el reescritor.

Sirve para ver lo que el Senor deberia haber recibido en un dictado.
  python probar-circuito.py <ruta.wav>
"""
import json
import os
import subprocess
import sys
import time
import urllib.request

HANDY = os.path.expandvars(r"%LOCALAPPDATA%\Handy\handy.exe")
CFG = os.path.expandvars(r"%APPDATA%\com.pais.handy\settings_store.json")
URL = "http://127.0.0.1:11434/v1/chat/completions"

wav = sys.argv[1]

# 1. transcribir con el mismo motor y modelo que usa la app
salida = subprocess.run(
    [HANDY, "--transcribe-file", wav, "--model", "turbo", "--device-index", "1", "--json"],
    capture_output=True, text=True, encoding="utf-8", errors="replace",
)
crudo = ""
datos = {}
for linea in (salida.stdout or "").splitlines():
    if linea.startswith("{"):
        datos = json.loads(linea)
        crudo = datos.get("text", "")

print("=== CRUDO (Whisper Turbo, %ss de audio en %sms) ==="
      % (datos.get("audio_secs", "?"), datos.get("best_ms", "?")))
print(crudo)
print("palabras:", len(crudo.split()))

# 2. reescribir con el prompt real que tiene configurado la app
with open(CFG, encoding="utf-8") as f:
    s = json.load(f)["settings"]
plantilla = next(p["prompt"] for p in s["post_process_prompts"]
                 if p["id"] == s["post_process_selected_prompt_id"])
modelo = s["post_process_models"]["custom"]

cuerpo = json.dumps({
    "model": modelo,
    "messages": [{"role": "user", "content": plantilla.replace("${output}", crudo)}],
    "temperature": 0.1,
    "stream": False,
}).encode("utf-8")
req = urllib.request.Request(URL, data=cuerpo, headers={"Content-Type": "application/json"})
t0 = time.time()
with urllib.request.urlopen(req, timeout=180) as r:
    resp = json.loads(r.read().decode("utf-8"))
ms = int((time.time() - t0) * 1000)
pulido = resp["choices"][0]["message"]["content"].strip()

print()
print("=== PULIDO (%s, %d ms) ===" % (modelo, ms))
print(pulido)
print("palabras:", len(pulido.split()))
