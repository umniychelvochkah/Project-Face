@echo off
setlocal EnableExtensions DisableDelayedExpansion
rem Portable NSIS 3.13: https://downloads.sourceforge.net/project/nsis/NSIS%%203/3.13/nsis-3.13.zip
rem Archive SHA256 ba63dffc4410ee89193e1cb5a41989991bd77c61068da17e3156d136b7b0b3d8
set "NSISDIR=%~dp0vendor\nsis-3.13"
set "compiler=%NSISDIR%\Bin\makensis.exe"
if not exist "%compiler%" (
  echo ERROR: Missing portable NSIS compiler: "%compiler%" 1>&2
  exit /b 1
)
for %%F in ("Project Face 0.4.3.exe" "icon.ico" "PHOTO_CREDITS.txt" "THIRD_PARTY.txt") do (
  if not exist "%~dp0..\%%~F" (
    echo ERROR: Missing required input: "%~dp0..\%%~F" 1>&2
    exit /b 1
  )
  for %%I in ("%~dp0..\%%~F") do if %%~zI EQU 0 (
    echo ERROR: Empty input: "%%~fI" 1>&2
    exit /b 1
  )
)
set "TEMP=%~dp0"
set "TMP=%TEMP%"
"%compiler%" /NOCONFIG /INPUTCHARSET UTF8 /WX /V3 "%~dp0setup.nsi"
if errorlevel 1 exit /b 1
echo Created "%~dp0..\Project Face Setup 0.4.3 RU-EN.exe"
