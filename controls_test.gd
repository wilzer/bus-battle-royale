extends SceneTree

func _initialize():
	run.call_deferred()

func click(g,down):
	var event=InputEventMouseButton.new()
	event.button_index=MOUSE_BUTTON_LEFT
	event.pressed=down
	g._input(event)

func run():
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.start()
	g.timer=1
	var b=g.fleet[0]
	var rival=g.fleet[1]
	g.drive(b,.016)
	assert(b.v>0)
	b.v=45
	click(g,true)
	g.timer+=.25
	g.drive(b,.016)
	assert(b.v<45)
	click(g,false)
	assert(b.cd==0)
	b.item=true
	click(g,true)
	var motion=InputEventMouseMotion.new()
	motion.relative=Vector2(100,0)
	g._input(motion)
	click(g,false)
	assert(b.item and rival.hp<rival.s[4] and b.vx>0)
	click(g,true)
	click(g,false)
	assert(not b.item)
	click(g,true)
	click(g,false)
	assert(b.boost>0)
	b.x=-6
	b.d=g.road.length/7-.1
	g.drive(b,.016)
	assert(b.v==0 and b.riders==10)
	rival.d=b.d
	rival.x=-6
	g.drive(rival,.016)
	assert(rival.riders==0)
	for i in 30: g.drive(b,.016)
	assert(b.v>0 and b.loading==0)
	b.x=0
	b.d=g.road.length*2/7-.1
	g.drive(b,.016)
	assert(b.stop==2 and b.loading==0 and b.riders==10)
	print("Controls and boarding passed")
	quit()
