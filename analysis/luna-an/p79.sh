#!/bin/bash
clean() { tr -cd '\11\12\15\40-\176'; }
L=/mnt/c/Users/akclark/p50-run.log
echo "=== log size / mtime ==="
ls -l $L 2>&1
echo "=== last 40 lines ==="
tail -40 $L 2>/dev/null | clean
echo
echo "=== ERROR / WARN / panic lines in last 3 MB ==="
tail -c 3000000 $L 2>/dev/null | grep -aiE 'error|panic|fatal|abort|unhandled|fail' | sort | uniq -c | sort -rn | head -30
echo
echo "=== crashes.log (new, last 30) ==="
tail -30 '/mnt/c/Users/akclark/AppData/Roaming/app.skuza.vodka/data/7952987A/crashes.log' 2>&1 | clean
