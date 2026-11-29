@echo off
REM Compila Orion Dictado con Ninja en vez de MSBuild.
REM El generador "Visual Studio 17 2022" falla al probar el compilador
REM (MSB1009: no encuentra el cmTC_*.vcxproj que el mismo acaba de generar).
REM Ninja no pasa por MSBuild, y ademas compila mas rapido.

call "C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools\VC\Auxiliary\Build\vcvars64.bat"
if errorlevel 1 exit /b 1

REM transcribe-cpp-sys arma su build en %LOCALAPPDATA%\tcs. Como esto corre
REM dentro del contenedor MSIX de la app Claude, esa ruta se redirige a
REM ...\Packages\Claude_*\LocalCache\Local\tcs, y los subprocesos de cmake y
REM ninja ya no encuentran lo que el mismo cmake acaba de escribir: el sintoma
REM fue "no existe cmTC_*.vcxproj" con MSBuild y "no existe build.ninja" con
REM Ninja. Sacando LOCALAPPDATA a D: el build queda fuera de la redireccion.
set "LOCALAPPDATA=D:\dictado-local\appdata"
if not exist "%LOCALAPPDATA%" mkdir "%LOCALAPPDATA%"

set "CMAKE_GENERATOR=Ninja"
set "PATH=%USERPROFILE%\.cargo\bin;C:\Program Files\CMake\bin;%USERPROFILE%\.bun\bin;C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools\Common7\IDE\CommonExtensions\Microsoft\CMake\Ninja;%PATH%"

echo === entorno ===
where cl
where ninja
where cmake
where cargo
echo === compilando ===

cd /d D:\dictado-local\src\Handy
call "%USERPROFILE%\.bun\bin\bunx.exe" tauri build --no-bundle
exit /b %ERRORLEVEL%
