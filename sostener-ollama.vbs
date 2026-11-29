' Mantiene vivo el reescritor local, sin ventanas y sin encuestas.
'
' Como funciona: lanza Ollama y se queda BLOQUEADO esperando a que termine.
' Mientras Ollama vive, este script duerme sin gastar nada. En el instante en
' que Ollama muere, la espera devuelve el control y lo vuelve a lanzar.
' No hay revisiones cada N minutos: la reaccion es inmediata.
'
' Por que no se delego el reinicio a Windows: el ajuste RestartOnFailure de
' las tareas programadas solo actua cuando la tarea NO LOGRA ARRANCAR. Se
' probo el 21-ago: el script salio con codigo 1, la tarea registro
' "Ultimo resultado: 1" y Windows nunca la reinicio. Por eso el bucle vive aca.

Set sh = CreateObject("WScript.Shell")
exe = sh.ExpandEnvironmentStrings("%LOCALAPPDATA%") & "\Programs\Ollama\ollama app.exe"

' El reescritor va al PROCESADOR, no a la tarjeta. La GTX 1650 tiene 4 GB y el
' modelo se come 2: con el cargado, Whisper pasaba de 1,8 s a 34 s por dictado.
' Medido el 23-ago. En CPU el reescritor tarda ~7 s, y el total cae de 35 s a 9.
'
' Va aca adentro a proposito. Como variable de usuario NO sirve: este sostenedor
' arranca al iniciar sesion y le pasa a Ollama el entorno que tenia en ese
' momento, asi que una variable creada despues nunca le llega.
' El modelo se queda cargado 4 horas para no pagar los 10 a 20 segundos de
' carga en cada dictado.
'
' Ojo si algun dia vuelve la lentitud: revisar que NO haya varios
' llama-server.exe vivos. Cada uno carga su propia copia de 2 GB y entre dos
' o tres llenan la tarjeta, dejando a Whisper sin espacio (el 23-ago habia
' TRES y la transcripcion paso de 1,8 s a 34 s). Se limpian con:
'   Get-Process llama-server | Stop-Process -Force
sh.Environment("PROCESS")("OLLAMA_KEEP_ALIVE") = "4h"
registro = "D:\dictado-local\sostenedor.log"
Set fso = CreateObject("Scripting.FileSystemObject")

Sub Anotar(txt)
    On Error Resume Next
    Set f = fso.OpenTextFile(registro, 8, True)
    f.WriteLine Now & "  " & txt
    f.Close
    On Error Goto 0
End Sub

If Not fso.FileExists(exe) Then
    Anotar "NO existe " & exe & " · me detengo"
    WScript.Quit 1
End If

Anotar "sostenedor arriba"

Do
    ' 0 = sin ventana, True = esperar hasta que el proceso termine
    sh.Run """" & exe & """", 0, True
    Anotar "el reescritor se cayo, relanzando"
    WScript.Sleep 5000
Loop
