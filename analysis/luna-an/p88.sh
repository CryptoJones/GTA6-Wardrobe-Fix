#!/bin/bash
clean() { tr -cd '\11\12\15\40-\176'; }
B=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/bindings.ini
G=/mnt/c/Users/akclark/source/repos/git.vodka.build/crates/larp-hle/src/modules/gameinput
sed -i -e 's/\r$//' -e '/^A = Enter$/d' -e '/^Menu = Enter$/d' \
       -e 's/^A = Shift, Enter$/A = Enter/' -e 's/^Menu = Esc$/Menu = Enter/' $B
echo "=== deduped A/Menu lines ==="
grep -n '^A =\|^Menu =' $B | clean
echo "cr count: $(grep -c $'\r' $B || true)"

echo
echo "=== how is a comma list parsed: OR or chord? ==="
grep -rn 'split(.\',.\')\|split(\x27,\x27)' $G/mnk.rs 2>/dev/null | head -12
echo "--- bindings() helper ---"
grep -n 'fn bindings\|fn parse_bindings\|fn load_bindings' $G/mnk.rs $G.rs 2>/dev/null | head
echo "--- modifier / chord handling ---"
grep -rn 'is_alt\|modifier\|chord\|combo' $G/mnk.rs 2>/dev/null | head -12
