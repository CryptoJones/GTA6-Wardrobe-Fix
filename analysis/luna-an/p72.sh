#!/bin/bash
F=/mnt/c/Users/akclark/source/repos/git.vodka.build/crates/larp-hle/src/modules/gameinput/mnk.rs
clean() { tr -cd '\11\12\15\40-\176'; }
sed -n '3788,3800p;3860,3900p;3935,3990p' "$F" 2>&1 | clean
