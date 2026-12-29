@echo off

set "FASTFETCH_EAGLE_ROOT=%USERPROFILE%\Documents\fastfetch-eagle"
set "FASTFETCH_EAGLE_CONFIG=%FASTFETCH_EAGLE_ROOT%\config.jsonc"

where fastfetch >nul 2>&1
if errorlevel 1 goto skip_fastfetch

if exist "%FASTFETCH_EAGLE_CONFIG%" (
    fastfetch --config "%FASTFETCH_EAGLE_CONFIG%"
)

:skip_fastfetch