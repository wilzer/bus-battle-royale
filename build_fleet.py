"""Run blender -b --factory-startup -P build_fleet.py"""
import bpy, math, os
b=bpy.ops
def mat(name,h):
    m=bpy.data.materials.new(name)
    m.diffuse_color=tuple((x/255)**2.2 for x in bytes.fromhex(h))+(1,)
    m.metallic=.22
    m.roughness=.34
    m.use_nodes=True
    m.node_tree.nodes.get("Principled BSDF").inputs["Base Color"].default_value=m.diffuse_color
    return m
black,glass,white,red,steel=[mat(str(i),h) for i,h in enumerate(['121830','183956','f5fcff','ff2244','526883'])]
def part(x,y,z,w,l,h,m,r=.03,wheel=False):
    if wheel: b.mesh.primitive_cylinder_add(vertices=20,radius=.5,depth=1,rotation=(0,math.pi/2,0))
    else: b.mesh.primitive_cube_add(size=1)
    o=bpy.context.object
    o.location=(x,y,z)
    o.dimensions=(h,l,w) if wheel else (w,l,h)
    b.object.transform_apply(location=False,rotation=True,scale=True)
    o.data.materials.append(m)
    if r:
        mod=o.modifiers.new('Edge','BEVEL')
        mod.width=r
        mod.segments=2
    return o
for i,hue in enumerate(['ff303a','26f576','178aff','ffa800']):
    b.object.select_all(action='SELECT')
    b.object.delete()
    paint=mat('Paint',hue)
    L=[4.1,3.6,4.3,4.6][i]
    H=[3,3.15,3.35,3.55][i]
    part(0,0,1.0,2.84,L*2,1.42,paint,.18)
    part(0,0,2,2.76,L*2-.09,2*(H-2),glass,.15)
    part(0,0,H,2.88,L*2,.27,paint,.11)
    part(0,0,H+.21,1.7,3,.22,steel,.07)
    for k in range(6): part(0,k*.36-1,H+.33,1.4,.16,.04,black)
    for s in [-1,1]:
        for k in range(7): part(s*1.378,(k-3)*(L-.22)/3,2.28,.06,.13,H-1.55,black)
        part(s*1.42,0,1.46,.04,2*L-.4,.13,white)
        for k in range(i+1): part(s*1.44,.45-k*.36,.99,.05,.21,.78,white).rotation_euler.x=-.42
        part(s*1.58,L-.52,2.25,.36,.22,.55,black,.08)
        part(0,s*L,.54,2.87,.19,.4,black,.08)
        part(0,s*L,2.67+(H-3),1.88,.13,.37,black)
        part(0,s*(L+.07),2.67+(H-3),1.42,.04,.11,white if s==1 else red)
        for t in [-1,1]:
            part(t*.99,s*L,1.11,.68,.18,.32,black)
            part(t*.99,s*(L+.1),1.11,.54,.05,.17,white if s==1 else red)
        for k in range(4):part(0,s*(L+.03),.83+k*.135,1.11,.08,.073,black)
        for y in ([L-1.55,-L+1.25,-L+2.56] if i==3 else [L-1.55,-L+1.55]):
            for x,d,m in [(1.39,1.27,black),(1.61,.81,steel),(1.65,.49,paint),(1.68,.24,black)]:
                part(s*x,y,.64,.44 if x<1.4 else .07,d,d,m,.025,True)
        if i==0:part(s,-L+.4,H+.38,.13,.46,.58,black)
        if i==1:part(s*1.4,-L+.7,H,.12,1,.84,paint)
        if i==2:part(s*.86,0,H+.32,.36,4,.45,white)
        if i==3:part(s*1.46,0,1.26,.12,2*L,.26,steel)
    if i==0:part(0,-L+.36,H+.68,3.28,.86,.15,black)
    b.object.select_all(action='SELECT')
    b.object.join()
    bpy.context.scene.cursor.location=(0,0,0)
    b.object.origin_set(type='ORIGIN_CURSOR')
    b.object.transform_apply(location=True,rotation=True,scale=True)
    b.export_scene.gltf(filepath=os.path.join(os.path.dirname(__file__),'models',str(i)+'.glb'),export_apply=True)
