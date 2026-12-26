class_name Unit
# Mot nguoi linh
enum {ALIVE,DOWN,DEAD}
var sq; var team:int; var id:int; var w:int; var pos:Vector3; var yaw:=0.0; var tyaw:=0.0; var hp:=100.0; var st:=ALIVE; var fl:=0; var bld=null
var path:=PackedVector3Array(); var pi:=0; var slot=null; var tgt=null; var tgt_t:=0.0; var burst:=0; var cd:=0.0; var ammo:=30; var rel:=0.0; var supp:=0.0; var prone:=false; var bleed:=0.0
var why:=""; var seen:=0.0; var next:=0.0; var react:=0.0; var moved:=0.0; var step:=0.0; var help=null; var act:=0.0; var acta:=""; var carried=null; var hidef:=0; var run:=true; var cov:=0; var pend=null; var last_cov:=-9.0; var gren:=2; var rock:=5; var stuck:=0.0; var kills:=0
# animation
var ca:=0.0; var cb:=0.0; var bl:=1.0; var clip:=""; var t:=0.0; var flash:=0.0
func play(c:String,force:=false)->void:
	if c==clip and not force: return
	ca=cb; clip=c; t=0; bl=0
func anim(d:float,mul:=1.0)->void:
	var k:Dictionary=SoldierMesh.clips[clip]; t+=d*mul; var n:=int(k.n); var f:=t*float(k.fps); bl=minf(1,bl+d*7)
	var i:=int(k.s)+(int(f)%n if k.loop else mini(int(f),n-1))
	if bl>=1: # noi suy giua hai khung lien tiep
		ca=i; cb=int(k.s)+((int(f)+1)%n if k.loop else mini(int(f)+1,n-1))
	else: cb=i
func blend()->float: return fmod(t*float(SoldierMesh.clips[clip].fps),1.0) if bl>=1 else bl
func ended()->bool: var k:Dictionary=SoldierMesh.clips[clip]; return not k.loop and t*float(k.fps)>=k.n
func eye()->Vector3: return pos+Vector3(0,.45 if prone or st!=ALIVE else 1.5,0)
func chest()->Vector3: return pos+Vector3(0,.3 if prone or st!=ALIVE else 1.25,0)
