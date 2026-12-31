#!/bin/bash
echo "=== bindings.ini (target/release) ==="
LC_ALL=C tr -cd '\11\12\15\40-\176' < /mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/bindings.ini 2>&1 | head -40
echo "=== wait for game ==="
sleep 150
L=/mnt/c/Users/akclark/p50-run.log
ls -la "$L"
grep -a 'lifecycle\|title:' "$L" | tail -5 | cut -c1-170
echo P142 DONE
