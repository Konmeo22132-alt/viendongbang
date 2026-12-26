class_name Vehicle
var team:int; var kind:String; var pos:Vector3; var yaw:=0.0; var tyaw:=0.0; var hp:=1000.0; var mhp:=1000.0; var path:=PackedVector3Array(); var pi:=0; var sp:=0.0; var hull:MeshInstance3D; var tur:MeshInstance3D; var body:RID; var tgt=null; var tgt_t:=0.0; var cd:=2.0; var mcd:=0.0; var mb:=0; var seen:=0.0; var next:=0.0; var dead:=false; var gp=null; var trk:=0.0; var rec:=0.0; var pitch:=0.0; var why:=""; var goal=null; var goal_t:=0.0; var order:="hold"; var id:=0; var name:=""; var ammo:=30; var snd:AudioStreamPlayer; var hold_fire:=false; var wait:=0.0; var dest:Vector3; var kills:=0; var react:=0.0
func eye()->Vector3: return pos+Vector3(0,2.2,0)
func chest()->Vector3: return pos+Vector3(0,1.3,0)
