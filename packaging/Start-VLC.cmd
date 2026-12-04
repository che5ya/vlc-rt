@echo off
setlocal EnableExtensions
cd /d "%~dp0"
if not exist "logs\standard" mkdir "logs\standard"
if not exist "data" mkdir "data"
if exist "logs\standard\REPORT.txt" copy /y "logs\standard\REPORT.txt" "logs\standard\PREVIOUS-REPORT.txt" >nul
if exist "logs\standard\vlc.log" del "logs\standard\vlc.log"
>"logs\standard\system.txt" echo VLC ARM32 test1 - standard
>>"logs\standard\system.txt" ver
>>"logs\standard\system.txt" echo PROCESSOR_ARCHITECTURE=%PROCESSOR_ARCHITECTURE%
>>"logs\standard\system.txt" reg query "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion" /v ProductName 2>&1
>>"logs\standard\system.txt" reg query "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion" /v CurrentBuildNumber 2>&1
if exist "%SystemRoot%\System32\ucrtbase.dll" (>>"logs\standard\system.txt" echo System UCRT present) else (>>"logs\standard\system.txt" echo System UCRT not found)
echo Starting VLC. Close VLC after testing to finish the report.
echo If Windows displays an error dialog, keep its exact text.
"%~dp0vlc.exe" --config="%~dp0data\vlcrc" --no-one-instance --intf=qt --no-qt-privacy-ask --file-logging --logfile="%~dp0logs\standard\vlc.log" --log-verbose=2 -vv  %* >"logs\standard\console.txt" 2>&1
set "VLC_EXIT=%ERRORLEVEL%"
>"logs\standard\launcher.txt" echo VLC exit code: %VLC_EXIT%
>"logs\standard\REPORT.txt" type "logs\standard\system.txt"
>>"logs\standard\REPORT.txt" type "logs\standard\launcher.txt"
>>"logs\standard\REPORT.txt" type "logs\standard\console.txt"
if exist "logs\standard\vlc.log" type "logs\standard\vlc.log" >>"logs\standard\REPORT.txt"
echo Report saved: logs\standard\REPORT.txt
if not "%VLC_EXIT%"=="0" pause
exit /b %VLC_EXIT%
