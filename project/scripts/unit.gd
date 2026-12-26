class_name Unit
# Mot nguoi linh
enum {ALIVE,DOWN,DEAD,RIDE}
var sq; var team:int; var id:int; var w:int; var pos:Vector3; var yaw:=0.0; var tyaw:=0.0; var hp:=100.0; var st:=ALIVE; var fl:=0; var bld=null
var path:=PackedVector3Array(); var pi:=0; var slot=null; var tgt=null; var tgt_t:=0.0; var burst:=0; var cd:=0.0; var ammo:=30; var rel:=0.0; var supp:=0.0; var prone:=false; var bleed:=0.0
var why:=""; var seen:=0.0; var next:=0.0; var react:=0.0; var moved:=0.0; var step:=0.0; var help=null; var act:=0.0; var acta:=""; var carried=null; var hidef:=0; var run:=true; var cov:=0; var pend=null; var last_cov:=-9.0; var gren:=2; var rock:=5; var stuck:=0.0; var kills:=0; var mags:=8; var dip:=0.0; var job=null; var ride=null; var vel:=0.0; var pose:=""; var wasp:=false; var np:=Vector3.INF
# animation
var ca:=0.0; var cb:=0.0; var bl:=1.0; var clip:=""; var t:=0.0; var bs:=7.0; var yv:=0.0; var lean:=Vector2.ZERO; var pp:=Vector3.INF; var pv:=0.0; var flash:=0.0
func play(c:String,force:=false)->void:
	if c==clip and not force: return
	ca=cb; clip=c; bl=0; var k:Dictionary=SoldierMesh.clips[c]; t=0.0 if not k.loop else fposmod(id*.37,1.0)*k.n/k.fps # lech pha de khong dong deu
	bs=[7.0,4.2][int(c in ["idle","crouch","aim","crouch_aim","prone"])]; if c in ["blown","flinch","throw"] or c.begins_with("die"): bs=12.0
	elif c.ends_with("fire"): bs=16.0
func anim(d:float,mul:=1.0)->void:
	var k:Dictionary=SoldierMesh.clips[clip]; t+=d*mul; var n:=int(k.n); var f:=t*float(k.fps); bl=minf(1,bl+d*bs)
	var i:=int(k.s)+(int(f)%n if k.loop else mini(int(f),n-1))
	if bl>=1: # noi suy giua hai khung lien tiep
		ca=i; cb=int(k.s)+((int(f)+1)%n if k.loop else mini(int(f)+1,n-1))
	else: cb=i
func blend()->float: return fmod(t*float(SoldierMesh.clips[clip].fps),1.0) if bl>=1 else bl*bl*(3-2*bl)
func ended()->bool: var k:Dictionary=SoldierMesh.clips[clip]; return not k.loop and t*float(k.fps)>=k.n
func eye()->Vector3: return pos+Vector3(0,(.45 if prone or st!=ALIVE else 1.5)+dip*.5,0)
func chest()->Vector3: return pos+Vector3(0,(.3 if prone or st!=ALIVE else 1.25)+dip*.75,0)

func turn(d:float,rate:float)->void: # quay nguoi co quan tinh, khong giat cung
	var e:=angle_difference(yaw,tyaw); var w:=clampf(e*9.0,-rate,rate); yv=lerpf(yv,w,minf(1,d*14)); yaw=wrapf(yaw+(yv*d if absf(yv*d)<absf(e) or signf(yv)!=signf(e) else e),-PI,PI)
func sway(d:float)->Basis: # nghieng nguoi khi tang toc, ham lai, re
	var v:=0.0
	if pp!=Vector3.INF and d>0: v=minf(7,Vector2(pos.x-pp.x,pos.z-pp.z).length()/d)
	pp=pos; var ac:=clampf((v-pv)/maxf(d,.001),-14,14); pv=lerpf(pv,v,minf(1,d*12)); lean=lean.lerp(Vector2(clampf(ac*.022,-.20,.17),clampf(-yv*v*.010,-.16,.16)),minf(1,d*6))
	return Basis(Vector3.UP,yaw)*Basis(Vector3.RIGHT,lean.x)*Basis(Vector3.BACK,lean.y) if st==ALIVE else Basis(Vector3.UP,yaw)
