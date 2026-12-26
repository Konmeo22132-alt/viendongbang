# mang.sh: hai ban game tren cung may (127.0.0.1): chu khong man hinh, khach ngoai man hinh, tieng tat
D="$(cd "$(dirname "$0")" && pwd)"; O=$(mktemp -d); export NETBIND=127.0.0.1
(ROLE=host A=net C=600 T=${T:-85} N=60 bash "$D/probe.sh" "" > $O/h.txt)&
(ROLE=join T=${T:-85} N=60 bash "$D/play.sh" net "" > $O/k.txt)&
wait; echo "--- CHU"; cat $O/h.txt; echo "--- KHACH"; cat $O/k.txt
