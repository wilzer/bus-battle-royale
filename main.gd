extends Node3D

const Road = preload("res://road.gd")
const NAMES=["VOLT","GECKO","TIDAL","BRUISER"]
const COLORS=["ff394b","36ed83","398bff","ffb523"]
const POWER=["Afterburner","Quick repair","Force field","Shockwave"]
# speed, acceleration, steering, mass, armor, seats
const SPEC=[[82,21,15,1.0,90,28],[73,29,21,.9,85,32],[77,24,18,1.2,110,34],[70,19,14,1.6,145,40]]
const MODES=["Route battle","Knockout","Circuit sprint","Passenger care","Grand Prix"]
const RULES=["Passengers + finish bonus","Survive cuts at stops 3 and 5","Two laps • pure speed","Highest rider rating wins","Three races • total points"]
const ZONES=["Metro","Jungle","Forest","Seaside"]
const DRIVERS=["Ace  /  +8% speed","Scout  /  +15% steering","Guard  /  −25% damage","Dash  /  +20% acceleration"]
const BONUS=[25,18,14,10,8,6,4,2]
var cam=Camera3D.new()
var road
var ui=preload("res://hud.gd").new()
var models=[]
var fleet=[]
var hero
var state="menu"
var row=0
var mode=0
var zone=0
var bus=0
var driver=0
var loop=false
var clock=0.0
var timer=0.0
var notice=""
var flash=0.0
var arrivals=[]
var standings=[]
var finishers=0
var heat=0
var totals=[]
var total_distance=0.0
var cut=[]
var demo=false

func _ready():
	for i in 4: models.append(load("res://models/%d.glb"%i))
	add_child(cam)
	cam.far=1150
	var sun=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-48,-32,0)
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=110
	add_child(sun)
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("65caff")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("e4ecff")
	env.ambient_light_energy=.83
	env.fog_enabled=true
	env.fog_light_color=Color("9fdcff")
	env.fog_density=.0018
	cam.environment=env
	add_child(ui)
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu()

func track():
	if road: road.queue_free()
	road=Road.new()
	add_child(road)
	road.build(zone,loop,mode!=2)

func menu():
	state="menu"
	for b in fleet: b.node.queue_free()
	fleet.clear()
	track()
	preview()

func preview():
	if hero: hero.queue_free()
	hero=models[bus].instantiate()
	add_child(hero)
	hero.transform=road.frame(14)

func change(dir):
	match row:
		0:
			mode=posmod(mode+dir,5)
			if mode in [1,2]: loop=mode==2
		1: zone=posmod(zone+dir,4)
		2:
			if mode not in [1,2]: loop=!loop
		3: bus=posmod(bus+dir,4)
		4: driver=posmod(driver+dir,4)
	if row<3: track()
	preview()

const HOLD_TIME=.21
var lane_target=-3.0
var held=false
var pressed_at=0.0
var swipe_start=0.0
var swipe_dx=0.0
var struck=false
var boarded=[]
var busy={}

func capture(on):
	held=false
	struck=false
	swipe_dx=0
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED if on else Input.MOUSE_MODE_VISIBLE

func pause_race():
	state="paused" if state=="race" else "race"
	capture(state=="race")

func next_result():
	if mode==4 and heat<2:
		heat+=1
		zone=(zone+1)%4
		begin()
	else: menu()

func braking():
	return held and not struck and timer-pressed_at>=HOLD_TIME

func strike(side):
	var b=fleet[0]
	struck=true
	if b.loading>0 or b.v<5: return
	lane_target=clampf(b.x+side*4,-9,9)
	b.vx=side*26
	for rival in fleet:
		var gap=(rival.x-b.x)*side
		if rival.out or rival.rank or rival.loading>0 or gap<=0 or gap>7 or absf(rival.d-b.d)>8: continue
		if rival.shield>0:
			tell("Blocked")
			return
		rival.immune=0
		hurt(rival,14*b.s[3]/rival.s[3])
		rival.vx=side*32
		rival.v*=.8
		b.immune=.4
		tell("Side hit!")
		return
	tell("Side dash")

func _input(e):
	if e is InputEventMouseMotion and state=="race":
		var dx=e.relative.x
		lane_target=clampf(lane_target+dx*.029,-9,9)
		if timer>=0 and (held or e.shift_pressed) and not struck:
			if timer-swipe_start>.12 or swipe_dx*dx<0:
				swipe_start=timer
				swipe_dx=0
			swipe_dx+=dx
			if absf(swipe_dx)>=85: strike(signf(swipe_dx))
		elif not held and not e.shift_pressed:
			struck=false
			swipe_dx=0
		return
	if e is InputEventMouseButton:
		if e.button_index==MOUSE_BUTTON_RIGHT and e.pressed:
			if state in ["race","paused"]: pause_race()
			elif state=="results": menu()
			return
		if e.button_index!=MOUSE_BUTTON_LEFT: return
		if state=="race" and timer>=0:
			if e.pressed:
				held=true
				struck=false
				pressed_at=timer
				swipe_start=timer
				swipe_dx=0
			elif held:
				if not struck and not braking():
					if fleet[0].item: fire(fleet[0])
					else: ability(fleet[0])
				held=false
				struck=false
			return
		if not e.pressed: return
		if state=="paused": menu()
		elif state=="results": next_result()
		elif state=="menu":
			var p=e.position
			if p.x<480 and p.y>=210 and p.y<540:
				row=int((p.y-210)/66)
				change(-1 if p.x<110 else 1)
			elif p.x<480 and p.y>565: start()
	if e is InputEventKey and e.keycode==KEY_ESCAPE and e.pressed and not e.echo:
		if state in ["race","paused"]: pause_race()
		elif state=="results": menu()

func start():
	heat=0
	totals=[0,0,0,0,0,0,0,0]
	hero.queue_free()
	hero=null
	begin()

func begin():
	for b in fleet: b.node.queue_free()
	fleet.clear()
	track()
	state="race"
	timer=-3
	capture(true)
	lane_target=-3
	boarded=[0,0,0,0,0,0]
	busy.clear()
	flash=0
	finishers=0
	arrivals=[]
	cut=[]
	total_distance=road.length*(2 if mode==2 else 1)
	for i in 12: arrivals.append(0)
	for i in 8:
		var kind=posmod(bus+i,4)
		var node=models[kind].instantiate()
		add_child(node)
		var b=dict_bus(i,kind,node)
		fleet.append(b)
		pose(b)
	standings=fleet.duplicate()
	standings.sort_custom(better)

func dict_bus(i,t,node):
	return {"id":i,"t":t,"pilot":driver if i==0 else i%4,"node":node,"s":SPEC[t],
		"d":-floori((7-i)/2.0)*11.0,"x":-3.0 if i%2==0 else 3.0,"v":0.0,"vx":0.0,
		"loading":0.0,"resume":0.0,"hp":float(SPEC[t][4]),"riders":0,"rating":100.0,"stop":0,"rank":0,
		"out":false,"cd":0.0,"boost":0.0,"shield":0.0,"item":false,"immune":0.0,"points":0}

func pose(b):
	b.node.transform=road.frame(b.d).translated_local(Vector3(b.x,0,0)).rotated_local(Vector3.UP,-b.vx*.012).rotated_local(Vector3.BACK,-b.vx*.005)

func tell(msg):
	notice=msg
	flash=1.4

func hurt(b,damage):
	if b.shield>0 or b.out or b.rank or b.immune>0: return
	b.immune=.92
	var hit=damage*(.75 if b.pilot==2 else 1.0)
	b.hp-=hit
	b.rating=maxf(0,b.rating-hit*.46)
	var lost=mini(b.riders,int(hit/6))
	b.riders-=lost
	if b.id==0: tell("−%d HP     −%d riders"%[ceili(hit),lost])
	if b.hp<=0:
		b.out=true
		b.node.hide()
		var burst=CPUParticles3D.new()
		burst.mesh=BoxMesh.new()
		burst.amount=48
		burst.explosiveness=1
		burst.one_shot=true
		burst.initial_velocity_min=5
		burst.initial_velocity_max=16
		burst.spread=90
		burst.color=Color.ORANGE_RED
		road.add_child(burst)
		burst.position=b.node.position
		burst.emitting=true

func ability(b):
	if b.cd>0 or b.out or b.rank: return
	b.cd=9
	match b.t:
		0: b.boost=2.5
		1: b.hp=minf(b.hp+23,b.s[4])
		2: b.shield=4
		3:
			for a in fleet:
				if a!=b and absf(a.d-b.d)<45:
					hurt(a,12)
					a.v*=.67
	if b.id==0: tell(POWER[b.t])

func fire(b):
	if not b.item or b.out or b.rank: return
	var target=null
	for a in fleet:
		if a==b or a.out or a.rank or absf(a.d-b.d)>95: continue
		if target==null or absf(a.d-b.d)<absf(target.d-b.d): target=a
	if target:
		b.item=false
		hurt(target,12)
		if target.shield<=0: target.v*=.76
		if b.id==0: tell("Pulse → "+NAMES[target.t])
	elif b.id==0: tell("No target within 95 m")

func drive(b,dt):
	var ai=b.id!=0 or demo
	if b.loading>0:
		b.loading=maxf(0,b.loading-dt)
		if b.loading==0: b.v=b.resume
		return
	var brake=not ai and braking()
	var steer=clampf((lane_target-b.x)*.45,-1,1)
	if ai:
		var lane=7*sin(b.d*.012+b.id*2.4)
		for item in road.items:
			if item[2].visible and item[0]>b.d and item[0]-b.d<75 and absf(b.x-item[1])<3:
				lane=item[1]
		if mode!=2 and b.stop<6 and road.length*(b.stop+1)/7-b.d<125:
			lane=0 if b.riders>=b.s[5] else (-6 if (b.id+b.stop)%2 else 6)
		steer=clampf((lane-b.x)*.32,-1,1)
		if timer>2+b.id*.37:
			if b.t!=1 or b.hp<70: ability(b)
			if mode!=3 and b.id%2==1: fire(b)
	for field in ["cd","boost","shield","immune"]: b[field]=maxf(0,b[field]-dt)
	var top=b.s[0]*(1.08 if b.pilot==0 else 1.0)*(1.3 if b.boost>0 else 1.0)
	if ai: top*=clampf(.91+(fleet[0].d-b.d)*.00045,.86,1.04)
	var accel=b.s[1]*(1.2 if b.pilot==3 else 1.0)
	b.v=move_toward(b.v,0.0 if brake else top,dt*(47 if brake else accel))
	var drift=road.frame(b.d).basis.x.dot(road.frame(b.d+14).basis.z)*b.v*1.4
	b.vx=lerpf(b.vx,steer*b.s[2]*(1.15 if b.pilot==1 else 1.0)*minf(1,b.v/14)+drift,dt*6)
	b.x+=b.vx*dt
	if absf(b.x)>9.7:
		b.x=signf(b.x)*9.65
		b.vx=-signf(b.x)*5
		if b.immune<=0:
			hurt(b,3)
			b.v*=.9
	b.d+=b.v*dt
	pose(b)
	if b.out: return
	for item in road.items:
		if item[2].visible and not b.item and absf(b.d-item[0])<3 and absf(b.x-item[1])<2.4:
			item[2].hide()
			b.item=true
	if b.stop<6 and b.d>=road.length*(b.stop+1)/7:
		var index=b.stop
		arrivals[index]+=1
		b.stop+=1
		if mode!=2 and b.riders<b.s[5]:
			var bay=index*2+int(b.x>0)
			if absf(absf(b.x)-6)<=2.9 and busy.get(bay,0.0)<=timer:
				var gain=mini(b.s[5]-b.riders,[10,8,6,5,4,3,2,1][boarded[index]])
				boarded[index]+=1
				b.riders+=gain
				b.loading=.45
				busy[bay]=timer+b.loading
				b.resume=b.v
				b.v=0
				b.vx=0
				if b.id==0: tell("+%d riders    •    Stop %d/6"%[gain,b.stop])
			elif mode==3:
				b.rating=maxf(0,b.rating-12)
	if b.d>=total_distance:
		finishers+=1
		b.rank=finishers
		b.node.hide()
		b.points=BONUS[b.rank-1]+b.riders*2
		if mode==3: b.points=roundi(b.rating)

func better(a,b):
	if a.out!=b.out: return b.out
	if a.rank and b.rank:
		return a.points>b.points if a.points!=b.points else a.rank<b.rank
	if a.rank or b.rank: return a.rank>0
	return a.d>b.d

func tick(dt):
	timer+=dt
	flash-=dt
	if timer<0: return
	advance_field(dt)
	if fleet[0].rank or fleet[0].out:
		for i in 3600:
			if fleet.all(func(r): return r.out or r.rank): break
			timer+=1.0/60
			advance_field(1.0/60)
		standings.sort_custom(better)
		for b in fleet: totals[b.id]+=b.points
		if mode==4: standings.sort_custom(func(a,b): return totals[a.id]>totals[b.id])
		state="results"
		capture(false)

func advance_field(dt):
	for b in fleet:
		if not b.out and not b.rank: drive(b,dt)
	for a in fleet:
		if a.out or a.rank: continue
		for b in fleet:
			if b.id<=a.id or b.out or b.rank: continue
			if a.loading>0 or b.loading>0: continue
			if absf(a.x-b.x)<3 and absf(a.d-b.d)<8:
				var side=1 if a.x>b.x else -1
				a.vx=side*10/a.s[3]
				b.vx=-side*10/b.s[3]
				hurt(a,3*b.s[3])
				hurt(b,3*a.s[3])
	standings.sort_custom(better)
	if mode==1:
		for gate in [3,5]:
			if gate in cut or arrivals[gate-1]<4: continue
			cut.append(gate)
			var alive=fleet.filter(func(b): return not b.out and not b.rank)
			alive.sort_custom(func(a,b): return a.d+10*a.riders>b.d+10*b.riders)
			for j in range(9-gate,alive.size()):
				alive[j].out=true
				alive[j].node.hide()
			tell("Knockout   •   %d remain"%mini(9-gate,alive.size()))

func _physics_process(dt):
	if state=="race": tick(dt)

func _process(dt):
	clock+=dt
	if state=="menu":
		var f=hero.transform
		cam.position=f*Vector3(8+sin(clock*.55),3.1,-11)
		cam.look_at(f*Vector3(3.35,1.25,1))
		cam.fov=43
	else:
		var b=fleet[0]
		var f=road.frame(b.d)
		cam.position=f*Vector3(b.x*.86,6.3,12.4)
		cam.look_at(f*Vector3(b.x*.76,1.15,-10))
		cam.fov=65+b.v*.18
		for i in road.bays.size():
			road.bays[i].material_override.albedo_color=Color("ff3344") if busy.get(i,-4)>timer else Color("21ed87")
		for rival in fleet:
			if rival.id and not rival.out and not rival.rank:
				rival.node.visible=not (b.d-rival.d>4 and b.d-rival.d<18 and absf(rival.x-b.x)<3.6)
		for item in road.items:
			if item[2].visible: item[2].rotate_y(dt*2)
	ui.queue_redraw()
