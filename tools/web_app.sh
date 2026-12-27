# web_app.sh "ke hoach web" : ban app (an) mo phong tren may chu dang chay, trinh duyet vao bang link moi. MAPK=vung CONG=18090
D="$(cd "$(dirname "$0")/.." && pwd)"; P=${CONG:-18090}; O=$(mktemp)
phong(){ node -e "const w=new WebSocket('ws://127.0.0.1:$P/ws');w.onopen=()=>w.send('{\"t\":\"list\"}');w.onmessage=e=>{console.log(JSON.parse(e.data).l.map(q=>q.c).filter(c=>!'$1'.includes(c)).at(-1)||'');w.close()}"; }
CU=$(phong)
(ROLE=host A=net C=300 T=${TH:-80} SV=ws://127.0.0.1:$P MAPK=${MAPK:-cat} bash "$D/tools/probe.sh" "" > $O 2>&1) &
for i in $(seq 60); do sleep .7; MA=$(phong "$CU"); [ -n "$MA" ] && break; done
echo "phong $MA"; node "$D/tools/web_thu.js" "http://localhost:$P/?phong=$MA" "$1" | grep -v "DO \|Godot Engine\|OpenGL\|Build conf"; [ -n "$KEP" ] || wait; cut -c1-200 $O; rm -f $O
