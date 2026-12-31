@echo off
rem Runs GTA 6 under VODKA with the network patch active, pointed at CJ's real
rem save tree. Launched from a Console-session scheduled task so the swap chain
rem can be made (session 0 has no desktop, so presentation fails there).
set LARP_GAME_DIR=C:\gta6-staging\Game
set LARP_DATA_DIR=C:\Users\akclark\AppData\Roaming\app.skuza.vodka\data
set LARP_CACHE_DIR=C:\Users\akclark\AppData\Roaming\app.skuza.vodka\cache
set LARP_LOG=info
set LARP_LOG_FILE=C:\Users\akclark\p44-run.log
set LARP_NO_COLOR=1
set LARP_ULTRAWIDE=0
set LARP_RAIN_FIX=1
set LARP_HIDE_PIPELINE_BANNER=1
cd /d C:\Users\akclark\source\repos\git.vodka.build\target\release
vodka.exe run "C:\gta6-staging\Game\game_scarlett_master.exe" --console series-s --execute