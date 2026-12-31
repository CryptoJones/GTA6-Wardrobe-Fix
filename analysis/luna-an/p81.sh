#!/bin/bash
clean() { tr -cd '\11\12\15\40-\176'; }
R=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release
L=/mnt/c/Users/akclark/p50-run.log
echo "=== bindings.ini ==="
cat $R/bindings.ini 2>&1 | clean | head -40
echo
echo "=== latest host fps lines ==="
grep -a 'larp_gpu::host: .*fps' $L 2>/dev/null | tail -3 | clean
echo
echo "=== mods dir ==="
ls -l $R/mods/ 2>&1 | clean
echo
echo "=== pre-netfix binary present? ==="
ls -l $R/vodka.exe $R/vodka.exe.pre-netfix $R/vodka.exe.pre-instr 2>&1 | clean
