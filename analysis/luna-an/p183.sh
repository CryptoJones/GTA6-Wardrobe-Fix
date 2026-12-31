set -u
R=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release
echo "=== mods dir ==="
ls -la --time-style=full-iso "$R/mods" 2>&1 | tr -cd '\11\12\15\40-\176'
echo "=== files modified in last 10 min under target/release (depth 3) ==="
find "$R" -maxdepth 3 -mmin -10 -type f 2>/dev/null | tr -cd '\11\12\15\40-\176' | head -40
echo "=== any preset_options.txt anywhere ==="
find "$R" -maxdepth 4 -name 'preset_options.txt' 2>/dev/null | tr -cd '\11\12\15\40-\176'
echo "=== appearance-menu related files anywhere under release ==="
find "$R" -maxdepth 4 -iname '*appearance*' 2>/dev/null | tr -cd '\11\12\15\40-\176' | head -20
