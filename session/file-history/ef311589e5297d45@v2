#!/bin/bash
clean() { tr -cd '\11\12\15\40-\176'; }
R=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release
echo "=== vodka run --help ==="
cd "$R" && ./vodka.exe run --help 2>&1 | clean | head -40
echo
echo "=== log size / mtime ==="
ls -l --time-style=full-iso /mnt/c/Users/akclark/p50-run.log 2>&1 | clean
echo
echo "=== last 60 non-hint non-gpu lines ==="
tail -4000 /mnt/c/Users/akclark/p50-run.log 2>/dev/null | grep -av 'connectivity hint' | grep -av 'larp_gpu::' | tail -60 | clean
echo
echo "=== any line mentioning action/input/prompt/focus/activate (last 4000) ==="
tail -4000 /mnt/c/Users/akclark/p50-run.log 2>/dev/null | grep -aiE 'action|input|prompt|focus|activat|frozen|account|buck' | tail -40 | clean