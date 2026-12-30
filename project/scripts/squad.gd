class_name Squad
var team:int; var seat:=0; var name:String; var kind:String; var m:Array[Unit]=[]; var order:="hold"; var dest:Vector3; var hold_fire:=false; var goal=null; var goal_t:=0.0; var id:=0; var atk=null; var face:=Vector3.ZERO; var born:=0.0; var jobs:=[]; var ride=null; var rid:=-1; var xp:=0.0; var x0:=0.0; var kl:=0; var sk:=0; var rt:=0.0; var smk:=0.0; var ai:={}; var so:=0; var mem:=false # so: so hieu co dinh tren the; mem: lenh chuot phai cua nguoi choi, vua di vua ban
func alive()->Array: return m.filter(func(u): return u.st==Unit.ALIVE)
func center()->Vector3:
	var a:=alive(); if a.is_empty(): return m[0].pos
	var c:=Vector3.ZERO; for u in a: c+=u.pos
	return c/a.size()

func living()->Array: return m.filter(func(u): return u.st==Unit.ALIVE or u.st==Unit.RIDE)
