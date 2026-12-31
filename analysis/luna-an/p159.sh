cd /mnt/c/Users/akclark/source/repos/git.vodka.build || exit 1
echo "=== gameinput.rs head 120 ==="
sed -n '1,120p' crates/larp-hle/src/modules/gameinput.rs
echo "=== grep 'controls' env parse ==="
grep -rn '"controls"\|Controls::from\|fn from_str.*controls\|keyboard\|"pad"\|"kbm"\|"mouse"' crates/larp-hle/src/modules/gameinput.rs | head -60
echo "=== DONE ==="
