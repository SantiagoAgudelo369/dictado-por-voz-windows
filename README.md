# Orión Dictado

Dictado por voz local para Windows. Hablas, sueltas el atajo y el texto aparece escrito en
cualquier programa. El reconocimiento corre en la tarjeta gráfica del computador, así que la
voz no sale de la máquina y no hay suscripción ni límite mensual.

Este repositorio guarda la **capa Orión**: los scripts de instalación y configuración, la
marca, el prompt en español y las pruebas de medición. El programa base es
[Handy](https://github.com/cjpais/Handy) (licencia MIT), compilado desde fuente con la marca
Orión. El código de Handy no se copia aquí.

*English: local voice dictation for Windows with Whisper Turbo on the GPU, built on Handy: setup scripts, a Spanish
prompt, branding and the measurements behind each choice. Your voice never leaves the machine.*

## Cómo funciona

| Pieza | Qué usa |
|---|---|
| Reconocimiento de voz | Whisper Turbo en la GPU (Vulkan) |
| Programa base | Handy 0.9.5, compilado desde fuente |
| Corrección de redacción | qwen2.5:3b en Ollama, local (hoy apagado, ver abajo) |
| Atajos | `ctrl+alt+space` dicta crudo, `ctrl+shift+space` dicta y corrige |

## Qué hay en este repositorio

- `configurar_handy.py`, `configurar-handy.ps1`, `configurar-handy.js`: dejan la
  configuración lista (modelo, GPU, atajos, diccionario, prompt).
- `marcar-orion.ps1`, `src/marcar-fuente-orion.js`: aplican la marca Orión al programa,
  al ejecutable y a la ventana.
- `sonidos-orion.ps1`: sonidos propios de inicio y fin de dictado.
- `prompt-dictado-es.txt`: el prompt en español con el vocabulario y las reglas de escritura.
- `reescribir.js`, `probar_reescritor.py`, `probar-circuito.py`, `medir-reescritor.js`:
  el corrector local y sus pruebas.
- `qwen-cpu.Modelfile`: variante del modelo para correr en el procesador.
- `microfono.ps1`: deja el micrófono siempre listo (Handy corta la primera palabra sin esto).
- `sostener-ollama.vbs`, `sostener-ollama.xml`, `orion-dictado-admin.xml`: arranque y
  permisos. Hoy están retirados a propósito.
- `marca/`: el ícono y la maqueta del aviso en pantalla.

## Dos cosas medidas que vale la pena saber

**Parakeet V3 no sirve para español.** Viene marcado como recomendado y lista el español
entre sus idiomas, pero se pasa al inglés a mitad de frase y se come audio. Con 34 segundos
de voz real: Parakeet escribió 22 palabras con errores de sentido, Whisper Turbo escribió 62
correctas. No tiene arreglo por configuración, su ficha declara que no acepta selección de
idioma, así que quedó retirado.

**El corrector con modelo local quedó apagado.** Aportaba dos palabras por dictado a cambio
de 10 segundos de espera y 2 GB de memoria de video que le hacían falta a Whisper. En 4 GB
no cierra: el modelo de 3B corre en 1,6 segundos pero deja a Whisper sin memoria, el de 1.5B
cabe pero desobedece el prompt, y en el procesador el de 3B tarda entre 7 y 14 segundos.
Whisper Turbo ya puntúa y acentúa bien solo.

## Requisitos

- Windows con GPU compatible con Vulkan (probado en una GTX 1650 de 4 GB).
- [Handy](https://github.com/cjpais/Handy) compilado desde fuente, o su instalador oficial.
- Ollama, solo si se quiere el corrector local.

## Instalación y uso

1. Instalar [Handy](https://github.com/cjpais/Handy), abrirlo una vez y cerrarlo.
2. Con Handy cerrado, dejar la configuración en español con Whisper Turbo en la GPU. El script guarda una copia del
   archivo de configuración antes de tocarlo y se puede correr las veces que haga falta:

   ```powershell
   git clone https://github.com/SantiagoAgudelo369/dictado-por-voz-windows
   cd dictado-por-voz-windows
   python configurar_handy.py
   ```

3. Abrir Handy, mantener `ctrl+alt+space` mientras se habla y soltarlo: el texto aparece en el programa que esté al
   frente. `ctrl+shift+space` pasa además por el corrector local, que pide Ollama con `qwen2.5:3b-instruct`.

La marca Orión es opcional: `src/marcar-fuente-orion.js` la aplica al código de Handy antes de compilarlo con
`compilar.bat`, y en una instalación ya hecha `marcar-orion.ps1` cambia los íconos y `sonidos-orion.ps1` los sonidos.

## Licencia

Los scripts y la marca Orión de este repositorio van con licencia MIT (archivo LICENSE). Handy es de sus
autores, también bajo licencia MIT.
