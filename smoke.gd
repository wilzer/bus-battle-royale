extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.demo=true
	if "--shots" in OS.get_cmdline_user_args():
		for i in 2:
			await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("/tmp/bus%d.png"%i)
			if i==0: g.start()
		quit()
		return
	for mode in 5:
		g.mode=mode
		g.loop=mode==2
		g.bus=mode%4
		g.zone=mode%4
		g.start()
		for heat in (3 if mode==4 else 1):
			if heat:
				g.heat=heat
				g.zone=(g.zone+1)%4
				g.begin()
			for i in 7200:
				g.tick(1.0/60)
				if g.state=="results": break
			print(mode," ",heat," ",g.timer," ",g.finishers," ",g.totals)
			if g.state!="results" or g.finishers==0:
				quit(1)
				return
			if mode==1 and (g.finishers>4 or g.cut.size()!=2):
				quit(1)
				return
		g.menu()
		await process_frame
	quit()
