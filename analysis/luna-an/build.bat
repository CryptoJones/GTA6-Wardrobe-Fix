@echo off
rem Rebuild VODKA with the two new info! logs (security_info_async URL,
rem resolvable hostname). taskkill first so the link step can replace the exe.
set OUT=C:\Users\akclark\build.out
set REPO=C:\Users\akclark\source\repos\git.vodka.build
taskkill /F /IM vodka.exe /T > %OUT% 2>&1
cd /d %REPO%
C:\Users\akclark\.cargo\bin\cargo.exe build --release >> %OUT% 2>&1
echo CARGO_RC=%ERRORLEVEL% >> %OUT%
rem Even when the link step fails to replace target\release\vodka.exe (locked),
rem deps\vodka.exe is complete - so copy it over unconditionally.
copy /Y %REPO%\target\release\deps\vodka.exe %REPO%\target\release\vodka.exe >> %OUT% 2>&1
echo COPY_RC=%ERRORLEVEL% >> %OUT%
dir %REPO%\target\release\vodka.exe >> %OUT% 2>&1