@echo off
rem VIctory Bogdy V2.4: double-click start of the ZIP without the launcher (JOACA.cmd / JUGAR.cmd / PLAY.cmd /
rem PREGATESTE.cmd / PREPARAR.cmd call this). %1 = ro | es | en, %2 = play | prepare.
setlocal EnableExtensions DisableDelayedExpansion
set "LANG_=%~1"
set "MODE_=%~2"
if /i not "%LANG_%"=="en" if /i not "%LANG_%"=="ro" set "LANG_=es"
if "%MODE_%"=="" set "MODE_=play"
set "ROOT=%~dp0.."
for %%I in ("%ROOT%") do set "ROOT=%%~fI"
set "FOLDER_FILE=%ROOT%\game-folder.txt"
set "PWSH_BIN=pwsh.exe"
set "CODE=0"

if not exist "%ROOT%\victory-amd.exe" goto no_exe
if not exist "%ROOT%\D3D12\D3D12Core.dll" goto no_dlls
if not exist "%ROOT%\fsr\amd_fidelityfx_loader_dx12.dll" goto no_dlls

rem Quick check for Romanian translation module (warn only, do not block)
if "%LANG_%"=="ro" if not exist "%ROOT%\winmm.dll" (
    echo.
    echo [ATENTIE] Lipseste winmm.dll langa victory-amd.exe.
    echo Daca l-a sters Windows Defender, adauga folderul la Excepții sau ruleaza GTA6-RO-Setup.exe.
    echo.
)

where pwsh.exe >nul 2>nul
if not errorlevel 1 goto pwsh_ok
if exist "%ProgramFiles%\PowerShell\7\pwsh.exe" (
    set "PWSH_BIN=%ProgramFiles%\PowerShell\7\pwsh.exe"
    goto pwsh_ok
)

where winget.exe >nul 2>nul
if errorlevel 1 goto no_pwsh
echo.
if "%LANG_%"=="ro" echo Este necesar PowerShell 7 (pwsh) pentru pornirea jocului.
if "%LANG_%"=="es" echo Hace falta PowerShell 7 (pwsh) para iniciar el juego.
if "%LANG_%"=="en" echo PowerShell 7 (pwsh) is required to start the game.
choice /C DN /N /M "Vrei sa il instalam automat acum via winget? [D=Da / N=Nu]: "
if errorlevel 2 goto no_pwsh
winget install --id Microsoft.PowerShell --accept-source-agreements --accept-package-agreements
if exist "%ProgramFiles%\PowerShell\7\pwsh.exe" (
    set "PWSH_BIN=%ProgramFiles%\PowerShell\7\pwsh.exe"
    goto pwsh_ok
)
where pwsh.exe >nul 2>nul
if errorlevel 1 goto no_pwsh
:pwsh_ok

reg query "HKLM\SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\X64" /v Installed >nul 2>nul
if not errorlevel 1 goto vc_ok
reg query "HKLM\SOFTWARE\WOW6432Node\Microsoft\VisualStudio\14.0\VC\Runtimes\X64" /v Installed >nul 2>nul
if not errorlevel 1 goto vc_ok

where winget.exe >nul 2>nul
if errorlevel 1 goto no_vc
echo.
if "%LANG_%"=="ro" echo Este necesar Microsoft Visual C++ Redistributable x64.
if "%LANG_%"=="es" echo Hace falta Microsoft Visual C++ Redistributable x64.
if "%LANG_%"=="en" echo Microsoft Visual C++ Redistributable x64 is required.
choice /C DN /N /M "Instalam automat VC++ x64 acum via winget? [D=Da / N=Nu]: "
if errorlevel 2 goto no_vc
winget install --id Microsoft.VCRedist.2015+.x64 --accept-source-agreements --accept-package-agreements
reg query "HKLM\SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\X64" /v Installed >nul 2>nul
if not errorlevel 1 goto vc_ok
reg query "HKLM\SOFTWARE\WOW6432Node\Microsoft\VisualStudio\14.0\VC\Runtimes\X64" /v Installed >nul 2>nul
if errorlevel 1 goto no_vc
:vc_ok

rem Play and prepare share the same switches and game folder resolution.
set "VICTORY_LAUNCHER_SWITCHES=REVERB_BYPASS=1"

set "GAMEDIR="
set "ASKED=0"
if exist "%FOLDER_FILE%" set /p GAMEDIR=<"%FOLDER_FILE%"
if defined GAMEDIR if exist "%GAMEDIR%\game_scarlett_master.exe" goto folder_ready

rem Auto-detect game_scarlett_master.exe first, then fall back to modern Windows File Picker
echo.
if "%LANG_%"=="ro" echo Se cauta automat folderul jocului (game_scarlett_master.exe)...
if "%LANG_%"=="es" echo Buscando automaticamente game_scarlett_master.exe...
if "%LANG_%"=="en" echo Scanning drives for game_scarlett_master.exe...

for /f "usebackq delims=" %%G in (`powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -Command "$found = $null; $skip = @('windows','programdata','appdata','$recycle.bin','system volume information','winsxs','program files','program files (x86)','recovery'); function Find-Game([string]$dir,[int]$d){ if($d -gt 3 -or $script:found){ return }; $exe = Join-Path $dir 'game_scarlett_master.exe'; if([System.IO.File]::Exists($exe)){ $script:found = $dir; return }; $subs = @(); try { $subs = [System.IO.Directory]::GetDirectories($dir) } catch {}; foreach($sub in $subs){ $n = [System.IO.Path]::GetFileName($sub).ToLowerInvariant(); if($skip -contains $n){ continue }; Find-Game $sub ($d+1) } }; foreach($dr in [System.IO.DriveInfo]::GetDrives()){ if($dr.IsReady -and $dr.DriveType -eq 'Fixed'){ foreach($root in @((Join-Path $dr.Name 'Games'), (Join-Path $dr.Name 'Jocuri'), $dr.Name)){ if([System.IO.Directory]::Exists($root)){ Find-Game $root 0; if($found){ break } } } }; if($found){ break } }; if(-not $found){ Add-Type -AssemblyName System.Windows.Forms; $dlg = New-Object System.Windows.Forms.OpenFileDialog; $dlg.Title = 'Selecteaza game_scarlett_master.exe din folderul GTA VI'; $dlg.Filter = 'GTA VI (game_scarlett_master.exe)|game_scarlett_master.exe|Executabile (*.exe)|*.exe'; if($dlg.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK){ $found = Split-Path -Parent $dlg.FileName } }; if($found){ Write-Output $found }"`) do set "GAMEDIR=%%G"

if defined GAMEDIR if exist "%GAMEDIR%\game_scarlett_master.exe" goto save

:ask
echo.
if "%LANG_%"=="es" echo Carpeta del juego: escribe o arrastra aqui la carpeta que contiene game_scarlett_master.exe y pulsa Enter.
if "%LANG_%"=="en" echo Game folder: type or drag here the folder that contains game_scarlett_master.exe and press Enter.
if "%LANG_%"=="ro" echo Folderul jocului: scrie sau trage aici folderul care contine game_scarlett_master.exe si apasa Enter.
set "GAMEDIR="
set /p GAMEDIR=^>
set /a ASKED+=1
if not defined GAMEDIR if %ASKED% GEQ 3 goto no_folder
if not defined GAMEDIR goto ask
set "GAMEDIR=%GAMEDIR:"=%"
if "%GAMEDIR:~-1%"=="\" set "GAMEDIR=%GAMEDIR:~0,-1%"
if exist "%GAMEDIR%\game_scarlett_master.exe" goto save
if "%LANG_%"=="es" echo No se encuentra game_scarlett_master.exe en "%GAMEDIR%".
if "%LANG_%"=="en" echo game_scarlett_master.exe is not in "%GAMEDIR%".
if "%LANG_%"=="ro" echo Nu am gasit game_scarlett_master.exe in "%GAMEDIR%".
goto ask

:save
<nul set /p "=%GAMEDIR%" > "%FOLDER_FILE%"
if "%LANG_%"=="es" echo Guardado en game-folder.txt: "%GAMEDIR%"
if "%LANG_%"=="en" echo Saved in game-folder.txt: "%GAMEDIR%"
if "%LANG_%"=="ro" echo Folder detectat si salvat in game-folder.txt: "%GAMEDIR%"

:folder_ready
if /i "%MODE_%"=="prepare" goto prepare

:play
"%PWSH_BIN%" -NoProfile -ExecutionPolicy Bypass -File "%ROOT%\scripts\PLAY_AMD.ps1" -GameDirectory "%GAMEDIR%"
set "CODE=%ERRORLEVEL%"
if "%CODE%"=="0" goto end
echo.
if "%LANG_%"=="es" echo El juego termino con el codigo %CODE%. Los registros estan en %LOCALAPPDATA%\VIctoryBogdy\amd-preload-v1\logs
if "%LANG_%"=="en" echo The game ended with code %CODE%. The logs are in %LOCALAPPDATA%\VIctoryBogdy\amd-preload-v1\logs
if "%LANG_%"=="ro" echo Jocul s-a inchis cu codul %CODE%. Log-urile sunt in %LOCALAPPDATA%\VIctoryBogdy\amd-preload-v1\logs
pause
goto end

:prepare
set "GAMEDIR="
if exist "%FOLDER_FILE%" set /p GAMEDIR=<"%FOLDER_FILE%"
if defined GAMEDIR set "VICTORY_GAME_DIR=%GAMEDIR%"
"%PWSH_BIN%" -NoProfile -ExecutionPolicy Bypass -File "%ROOT%\scripts\PREPARE_AMD.ps1"
set "CODE=%ERRORLEVEL%"
pause
goto end

:no_folder
if "%LANG_%"=="es" echo No se indico la carpeta del juego.
if "%LANG_%"=="en" echo No game folder was given.
if "%LANG_%"=="ro" echo Nu a fost indicat folderul jocului.
set "CODE=1"
pause
goto end

:no_exe
if "%LANG_%"=="es" echo No se encuentra victory-amd.exe junto a esta carpeta. Descomprime el ZIP completo.
if "%LANG_%"=="en" echo victory-amd.exe was not found. Extract the whole ZIP.
if "%LANG_%"=="ro" echo Nu s-a gasit victory-amd.exe langa acest fisier. Dezarhiveaza tot ZIP-ul complet.
set "CODE=1"
pause
goto end

:no_dlls
if "%LANG_%"=="es" echo Faltan D3D12\D3D12Core.dll o fsr\*.dll. Descomprime el ZIP completo, con sus carpetas.
if "%LANG_%"=="en" echo D3D12\D3D12Core.dll or fsr\*.dll is missing. Extract the whole ZIP with its folders.
if "%LANG_%"=="ro" echo Lipsesc D3D12\D3D12Core.dll sau fsr\*.dll. Dezarhiveaza tot ZIP-ul cu toate folderele lui.
set "CODE=1"
pause
goto end

:no_pwsh
if "%LANG_%"=="es" echo Hace falta PowerShell 7 (pwsh). Instalalo con: winget install --id Microsoft.PowerShell
if "%LANG_%"=="es" echo o desde https://aka.ms/powershell-release?tag=stable y vuelve a abrir este archivo.
if "%LANG_%"=="en" echo PowerShell 7 (pwsh) is required. Install it with: winget install --id Microsoft.PowerShell
if "%LANG_%"=="en" echo or from https://aka.ms/powershell-release?tag=stable and open this file again.
if "%LANG_%"=="ro" echo Este necesar PowerShell 7 (pwsh). Instaleaza-l cu: winget install --id Microsoft.PowerShell
if "%LANG_%"=="ro" echo sau de pe https://aka.ms/powershell-release?tag=stable apoi redeschide JOACA.cmd.
set "CODE=1"
pause
goto end

:no_vc
if "%LANG_%"=="es" echo Hace falta Microsoft Visual C++ Redistributable x64. Instalalo con: winget install --id Microsoft.VCRedist.2015+.x64
if "%LANG_%"=="es" echo o desde https://aka.ms/vs/17/release/vc_redist.x64.exe y vuelve a abrir este archivo.
if "%LANG_%"=="en" echo Microsoft Visual C++ Redistributable x64 is required. Install it with: winget install --id Microsoft.VCRedist.2015+.x64
if "%LANG_%"=="en" echo or from https://aka.ms/vs/17/release/vc_redist.x64.exe and open this file again.
if "%LANG_%"=="ro" echo Este necesar Microsoft Visual C++ Redistributable x64. Instaleaza-l cu: winget install --id Microsoft.VCRedist.2015+.x64
if "%LANG_%"=="ro" echo sau de pe https://aka.ms/vs/17/release/vc_redist.x64.exe apoi redeschide JOACA.cmd.
set "CODE=1"
pause
goto end

:end
endlocal & exit /b %CODE%
