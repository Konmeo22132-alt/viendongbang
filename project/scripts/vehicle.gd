class_name Vehicle
var team:int; var seat:=0; var kind:String; var pos:Vector3; var yaw:=0.0; var tyaw:=0.0; var hp:=1000.0; var mhp:=1000.0; var path:=PackedVector3Array(); var pi:=0; var sp:=0.0; var hull:MeshInstance3D; var tur:MeshInstance3D; var body:RID; var tgt=null; var tgt_t:=0.0; var cd:=2.0; var mcd:=0.0; var mb:=0; var seen:=0.0; var next:=0.0; var dead:=false; var gp=null; var trk:=0.0; var rec:=0.0; var pitch:=0.0; var why:=""; var goal=null; var goal_t:=0.0; var order:="hold"; var id:=0; var name:=""; var ammo:=30; var snd:AudioStreamPlayer; var hold_fire:=false; var wait:=0.0; var dest:Vector3; var kills:=0; var react:=0.0; var air:=false; var cargo:=[]; var nest=null; var auto:=false; var bat:=0.0; var home=null; var salvo:=0; var alt:=0.0; var crewed:=true; var ai:={}; var dive=null; var rid:=-1; var xp:=0.0; var x0:=0.0; var kl:=0; var sk:=0
var so:=0; var smk:=0.0; var np:=Vector3.INF; var ny:=0.0; var nt:=0.0
func soft()->bool: return kind in ["truck","hmg","drone","fpv"]
func aboard()->int:
	var n:=0
	for q in cargo: n+=q.living().size()
	return n
func eye()->Vector3: return pos+Vector3(0,2.2,0)
func chest()->Vector3: return pos+Vector3(0,1.3,0)
