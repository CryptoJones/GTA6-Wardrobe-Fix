echo "=== NOW ==="
date
echo "=== vodka process ==="
tasklist.exe /FI "IMAGENAME eq vodka.exe" /FO CSV 2>&1 | tr -d '\r'
echo "=== DiVIne.log size/mtime ==="
M=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/mods/DiVIne
ls -la "$M"/DiVIne.log "$M"/outfits.txt 2>&1
echo "=== DiVIne.log FULL (current) ==="
cat "$M"/DiVIne.log
echo "=== DiVIne.log clothing/revert greps ==="
grep -inE 'closet|dress|going back|keeping them|incomplete|piece off|bank|frozen|freeze' "$M"/DiVIne.log
echo "=== p50-run.log tail ==="
ls -la /mnt/c/Users/akclark/p50-run.log
tail -c 4000 /mnt/c/Users/akclark/p50-run.log | tr -d '\r'
echo "=== run.log bank/frozen/outfit greps ==="
grep -inE 'bank|frozen|froze|freeze|outfit|wardrobe|clothing' /mnt/c/Users/akclark/p50-run.log | tail -40
echo "=== outfits.txt ==="
cat "$M"/outfits.txt
echo "=== locked.txt: Lucia lines ==="
grep -inE 'lucia' "$M"/locked.txt | head -40
echo "=== locked.txt count + head ==="
wc -l "$M"/locked.txt
head -20 "$M"/locked.txt
echo "=== hash-space overlap: locked.txt hashes vs outfits.txt hashes ==="
grep -oE '[0-9A-F]{8}' "$M"/locked.txt | tr 'a-f' 'A-F' | sort -u > /tmp/locked_hashes.txt
grep -oE '[0-9A-F]{8}' "$M"/outfits.txt | tr 'a-f' 'A-F' | sort -u > /tmp/outfit_hashes.txt
wc -l /tmp/locked_hashes.txt /tmp/outfit_hashes.txt
comm -12 /tmp/locked_hashes.txt /tmp/outfit_hashes.txt | head -20
echo "=== overlap count ==="
comm -12 /tmp/locked_hashes.txt /tmp/outfit_hashes.txt | wc -l
