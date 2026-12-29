extends Control

const NIGHT=Color("091329")
const GOLD=Color("ffdd32")
const ICE=Color("acbfdb")
var font=SystemFont.new()
@onready var g=get_parent()

func _ready():
	font.font_names=["Arial Black","Helvetica Neue","Arial"]
	font.font_weight=900

func bar(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),c)

func txt(s,x,y,n,c=Color.WHITE):
	draw_string(font,Vector2(x,y),str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,n,c)

func banner(s,y):
	bar(390,y-52,500,76,NIGHT)
	draw_string(font,Vector2(390,y),s,HORIZONTAL_ALIGNMENT_CENTER,500,36,GOLD)

func _draw():
	if g.state=="menu":
		draw_colored_polygon(PackedVector2Array([Vector2.ZERO,Vector2(550,0),Vector2(461,720),Vector2(0,720)]),NIGHT)
		draw_line(Vector2(550,0),Vector2(461,720),GOLD,6)
		draw_set_transform(Vector2(50,0),-.045)
		txt("BUS BATTLE",0,98,60)
		txt("ROYALE",0,177,91,GOLD)
		draw_set_transform(Vector2.ZERO)
		var values=[g.MODES[g.mode],g.ZONES[g.zone],"Circuit" if g.loop else "Point to point",g.NAMES[g.bus],g.DRIVERS[g.driver]]
		for i in 5:
			var y=210+i*66
			var selected=i==g.row
			bar(46,y,397,58,Color("243858") if selected else Color("121f38"))
			if selected: bar(46,y,5,58,GOLD)
			txt(["MODE","TRACK","LAYOUT","BUS","DRIVER"][i],66,y+19,12,GOLD if selected else ICE)
			txt(values[i],65,y+46,22)
			txt("‹    ›",377,y+39,23,GOLD if selected else ICE)
		bar(46,570,397,65,GOLD)
		txt("START RACE       →",68,614,31,NIGHT)
		txt("Click a row to change     •     Click Start",48,675,15,ICE)
		bar(605,40,635,53,NIGHT)
		txt(g.RULES[g.mode],627,75,21)
		bar(552,545,688,143,NIGHT)
		var color=Color(g.COLORS[g.bus])
		bar(552,545,688,6,color)
		txt(g.NAMES[g.bus],573,603,36,color)
		txt(g.POWER[g.bus],574,635,19)
		txt("%d seats"%g.SPEC[g.bus][5],574,664,17,ICE)
		for i in 5:
			txt(["SPEED","ACCEL","CONTROL","MASS","ARMOR"][i],808,579+21*i,13,ICE)
			bar(910,569+21*i,287,10,Color("273654"))
			bar(910,569+21*i,287*g.SPEC[g.bus][i]/[82.,29.,21.,1.6,145.][i],10,color)
		return
	var b=g.fleet[0]
	if g.state=="results":
		bar(0,0,1280,720,Color("cc08112a"))
		txt("GRAND PRIX   %d / 3"%(g.heat+1) if g.mode==4 else g.MODES[g.mode].to_upper(),240,85,34,GOLD)
		txt("RETIRED" if b.out else ("VICTORY" if g.standings[0]==b else "FINISHED"),240,148,55)
		txt("RACER                                    FINISH       RIDERS       SCORE        TOTAL",245,205,18,ICE)
		for i in 8:
			var a=g.standings[i]
			var y=245+i*46
			bar(234,y-28,810,41,Color("304565") if a.id else Color("665220"))
			txt("%d   %s   %s"%[i+1,g.NAMES[a.t],"YOU" if not a.id else "#%02d"%(a.id+1)],246,y,20,Color(g.COLORS[a.t]) if a.id else GOLD)
			for j in 4: txt(["OUT" if a.out else a.rank,a.riders,a.points,g.totals[a.id]][j],568+j*127,y,20)
		txt("Click    Next race" if g.mode==4 and g.heat<2 else "Click    Main menu",240,665,24,GOLD)
		return
	bar(22,22,278,133,NIGHT)
	txt("%d / 8"%(g.standings.find(b)+1),39,77,43,GOLD)
	txt("HP   %d"%maxi(0,ceili(b.hp)),178,70,21)
	txt("LAP  %d / 2"%(1+int(b.d>=g.road.length)) if g.mode==2 else "RIDERS   %d / %d"%[b.riders,b.s[5]],41,110,21)
	txt("RATING   %d"%b.rating if g.mode==3 else ("STOP   %d / 6"%b.stop if g.mode!=2 else "CIRCUIT"),41,139,18,ICE)
	bar(984,22,274,109,NIGHT)
	txt(("Power   " if b.item else "Tap   ")+(g.POWER[b.t] if b.cd<=0 else "%.1f s"%b.cd),1000,55,18,GOLD)
	txt("Tap   Pulse" if b.item else "Cyan cube = Pulse",1000,87,17)
	txt("Shield active" if b.shield>0 else g.ZONES[g.zone],1000,114,15,ICE)
	bar(380,40,520,7,NIGHT)
	for a in g.fleet:
		if not a.out: draw_circle(Vector2(380+520*maxf(a.d,0)/g.total_distance,43),6 if a.id else 10,Color.WHITE if a.id else GOLD)
	bar(0,654,1280,66,NIGHT)
	txt("Mouse   Steer     Tap   Use     Hold   Brake     Hold + flick   Strike     Right click   Pause",31,695,19)
	txt("%03d km/h"%int(b.v*3.6),1045,700,33,GOLD)
	if g.mode!=2 and b.stop<6 and b.riders<b.s[5]:
		var distance=g.road.length*(b.stop+1)/7-b.d
		if distance<190:
			bar(424,72,432,50,NIGHT)
			txt("Green bays   •   %d m"%ceili(distance),514,105,22)
			for side in 2:
				var open=g.busy.get(b.stop*2+side,-4)<=g.timer
				bar(439+side*363,85,36,24,Color("21ed87") if open else Color("ff3344"))
				if absf(b.x-(-6 if side==0 else 6))<=2.9:
					bar(439+side*363,112,36,4,Color.WHITE)
	if g.mode==1: txt("CUTS   3 / 5",40,186,18,GOLD)
	if b.loading>0: banner("Boarding…",203)
	elif g.braking(): banner("Braking",203)
	elif g.flash>0: banner(g.notice,203)
	if g.timer<0: banner(str(ceili(-g.timer)),315)
	if g.state=="paused": banner("Right resume / Left exit",337)
