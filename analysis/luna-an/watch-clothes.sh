M=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/mods/DiVIne
L="$M/DiVIne.log"
BASE=$(wc -l < "$L" 2>/dev/null || echo 0)
echo "watching $L from line $BASE"
for i in $(seq 1 340); do
  if [ -f "$L" ]; then
    NEW=$(tail -n +$((BASE+1)) "$L" 2>/dev/null | tr -d '\r' \
      | grep -i 'closet\|dress\|going back\|gave way\|faulted\|outfit\|piece\|incomplete\|toast\|naked\|topless\|look' \
      | grep -vi 'fitness:')
    if [ -n "$NEW" ]; then
      echo "=== CHANGED at iteration $i ==="
      echo "$NEW"
      BASE=$(wc -l < "$L")
    fi
  fi
  sleep 3
done
echo "=== watch ended ==="