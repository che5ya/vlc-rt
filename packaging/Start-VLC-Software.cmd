@echo off
setlocal EnableExtensions
cd /d "%~dp0"
if not exist "logs\software" mkdir "logs\software"
if not exist "data" mkdir "data"
if exist "logs\software\REPORT.txt" copy /y "logs\software\REPORT.txt" "logs\software\PREVIOUS-REPORT.txt" >nul
if exist "logs\software\vlc.log" del "logs\software\vlc.log"
>"logs\software\system.txt" echo VLC ARM32 test1 - software
>>"logs\software\system.txt" ver
>>"logs\software\system.txt" echo PROCESSOR_ARCHITECTURE=%PROCESSOR_ARCHITECTURE%
>>"logs\software\system.txt" reg query "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion" /v ProductName 2>&1
>>"logs\software\system.txt" reg query "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion" /v CurrentBuildNumber 2>&1
if exist "%SystemRoot%\System32\ucrtbase.dll" (>>"logs\software\system.txt" echo System UCRT present) else (>>"logs\software\system.txt" echo System UCRT not found)
echo Starting VLC. Close VLC after testing to finish the report.
echo If Windows displays an error dialog, keep its exact text.
"%~dp0vlc.exe" --config="%~dp0data\vlcrc" --no-one-instance --intf=qt --no-qt-privacy-ask --file-logging --logfile="%~dp0logs\software\vlc.log" --log-verbose=2 -vv --avcodec-hw=none --vout=wingdi %* >"logs\software\console.txt" 2>&1
set "VLC_EXIT=%ERRORLEVEL%"
>"logs\software\launcher.txt" echo VLC exit code: %VLC_EXIT%
>"logs\software\REPORT.txt" type "logs\software\system.txt"
>>"logs\software\REPORT.txt" type "logs\software\launcher.txt"
>>"logs\software\REPORT.txt" type "logs\software\console.txt"
if exist "logs\software\vlc.log" type "logs\software\vlc.log" >>"logs\software\REPORT.txt"
echo Report saved: logs\software\REPORT.txt
if not "%VLC_EXIT%"=="0" pause
exit /b %VLC_EXIT%
