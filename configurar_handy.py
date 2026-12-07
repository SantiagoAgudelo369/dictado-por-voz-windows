# -*- coding: utf-8 -*-
"""Deja Handy configurado para dictar en espanol: GPU, atajos y reescritor local.

Se corre con Handy CERRADO. Hace copia de seguridad del settings antes de tocarlo.
Es idempotente: correrlo dos veces deja el mismo resultado.
"""
import json
import os
import shutil
import time

CFG = os.path.join(os.environ["APPDATA"], "com.pais.handy", "settings_store.json")

PROMPT_ID = "dictado_es"
PROMPT_ES = """Sos un corrector de dictado por voz. Recibis la transcripcion cruda de
alguien hablando en espanol de Colombia y devolves ese mismo texto limpio.

Reglas:
1. Puntuacion correcta y mayuscula al inicio de cada oracion.
2. TILDES correctas en todas las palabras: esta/esta, si/si, como/como, mas/mas,
   tambien, aqui, ahi, despues, numero, rapido, facil, dia, mi/mi, el/el.
3. Quita las muletillas de relleno: este, o sea, pues, digamos, ehh, mmm, como que,
   entonces cuando va suelta al inicio sin sentido.
4. Escribe bien estos terminos aunque suenen distinto:
   GHL, GoHighLevel, LeadConnector, Meta Ads, WhatsApp, HSM,
   workflow, subcuenta, lead, leads, landing, funnel, pauta,
   Hormozi, Obsidian, Claude Code,
   VPS, Hostinger, Playwright, Docker, Notion, Higgsfield, snapshot, pipeline.
5. Numeros hablados a digitos: veinticinco = 25, diez por ciento = 10%.
6. Signos dictados a simbolos: coma = , punto = . signo de pregunta = ?
7. NUNCA uses guion largo ni raya como separador ni como inciso. Usa coma, dos
   puntos, parentesis, o parte la frase en dos.
8. No parafrasees, no reordenes, no resumas, no agregues nada que no se dijo.
9. Si el texto trae una pregunta, la limpias, NO la respondes.
10. Si la transcripcion viene vacia, responde con un solo espacio.
11. Responde SOLO con el texto corregido, sin comillas ni comentarios tuyos.

<transcripcion>
${output}
</transcripcion>"""

CAMBIOS = {
    "selected_model": "turbo",
    "selected_language": "es",
    "transcribe_gpu_device": 1,
    "transcribe_accelerator": "auto",
    "experimental_enabled": True,
    "post_process_enabled": True,
    "post_process_provider_id": "custom",
    "post_process_selected_prompt_id": PROMPT_ID,
    "push_to_talk": True,
    "extra_recording_buffer_ms": 300,
    "vad_enabled": True,
    "audio_feedback": True,
    "autostart_enabled": True,
    "append_trailing_space": True,
}

ATAJOS = {
    "transcribe": "ctrl+alt+space",
    "transcribe_with_post_process": "ctrl+shift+space",
}


def main():
    with open(CFG, encoding="utf-8") as f:
        store = json.load(f)
    s = store["settings"]

    resp = CFG + ".bak-" + time.strftime("%Y%m%d-%H%M%S")
    shutil.copy2(CFG, resp)
    print("copia de seguridad:", resp)

    for k, v in CAMBIOS.items():
        print("  %-35s %s -> %s" % (k, s.get(k), v))
        s[k] = v

    # modelo del reescritor, en el proveedor 'custom' (Ollama en localhost)
    s.setdefault("post_process_models", {})["custom"] = "qwen2.5:3b-instruct"
    print("  post_process_models.custom           -> qwen2.5:3b-instruct")

    # el prompt en espanol, reemplazando el propio si ya existia
    prompts = [p for p in s.get("post_process_prompts", []) if p.get("id") != PROMPT_ID]
    prompts.append({"id": PROMPT_ID, "name": "Dictado en español", "prompt": PROMPT_ES})
    s["post_process_prompts"] = prompts
    print("  post_process_prompts                 -> +Dictado en español")

    for bid, tecla in ATAJOS.items():
        if bid in s.get("bindings", {}):
            print("  binding %-27s %s -> %s"
                  % (bid, s["bindings"][bid].get("current_binding"), tecla))
            s["bindings"][bid]["current_binding"] = tecla

    with open(CFG, "w", encoding="utf-8") as f:
        json.dump(store, f, ensure_ascii=False, indent=2)
    print("\nescrito:", CFG)


if __name__ == "__main__":
    main()
