# check.sh: nap moi script trong mot lan chay, in loi. IMP=1 khi them class/shader moi
cd "$(dirname "$0")/.."; PYTHONUTF8=1 python tools/lint.py || exit 1
cd project; G=../tools/godot/Godot_v4.8-stable_win64_console.exe
[ -n "$IMP" ] && timeout 50 $G --path . --headless --import >/dev/null 2>&1
O=$(timeout 30 $G --path . --headless --script "$(cygpath -m "$PWD/../tools/chk.gd")" 2>&1 | grep -A1 "Parse Error\|Compile Error\|SHADER ERROR" | grep -v "^--" | paste - - | grep -v "Could not resolve\|Could not parse global\|Failed to compile" | cut -c1-230 | sort -u | head -${N:-20})
[ -z "$O" ] && echo SACH || { echo "$O"; exit 1; }
