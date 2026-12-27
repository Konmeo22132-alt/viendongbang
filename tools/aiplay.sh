# aiplay.sh "5 8 ...": may tu danh ca hai ben tren tung phan, khong man hinh, in ket cuc. T giay that moi phan
cd "$(dirname "$0")/.."
echo $1 | tr ' ' '\n' | xargs -P ${J:-3} -I{} bash -c 'CF="{\"mode\":\"mission\",\"id\":{}}" A=ai SPD='${SPD:-8}' T='${T:-55}' N=60 bash tools/probe.sh "'${PL:-420}'" > "$SP/ap{}" 2>&1'
for i in $1; do echo "--- $i"; grep -i "script error\|res://" "$SP/ap$i" | head -5; grep "moc \|thang=\|ha nhieu\|mat \[" "$SP/ap$i" | tail -5 | cut -c1-520; done
