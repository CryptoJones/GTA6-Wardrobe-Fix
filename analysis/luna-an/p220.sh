#!/bin/bash
M=/mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/mods/DiVIne
echo "=== DiVIne.ini ==="
cat "$M/DiVIne.ini" | tr -d '\r'
echo
echo "=== DiVIne.log (current) ==="
cat "$M/DiVIne.log" | tr -d '\r'
