# tw.sh "0 1 3 ..." [tw|nv]: thu dieu dac sac (tw) hoac dieu kien thang (nv) cua nhieu phan, ba phan mot luc
K=${2:-tw}; cd "$(dirname "$0")/.."
echo $1 | tr ' ' '\n' | xargs -P ${J:-3} -I{} bash -c 'CF="{\"mode\":\"mission\",\"id\":{}}" T='${T:-70}' bash tools/probe.sh '$K' > "$SP/tw{}" 2>&1; { echo "--- {}"; grep -v "^ *1 *$" "$SP/tw{}" | cut -c1-260; } > "$SP/twr{}"'
for i in $1; do if [ -n "$ALL" ]; then cat "$SP/twr$i"; else grep -i "^---\|hong\|sai\|error\|   at\|==" "$SP/twr$i"; fi; done
