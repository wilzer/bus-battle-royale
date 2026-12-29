extends Node3D

var curve = Curve3D.new()
var length: float
var batches = {}
var items = []
var gates = []
var closed: bool

func frame(d):
	return curve.sample_baked_with_rotation(fposmod(d,length) if closed else clampf(d+60,0,length+120),true)

func block(f,p,size,tint):
	if not batches.has(tint):
		batches[tint]=[]
	batches[tint].append(f*Transform3D(Basis.from_scale(size),p))

var bays=[]

func build(zone,loop,passengers):
	closed=loop
	var rng=RandomNumberGenerator.new()
	rng.seed=421+zone
	for i in range(601):
		var a=i*TAU/600
		var z=i*4.0
		var p=Vector3(310*cos(a)+52*sin(3*a+zone),5*sin(4*a),360*sin(a))
		if not loop:
			p=Vector3(72*sin(z*.009+zone)+20*sin(z*.024),6*sin(z*.014),-z)
		curve.add_point(p)
	length=curve.get_baked_length()-(0 if loop else 120)
	var n=ceili(length/5)
	var step=length/n
	for i in range(-10 if not loop else 0,n+(11 if not loop else 0)):
		var f=frame(step*i)
		block(f,Vector3(0,-.51,0),Vector3(24,1,step+1.7),"353951")
		for side in [-1,1]:
			var x=side*11.8
			block(f,Vector3(x,.45,0),Vector3(.65,1,step+.85),"ff4857" if i%4<2 else "ffffff")
			block(f,Vector3(x*.93,.024,0),Vector3(.21,.05,step+.8),"ffcd38")
			if i%2==0:
				block(f,Vector3(side*5,.03,0),Vector3(.19,.04,4),"eeeeff")
			if i%8==0:
				block(f,Vector3(x,4,0),Vector3(.25,8,.25),"192645")
				block(f,Vector3(x*.88,8,0),Vector3(3,.24,.62),"ffffff")
			if zone==3 and side==1: continue
			if zone==0 and i%5==0:
				var h=rng.randi_range(4,16)
				var bx=side*rng.randf_range(32,47)
				block(f,Vector3(bx,h*2-8,0),Vector3(18,h*4+16,18),["48649a","615399","395183"][h%3])
				for j in h:
					block(f,Vector3(bx-side*9,j*4+2,0),Vector3(.3,1.7,16),"90deff" if j%3 else "ffd685")
			elif i%3==0:
				var tx=side*rng.randf_range(16,25)
				var ht=rng.randf_range(5,13)
				block(f,Vector3(tx,0,0),Vector3(1,ht*2,1),"684559")
				for j in 3:
					var w=(7-j*1.9) if zone==2 else (9-j)
					block(f,Vector3(tx,ht+j*2,0),Vector3(w,3,w),["126661","11aa75","6fd458"][j])
	block(Transform3D.IDENTITY,Vector3(0,-14,-900),Vector3(6000,8,6000),["374868","28895a","478658","16c1df"][zone])
	for i in 7:
		var f=frame(length*(i+1)/7)
		if i<6 and passengers:
			for side in [-6,6]:
				var bay=MeshInstance3D.new()
				bay.mesh=BoxMesh.new()
				bay.mesh.size=Vector3(5.8,.04,12)
				bay.material_override=StandardMaterial3D.new()
				bay.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
				bay.transform=f.translated_local(Vector3(side,.13,3))
				add_child(bay)
				bays.append(bay)
		var ink="ffda24" if i<6 else "ffffff"
		if passengers or i==6:
			for s in [-11,11]:
				block(f,Vector3(s,4,0),Vector3(.85,8,1),ink)
			block(f,Vector3(0,8,0),Vector3(23,2.2,1),"141931")
			block(f,Vector3(0,6.85,0),Vector3(23,.24,1),ink)
			block(f,Vector3(0,.055,0),Vector3(22,.03,.66),ink)
			var label=Label3D.new()
			label.text="STOP   0%d   ▼" % (i+1) if i<6 else "F I N I S H"
			label.font_size=96
			label.pixel_size=.018
			label.modulate=Color(ink)
			label.transform=f.translated_local(Vector3(0,8,.53))
			add_child(label)
			gates.append(label)
		for lane in [-6,0,6]:
			var m=MeshInstance3D.new()
			m.mesh=BoxMesh.new()
			m.mesh.size=Vector3.ONE*1.65
			m.material_override=StandardMaterial3D.new()
			m.material_override.albedo_color=Color("00ffef")
			m.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
			var d=length*(i+.5)/7
			m.transform=frame(d).translated_local(Vector3(lane,1.75,0)).rotated_local(Vector3.RIGHT,.7)
			add_child(m)
			items.append([d,lane,m])
	for tint in batches:
		var group=MultiMeshInstance3D.new()
		var mesh=MultiMesh.new()
		mesh.transform_format=MultiMesh.TRANSFORM_3D
		mesh.mesh=BoxMesh.new()
		mesh.mesh.material=StandardMaterial3D.new()
		mesh.mesh.material.albedo_color=Color(tint)
		mesh.instance_count=batches[tint].size()
		for j in mesh.instance_count:
			mesh.set_instance_transform(j,batches[tint][j])
		group.multimesh=mesh
		add_child(group)
	batches.clear()
