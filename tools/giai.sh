# giai.sh "1 2 3 4" -> nhieu tran, moi luc hai tran; in ket cuc. D0/D1: do kho hai phe
mkdir -p /tmp/giai; rm -f /tmp/giai/*; cd "$(dirname "$0")"
for s in $1; do (DIFF0=${D0:-1} DIFF=${D1:-1} SPD=10 T=${T:-55} bash tran.sh $s 1500 > /tmp/giai/$s.txt)& [ $(jobs -r|wc -l) -ge 2 ] && wait -n; done; wait
for s in $1; do echo "hat $s: $(grep moc /tmp/giai/$s.txt | tail -1 | sed 's/ that.*//') $(grep -h thang /tmp/giai/$s.txt)"; grep -h "ERROR: [^P]" /tmp/giai/$s.txt | sort | uniq -c | head -3; done
