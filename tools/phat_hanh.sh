# phat_hanh.sh 1.2.0: ghi so phien ban, luu, day tag. GitHub tu dong goi va dang, nguoi choi tu nhan ban moi
cd "$(dirname "$0")/.."; V=$1; [[ $V =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "Can so phien ban, vd 1.2.0"; exit 1; }
git rev-parse -q --verify "refs/tags/v$V" >/dev/null && { echo "Da co ban v$V"; exit 1; }
sed -i "s/const N:=\"[0-9.]*\"/const N:=\"$V\"/" project/scripts/upd.gd; bash tools/check.sh || exit 1
[ -n "$(git status --porcelain)" ] && bash tools/commit.sh "Bản $V"
git tag "v$V" && GIT_TERMINAL_PROMPT=0 timeout 100 git push -q origin "v$V" && echo "Da day v$V, GitHub dang dong goi"
