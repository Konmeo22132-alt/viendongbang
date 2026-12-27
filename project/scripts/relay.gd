class_name Relay extends MultiplayerPeerExtension
# Duong mang qua may chu web: giong ENet doi voi Net, nhung chay tren mot ket noi WebSocket nen trinh duyet va app choi chung duoc.
# Byte dau moi goi: 0 quan trong, 1 hoi do tre, 2 tra loi, 3 duoc phep bo khi tac duong
var ws:WebSocketPeer; var url:=""; var hosting:=false; var code:=""; var key:=""; var id_:=1; var st_:=1; var oth:=0; var q:=[]; var err:=""; var refuse:=false; var tgt:=0; var ch:=0; var md:=2; var rtt:=-1; var pt:=0; var again:=0; var said:=false; var hi:={}; var sent:=0
func start(u:String,h:bool,c:String,k:String,info:Dictionary)->int:
	url=u; hosting=h; code=c; key=k; hi=info; id_=1 if h else 2; return _dial()
func _dial()->int: ws=WebSocketPeer.new(); ws.inbound_buffer_size=1<<20; ws.outbound_buffer_size=1<<20; ws.max_queued_packets=4096; said=false; return ws.connect_to_url(url)
func ctl(o:Dictionary)->void: if ws.get_ready_state()==WebSocketPeer.STATE_OPEN: ws.send_text(JSON.stringify(o))
func _poll()->void:
	if ws==null: return
	ws.poll(); var s:=ws.get_ready_state(); var now:=Time.get_ticks_msec()
	if s==WebSocketPeer.STATE_OPEN:
		if not said: said=true; var o:=hi.duplicate(); o.t="host" if hosting else "join"; o.code=code; o.key=key; ctl(o)
		if oth and now-pt>1000: pt=now; var b:=PackedByteArray([1]); b.resize(5); b.encode_u32(1,now&0x7fffffff); ws.send(b)
		while ws and ws.get_available_packet_count()>0:
			var b:=ws.get_packet()
			if ws.was_string_packet(): _ctl(JSON.parse_string(b.get_string_from_utf8())); continue
			if b.size()<2 or oth==0: continue
			match b[0]:
				0,3: q.append(b)
				1: b[0]=2; ws.send(b)
				2: if b.size()==5: var r:int=(now&0x7fffffff)-b.decode_u32(1); if r>=0 and r<20000: rtt=r if rtt<0 else int(rtt*.7+r*.3)
	elif s==WebSocketPeer.STATE_CLOSED:
		_lost()
		if not hosting or code=="":
			st_=0; ws=null
			if err=="": err="mang"
		elif now>again: again=now+2000; _dial() # chu phong tu noi lai phong cu
func _lost()->void: if oth: var o:=oth; oth=0; rtt=-1; q.clear(); peer_disconnected.emit(o)
func _ctl(j)->void:
	if not j is Dictionary: return
	match j.get("t",""):
		"room": code=str(j.code); key=str(j.key); st_=2
		"ok": id_=int(j.id); key=str(j.key); st_=2; oth=1; peer_connected.emit(1)
		"in": _lost(); oth=int(j.id); peer_connected.emit(oth)
		"out":
			_lost()
			if not hosting:
				st_=0; err="roi"
				if ws: ws.close()
		"err":
			err=str(j.m); st_=0; ws.close()
func _get_available_packet_count()->int: return q.size()
func _get_packet_script()->PackedByteArray: return q.pop_front().slice(1) if q.size()>0 else PackedByteArray()
func _put_packet_script(b:PackedByteArray)->Error:
	if ws==null or oth==0 or ws.get_ready_state()!=WebSocketPeer.STATE_OPEN: return OK
	if md!=2 and ws.get_current_outbound_buffered_amount()>65536: return OK
	var o:=PackedByteArray([0 if md==2 else 3]); o.append_array(b); sent+=o.size(); return ws.send(o)
func _get_max_packet_size()->int: return 1<<18
func _get_packet_channel()->int: return 0
func _get_packet_mode()->MultiplayerPeer.TransferMode: return (2 if q.is_empty() or q[0][0]==0 else 0) as MultiplayerPeer.TransferMode
func _get_packet_peer()->int: return oth
func _get_transfer_channel()->int: return ch
func _get_transfer_mode()->MultiplayerPeer.TransferMode: return md as MultiplayerPeer.TransferMode
func _set_transfer_channel(c:int)->void: ch=c
func _set_transfer_mode(m:MultiplayerPeer.TransferMode)->void: md=m
func _set_target_peer(p:int)->void: tgt=p
func _get_unique_id()->int: return id_
func _is_server()->bool: return hosting
func _is_server_relay_supported()->bool: return false
func _get_connection_status()->MultiplayerPeer.ConnectionStatus: return st_ as MultiplayerPeer.ConnectionStatus
func _is_refusing_new_connections()->bool: return refuse
func _set_refuse_new_connections(e:bool)->void: refuse=e
func _disconnect_peer(_p:int,_f:bool)->void: _lost()
func leave()->void: ctl({t="bye"})
func _close()->void: st_=0; oth=0; q.clear(); if ws: ws.close(); ws=null
