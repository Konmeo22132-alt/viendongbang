class_name Biome
# Nam vung: bang mau, cay, thoi tiet va so do ban do. Toa do dat duong va nha tinh bang met, ban do 192x192
static var cur:="bang"
const ORDER:=["bang","thu","cat","lua","tro"]
const ART:=["bang","thu","cat","lua","tro","vong"] # tranh bia tung chuong
const NAME:={bang="Vùng băng tuyết",thu="Rừng thu",cat="Biển cát",lua="Châu thổ",tro="Thành phố tro"}
static func d()->Dictionary: return D[cur]
static func pick(c:Dictionary)->void: # chon vung theo tran sap dung
	match c.get("mode",""):
		"mission": cur=rg(int(c.id))
		"skirmish","net": cur=c.get("map","bang")
		"": cur=rg(clampi(Cfg.v.camp,0,29))
		_: cur="bang"
	if coop(c): cur="bang"
	if not D.has(cur): cur="bang"
	mi=-1; match c.get("mode",""):
		"mission": mi=int(c.id)
		"skirmish","net": mi=Maps.SK.get(cur,-1)
		"": mi=clampi(Cfg.v.camp,0,29) if cur!="bang" else -1
	if coop(c): mi=Maps.HAI
	P=layout(mi)
	if coop(c) and Cdich.on(c.map): var r:=Cdich.rid(c.map); mi=200+r; cur=rg(Cdich.R[r].mp); P=Cdich.layout(r)
static func coop(c:Dictionary)->bool: return (str(c.get("map","")).begins_with("hai") or Cdich.on(c.get("map",""))) and c.get("mode","") in ["net","hai"]
static func seats()->Array: return [0,1,2,3] if P.has("g3") else ([0,1,2] if P.has("g2") else [0,1]) # ghe: so chan la phe ta, so le la phe dich
static func rg(i:int)->String: return "bang" if i==Maps.HAI else ORDER[i/5 if i<25 else i-25] # chuong VI: moi phan mot vung
static var mi:=-1; static var P:={} # so do dang dung; rong = thi tran tuyet goc
const W0:={bang=Color(.10,.17,.23),thu=Color(.13,.15,.11),cat=Color(.07,.27,.28),lua=Color(.24,.24,.15),tro=Color(.09,.11,.12)}
static func layout(i:int)->Dictionary: return Maps.L[i].duplicate(true) if i>=0 else {}
static func gate(t:int)->Vector3: var a:Array=P.get("g%d"%t,[27,91 if t==0 else -91]); return Vector3(a[0],0,a[1])
static func base(t:int)->Vector3: var a:Array=P.get("h%d"%t,[12,83 if t==0 else -86]); return Vector3(a[0],0,a[1])
static func fwd(t:int)->Vector3: var g:=gate(t); return Vector3(-signf(g.x),0,0) if absf(g.x)>absf(g.z)+2 else Vector3(0,0,-signf(g.z)) # huong tu cua vao vao trong
static func face(t:int)->float: var f:=fwd(t); return atan2(f.x,f.z)
static func near(p:Vector3)->int: return 0 if p.distance_squared_to(gate(0))<p.distance_squared_to(gate(1)) else 1
# thoi tiet: k 0 bong, 1 vet dai, 2 tro va tan lua
const D:={
bang={cover=Color(.87,.86,.87),cov=1.0,cloth=Color(.78,.77,.74),dust=Color(.95,.95,.98),leaf=Color(.97,.97,1),drift=1.0,bg=Color(.8,.82,.86),wx={k=0,c=Color(1,1,1,.75),v=Vector3(.9,-2.4,.5),len=0.0,sz=1.0},
	g={ca=Color(.69,.68,.685),cb=Color(.83,.815,.80),gr=Color(.52,.47,.42),ra=Color(.45,.43,.42),rb=Color(.62,.60,.59),rut=Color(.27,.25,.24),fu=Color(.36,.30,.24),da=Color(.17,.13,.10),db=Color(.34,.27,.21),far=Color(.80,.82,.86),wet=0.0,dune=0.0,paddy=0.0,grass=0.0}},
thu={cover=Color(.42,.33,.17),cov=.42,cloth=Color(.42,.43,.31),dust=Color(.50,.43,.34),leaf=Color(.80,.48,.14),drift=0.0,bg=Color(.60,.62,.60),wx={k=1,c=Color(.80,.86,.95,.34),v=Vector3(1.6,-15,.6),len=.95,sz=.55},
	tints=[Color(.62,.44,.28),Color(.50,.40,.30),Color(.72,.58,.38),Color(.46,.50,.42),Color(.66,.36,.26)],roofs=[Color(.42,.34,.28),Color(.36,.38,.36),Color(.52,.32,.24)],
	g={ca=Color(.33,.32,.17),cb=Color(.50,.43,.22),gr=Color(.30,.22,.14),ra=Color(.30,.24,.18),rb=Color(.42,.34,.26),rut=Color(.17,.13,.10),fu=Color(.24,.17,.11),da=Color(.14,.10,.07),db=Color(.30,.22,.15),far=Color(.46,.43,.30),wet=.75,dune=0.0,paddy=0.0,grass=1.0},
	mix=[0,1,2,3,4,5,6,7,6,7,0,1],n=430,rim=[0,1,2,6,7]},
cat={cover=Color(.80,.66,.45),cov=.75,cloth=Color(.74,.63,.45),dust=Color(.86,.72,.50),leaf=Color(.80,.68,.46),drift=1.6,bg=Color(.86,.76,.60),wx={k=1,c=Color(.93,.80,.58,.30),v=Vector3(-11,-.5,6),len=.8,sz=.8},
	tints=[Color(.93,.78,.56),Color(.86,.69,.48),Color(.97,.87,.70),Color(.80,.62,.44),Color(.90,.80,.66)],roofs=[Color(.8,.66,.46)],flat=true,
	g={ca=Color(.70,.55,.35),cb=Color(.85,.71,.48),gr=Color(.58,.44,.29),ra=Color(.58,.47,.34),rb=Color(.72,.60,.44),rut=Color(.42,.33,.23),fu=Color(.46,.38,.20),da=Color(.24,.17,.11),db=Color(.44,.33,.22),far=Color(.86,.76,.58),wet=0.0,dune=1.0,paddy=0.0,grass=0.0},
	mix=[0,1,2,3,4,5,4,5,5,6,7],n=170,rim=[0,2,5,6]},
lua={cover=Color(.24,.33,.13),cov=.35,cloth=Color(.33,.42,.25),dust=Color(.44,.36,.25),leaf=Color(.30,.48,.16),drift=0.0,bg=Color(.62,.72,.68),wx={k=1,c=Color(.84,.92,.96,.42),v=Vector3(-2.4,-19,1.4),len=1.15,sz=.6},
	tints=[Color(.95,.85,.58),Color(.62,.78,.74),Color(.93,.92,.86),Color(.80,.62,.42),Color(.72,.80,.58)],roofs=[Color(.74,.33,.20),Color(.62,.27,.18),Color(.55,.46,.30)],hl=7,
	g={ca=Color(.23,.29,.13),cb=Color(.39,.44,.21),gr=Color(.36,.27,.16),ra=Color(.44,.33,.22),rb=Color(.56,.44,.30),rut=Color(.26,.19,.13),fu=Color(.24,.18,.11),da=Color(.17,.11,.07),db=Color(.36,.25,.16),far=Color(.36,.48,.26),wet=.55,dune=0.0,paddy=1.0,grass=1.0},
	mix=[0,1,2,3,4,5,4,6,7,0],n=300,rim=[0,1,2,6,7]},
tro={cover=Color(.33,.31,.31),cov=.85,cloth=Color(.42,.42,.44),dust=Color(.52,.50,.49),leaf=Color(.30,.28,.27),drift=.7,bg=Color(.30,.25,.25),wx={k=2,c=Color(.62,.60,.60,.7),v=Vector3(-1.4,-1.2,.8),len=0.0,sz=1.2},
	tints=[Color(.62,.60,.58),Color(.55,.48,.44)],roofs=[Color(.35,.33,.32)],ruin=.55,
	g={ca=Color(.29,.28,.28),cb=Color(.42,.40,.39),gr=Color(.17,.14,.13),ra=Color(.20,.20,.215),rb=Color(.32,.32,.33),rut=Color(.12,.12,.13),fu=Color(.18,.15,.13),da=Color(.09,.075,.07),db=Color(.23,.19,.17),far=Color(.24,.21,.21),wet=.25,dune=0.0,paddy=0.0,grass=0.0},
	mix=[0,1,2,3,4,5,4,6,7],n=120,rim=[0,1,3,6]}}
const TUYET:={fields=[[Rect2(-96,-96,30,44),0],[Rect2(56,-96,40,40),1],[Rect2(-96,56,56,40),1],[Rect2(52,60,44,36),0],[Rect2(-30,-96,52,18),0]],roads=[[Rect2(-96,-7,192,8),0],[Rect2(23.5,-96,7,192),1],[Rect2(-96,49,120,5),0],[Rect2(-72,-54,96,4.5),0],[Rect2(-40,28,64,3.5),0]],apts=[[-60,-30.0,16,4,5,Color(1.0,.90,.68)],[39,-60,4,14,5,Color(.95,.95,.92)],[-30,13.2,12,4,5,Color(.98,.84,.62)],[-60,-72,12,4,4,Color(.86,.88,.90)]],houses=[[42,9,3,3],[62.4,10.2,4,2],[43.2,31.2,4,3],[66,34.8,3,3],[-66,12,3,3],[-85.8,16.8,4,2],[-67.2,33,4,3],[-88.2,34.8,3,2],[-87,-36,3,3],[-3,-46.8,4,3],[4.2,-72,3,3],[-9,36,3,3],[9,35.4,3,3],[66,-19.2,3,3],[73.2,-42,4,3],[-9,61.2,4,3],[-33,63,3,3],[36.6,60,4,3],[12,-34.8,3,2]],flags=[Vector3(12,0,-14),Vector3(58,0,24),Vector3(-72,0,5)]} # thi tran tuyet goc, giu nguyen cho choi mang
static func plan(k:String)->Dictionary: return D[k] if D[k].has("roads") else TUYET
