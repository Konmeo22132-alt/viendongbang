# tran.sh hat_giong -> mot tran may dau may khong man hinh, in ket qua theo moc. SPD, DIFF (do kho phe do), DIFF0 (phe xanh)
P="1|-"; for i in $(seq 60 60 ${2:-1200}); do P="$P;$i|-"; done
SEED=$1 DIFF=${DIFF:-1} SPD=${SPD:-6} A=ai T=${T:-60} N=90 C=700 bash "$(dirname "$0")/probe.sh" "$P" | grep -a "ERROR\|gd:\|thang\|moc\|AI[01]\|cong trinh" | cut -c9-
