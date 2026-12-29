# cd.sh "vung:sochiem ..." : may tu danh cac vung chien dich, khong man hinh. DO do kho, VUNG nhip tay cua nguoi vung, T giay that
cd "$(dirname "$0")/.."
echo $1 | tr ' ' '\n' | xargs -P ${J:-3} -I{} bash -c 'q={}; i=${q%%:*}; CDT=${q##*:} CF="{\"mode\":\"hai\",\"map\":\"cd$i\"}" A=ai SPD='${SPD:-8}' T='${T:-55}' N=90 C=600 bash tools/probe.sh "'${PL:-200|-;400|-;600|-;900|-}'" > "$SP/cd$i" 2>&1'
for q in $1; do i=${q%%:*}; echo "--- vung $i"; grep -i "script error\|res://" "$SP/cd$i" | head -5; grep -a "moc \|thang=\|t=[0-9]\|cong trinh" "$SP/cd$i" | tail -6 | cut -c1-${C:-330}; done
