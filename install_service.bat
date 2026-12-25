@echo off
REM ============================================================
REM  Anushka Stock & Dispatch Tracker - install as Windows SERVICE
REM  Isse black window ki zaroorat nahi padegi - server background
REM  me chalega aur PC restart hone pe bhi khud start ho jayega.
REM
REM  REQUIREMENT: nssm.exe is folder me hona chahiye
REM  (download: https://nssm.cc/download -> zip extract karo ->
REM   win64 folder wali nssm.exe ko copy karke is folder me daal do)
REM
REM  IMPORTANT: Is file ko Right-Click > "Run as administrator" se chalao.
REM ============================================================

REM --- Yahan wahi 5 settings daalo jo start.bat me daali thi ---
set DATABASE_URL=postgres://postgres:YOUR_DB_PASSWORD@localhost:5432/anushka_tracker
set PGSSLMODE=disable
set TRACKER_USER=anushka
set TRACKER_PASS=change_this_password
set PORT=8080

set SERVICE_NAME=AnushkaTracker
set NSSM_EXE=%~dp0nssm.exe

if not exist "%NSSM_EXE%" (
  echo.
  echo [ERROR] nssm.exe nahi mila is folder me.
  echo https://nssm.cc/download se nssm-2.24.zip download karo,
  echo extract karke win64 folder ki nssm.exe is folder me copy karo,
  echo phir ye install_service.bat dobara chalao.
  echo.
  pause
  exit /b 1
)

for /f "delims=" %%N in ('where node 2^>nul') do set NODE_EXE=%%N
if "%NODE_EXE%"=="" (
  echo [ERROR] Node.exe nahi mila. Node.js installed hai ya nahi check karo.
  pause
  exit /b 1
)

echo.
echo Installing Windows service "%SERVICE_NAME%" ...
"%NSSM_EXE%" install %SERVICE_NAME% "%NODE_EXE%" "server.js"
"%NSSM_EXE%" set %SERVICE_NAME% AppDirectory "%~dp0"
"%NSSM_EXE%" set %SERVICE_NAME% AppEnvironmentExtra DATABASE_URL=%DATABASE_URL% PGSSLMODE=%PGSSLMODE% TRACKER_USER=%TRACKER_USER% TRACKER_PASS=%TRACKER_PASS% PORT=%PORT%
"%NSSM_EXE%" set %SERVICE_NAME% Start SERVICE_AUTO_START
"%NSSM_EXE%" set %SERVICE_NAME% AppStdout "%~dp0service_log.txt"
"%NSSM_EXE%" set %SERVICE_NAME% AppStderr "%~dp0service_log.txt"
"%NSSM_EXE%" set %SERVICE_NAME% AppExit Default Restart
"%NSSM_EXE%" set %SERVICE_NAME% AppRestartDelay 3000

echo.
echo Starting service...
"%NSSM_EXE%" start %SERVICE_NAME%

echo.
echo ============================================================
echo  DONE! Service "%SERVICE_NAME%" install aur start ho gaya.
echo  - Ab koi black window khula rakhne ki zaroorat nahi.
echo  - PC restart hone pe bhi server khud start ho jayega.
echo  - Check karne ke liye: Windows "Services" app me
echo    "%SERVICE_NAME%" dhoondo - status "Running" dikhna chahiye.
echo  - Logs is folder me "service_log.txt" file me milenge.
echo ============================================================
pause
