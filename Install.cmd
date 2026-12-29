@echo off
rem Adds a "Stay Awake" shortcut to the Start menu, pointing at this folder.
rem Run it again if you move the folder.
setlocal
set "SA_DIR=%~dp0"

if not exist "%SA_DIR%StayAwake.ps1" (
  echo StayAwake.ps1 was not found next to this file.
  echo Extract the whole ZIP to a permanent folder first, then run Install.cmd from there.
  echo.
  pause
  exit /b 1
)

powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; $q=[char]34; $dir=$env:SA_DIR.TrimEnd('\'); $menu=[Environment]::GetFolderPath('Programs'); $link=(New-Object -ComObject WScript.Shell).CreateShortcut((Join-Path $menu 'Stay Awake.lnk')); $link.TargetPath=$env:SystemRoot+'\System32\conhost.exe'; $link.Arguments='--headless powershell.exe -NoProfile -ExecutionPolicy Bypass -File '+$q+$dir+'\StayAwake.ps1'+$q; $link.WorkingDirectory=$dir; $link.IconLocation=$dir+'\StayAwake.ico,0'; $link.Save()"
if errorlevel 1 (
  echo.
  echo The shortcut could not be created. See the message above.
  pause
  exit /b 1
)

echo Done. Open "Stay Awake" from the Start menu.
echo Keep this folder where it is: the shortcut points to it.
echo.
pause
