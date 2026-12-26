cd "$(dirname "$0")/../project"; G=../tools/godot/Godot_v4.8-stable_win64_console.exe
[ -n "$IMP" ] && timeout 60 $G --path . --headless --import >/dev/null 2>&1
for f in ${@:-scripts/*.gd}; do timeout 40 $G --path . --headless --check-only --script res://$f 2>&1 | grep -A1 "Parse Error\|Compile Error" | grep -v "^--" | paste - - | grep -v "Could not resolve\|Failed to compile" | cut -c1-230; done | sort -u | head -40
