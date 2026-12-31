set -u
R=/mnt/c/Users/akclark/source/repos/git.vodka.build
echo "=== vodka mod loader source files ==="
timeout 60 grep -rln "mod loaded" "$R/crates" "$R/apps" 2>/dev/null | head
echo
echo "=== how the loader calls the mod entry / passes config ==="
for f in $(timeout 60 grep -rln "vodka::mods\|mod_name=" "$R/crates" "$R/apps" 2>/dev/null | head -5); do
  echo "--- $f ---"
  timeout 30 grep -n "toml\|config\|entry\|DllMain\|LoadLibrary\|link\|viper" "$f" | head -30
done
