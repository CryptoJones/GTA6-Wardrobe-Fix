#!/bin/bash
clean() { tr -cd '\11\12\15\40-\176'; }
M=/mnt/c/Users/akclark/source/repos/git.vodka.build/crates/larp-hle/src/modules/gameinput/mnk.rs
echo "=== ControlMeta table: key + label (all) ==="
grep -n 'ControlMeta { key:' $M 2>/dev/null \
 | sed -E 's/ControlMeta \{ key: "([^"]*)".*label: "([^"]*)".*/\1  ->  \2/' \
 | clean | cut -c1-120
