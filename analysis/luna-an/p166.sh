set -u
B=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/bindings.ini
echo "=== ls ==="; ls -la $B
echo "=== content ==="; cat $B
echo "=== diff vs gta6-staging copy ==="
diff $B /mnt/c/gta6-staging/Game/bindings.ini && echo "IDENTICAL"
