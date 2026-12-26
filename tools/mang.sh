# mang.sh: hai ban game tren cung may (127.0.0.1), tieng tat. NG="tre rung mat [luc_dut dut]" de gia lap VPN xau. KH=1: khach cung khong man hinh
D="$(cd "$(dirname "$0")" && pwd)"; O=$(mktemp -d); export NETBIND=127.0.0.1; T=${T:-85}
if [ -n "$NG" ]; then set -- $NG; python "$D/nghen.py" $1 $2 $3 ${4:-999999} ${5:-0} $T > $O/c.txt & export JOIN=127.0.0.1:24600; fi
(ROLE=host A=net C=600 T=$T N=60 bash "$D/probe.sh" "" > $O/h.txt)&
if [ -n "$KH" ]; then (ROLE=join A=net C=600 T=$T N=60 bash "$D/probe.sh" "" > $O/k.txt)& else (ROLE=join T=$T N=60 bash "$D/play.sh" net "" > $O/k.txt)& fi
wait; echo "--- CHU"; cat $O/h.txt; echo "--- KHACH"; cat $O/k.txt; cat $O/c.txt 2>/dev/null
