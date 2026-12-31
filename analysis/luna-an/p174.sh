set -u
F=/mnt/c/Users/akclark/source/repos/git.vodka.build/apps/larp/src/mods.rs
echo "=== size ==="; wc -l "$F"
echo "=== toml / config / sidecar references ==="
timeout 30 grep -n "toml\|config\|Config\|sidecar\|\.ini" "$F" | head -40
echo
echo "=== the load path ==="
timeout 30 grep -n "fn \|LoadLibrary\|GetProcAddress\|entry" "$F" | head -40
