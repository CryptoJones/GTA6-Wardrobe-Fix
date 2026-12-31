#!/bin/bash
# p36: (A) can the launcher auto-start? (B) does the bat's env reach vodka? (C) run it
#        in Console session 1 via schtasks so the swap chain can be made.
U=/mnt/c/Users/akclark
REPO=/mnt/c/Users/akclark/source/repos/git.vodka.build

echo "=== A launcher CLI ==="
cmd.exe /c "$U\\source\\repos\\git.vodka.build\\target\\release\\vodka-launcher.exe --help" 2>&1 | tr -d '\r' | head -25

echo
echo "=== B does the bat env reach vodka? (dry check via cmd set) ==="
cmd.exe /c 'set LARP_DATA_DIR=C:\Users\akclark\AppData\Roaming\app.skuza.vodka\data&& C:\Users\akclark\source\repos\git.vodka.build\target\release\vodka.exe config' 2>&1 | tr -d '\r' | grep -a 'dir'

echo
echo "=== C kill any old run, then schedule the bat in Console session ==="
cmd.exe /c 'taskkill /F /IM vodka.exe /T' 2>&1 | tr -d '\r' | head -3
cmd.exe /c 'schtasks /delete /tn VodkaHeadless /f' 2>&1 | tr -d '\r' | head -2
cmd.exe /c 'schtasks /create /tn VodkaHeadless /tr "C:\Users\akclark\vodka-headless.bat" /sc ONCE /st 23:59 /f' 2>&1 | tr -d '\r' | head -3
cmd.exe /c 'schtasks /run /tn VodkaHeadless' 2>&1 | tr -d '\r' | head -3
sleep 30
echo "--- after 30s ---"
cmd.exe /c 'tasklist /FO CSV /NH' 2>&1 | tr -d '\r' | grep -ai 'vodka' | head
ls -la "$U/p36-run.log" 2>&1 | head -2
echo END