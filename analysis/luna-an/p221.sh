#!/bin/bash
M=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/mods/DiVIne
echo "=== DiVIne.log ==="
cat "$M/DiVIne.log" | tr -d '\r'
echo
echo "=== outfits.txt ==="
cat "$M/outfits.txt" | tr -d '\r'
