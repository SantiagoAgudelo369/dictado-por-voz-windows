# -*- coding: utf-8 -*-
"""Mide el reescritor local: manda texto crudo de dictado a Ollama y cronometra.

Uso:  python probar_reescritor.py [modelo]
"""
import json
import sys
import time
import urllib.request

MODELO = sys.argv[1] if len(sys.argv) > 1 else "qwen2.5:3b-instruct"
URL = "http://127.0.0.1:11434/v1/chat/completions"

PROMPT = """Sos un corrector de dictado por voz. Recibis la transcripcion cruda de
alguien hablando en espanol de Colombia y devolves ese mismo texto limpio.

Reglas:
1. Puntuacion y mayusculas correctas. Tildes correctas.
2. Quita las muletillas de relleno: este, o sea, pues, digamos, ehh, mmm, como que.
3. Corrige estos terminos si aparecen mal escritos:
   GHL, GoHighLevel, LeadConnector, Meta Ads, WhatsApp, HSM,
   workflow, subcuenta, lead, leads, landing, funnel,
   pauta, Hormozi, Obsidian, Claude Code, VPS.
4. Numeros hablados a digitos: veinticinco = 25, diez por ciento = 10%.
5. Signos dictados a simbolos: coma = , punto = . signo de pregunta = ?
6. NUNCA uses guion largo ni raya como separador. Usa coma, dos puntos o punto.
7. No parafrasees, no reordenes, no resumas, no agregues nada.
8. Si el texto trae una pregunta, la limpias, no la respondes.
9. Responde SOLO con el texto corregido, sin comillas ni comentarios.

<transcripcion>
{texto}
</transcripcion>"""

CRUDO = ("Ok, entonces ese agente consulta los datos de la persona en centrales de "
         "riesgo para dedicar si esta reportado o no Si, claro que si, el sistema esta "
         "parametrizado para que consulte las centrales de riesgo luego de que se hace "
         "pues como todo el filtro Y a partir de ahi, lo agendan con algun comercial "
         "que lo cierra o como funciona el proceso de ventas? Bueno, eso lo estamos "
         "perfeccionando por el momento, digamos que la idea es que el cliente termine "
         "el proceso con el formulario, un formulario grandote como el de cualquier banco")


def pedir(texto):
    cuerpo = json.dumps({
        "model": MODELO,
        "messages": [{"role": "user", "content": PROMPT.format(texto=texto)}],
        "temperature": 0.1,
        "stream": False,
    }).encode("utf-8")
    req = urllib.request.Request(URL, data=cuerpo,
                                 headers={"Content-Type": "application/json"})
    t0 = time.time()
    with urllib.request.urlopen(req, timeout=180) as r:
        data = json.loads(r.read().decode("utf-8"))
    ms = int((time.time() - t0) * 1000)
    return data["choices"][0]["message"]["content"].strip(), ms, data.get("usage", {})


print("modelo:", MODELO)
print("--- calentando (primera carga a VRAM) ---")
_, ms_frio, _ = pedir("Hola, esto es una prueba corta.")
print("frio_ms:", ms_frio)

print("\n--- texto largo (60 s de dictado) ---")
salida, ms, uso = pedir(CRUDO)
print("largo_ms:", ms, "| tokens:", uso.get("completion_tokens", "?"))
print(salida)

corto = "bueno entonces este eh necesito que le mandes a carlos el reporte de los leads de esta semana y que revise el workflow de la subcuenta nueva porque digamos que no esta disparando el hsm"
print("\n--- dictado corto tipico ---")
salida2, ms2, uso2 = pedir(corto)
print("corto_ms:", ms2, "| tokens:", uso2.get("completion_tokens", "?"))
print(salida2)
