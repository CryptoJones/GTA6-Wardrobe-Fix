cd /mnt/c/Users/akclark/source/repos/git.vodka.build || exit 1
echo "=== grep LARP_CONTROLS ==="
grep -rn "LARP_CONTROLS" --include=*.rs --include=*.toml --include=*.md . 2>/dev/null | head -40
echo "=== grep LARP_PROMPTS ==="
grep -rn "LARP_PROMPTS" --include=*.rs --include=*.md . 2>/dev/null | head -20
echo "=== grep LARP_INPUT_SCRIPT ==="
grep -rn "LARP_INPUT_SCRIPT" --include=*.rs --include=*.md . 2>/dev/null | head -20
echo "=== DONE ==="
