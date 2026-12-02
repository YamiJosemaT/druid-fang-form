@echo off
rem Enlaza el addon del proyecto con la carpeta AddOns de WoW Forever.
rem Basta con ejecutarlo una vez (doble clic); despues, /reload en el juego.
cd /d "%~dp0"
py herramientas\enlazar_addon.py %*
echo.
pause
