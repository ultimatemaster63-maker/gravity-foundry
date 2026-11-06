import bpy, math
from mathutils import Vector
from pathlib import Path
out=Path(r'C:\Users\User\Downloads\atlas-work')
# Run after opening the working copy in Blender.
# Retain presentation setup and materials, rebuild asset as a coherent load frame.
for o in list(bpy.data.objects):
 if o.type in {'MESH','EMPTY'} and o.name != 'Render floor': bpy.data.objects.remove(o,do_unlink=True)
S=bpy.data.materials['Cast graphite steel']; E=bpy.data.materials['Machined steel']; C=bpy.data.materials['Conductive copper']; W=bpy.data.materials['Warm ceramic shielding']; O=bpy.data.materials['Reclamation orange']; J=bpy.data.materials['Contained field contacts']; R=bpy.data.materials['Insulated flexible joints']
root=bpy.data.objects.new('ATLAS V4 - connected exoframe',None); bpy.context.collection.objects.link(root)
parts=[]
def finish(o,n,m,bev=.035):
 o.name=n; o.data.materials.append(m); o.parent=root; parts.append(o)
 if bev:
  mod=o.modifiers.new('Edge radii','BEVEL'); mod.width=bev; mod.segments=3
  o.modifiers.new('Weighted normals','WEIGHTED_NORMAL')
 return o
def box(n,p,s,m,bev=.04):
 bpy.ops.mesh.primitive_cube_add(size=1,location=p); o=bpy.context.object; o.dimensions=s; bpy.ops.object.transform_apply(location=False,rotation=False,scale=True); return finish(o,n,m,bev)
def rod(n,a,b,r,m):
 a,b=Vector(a),Vector(b); bpy.ops.mesh.primitive_cylinder_add(vertices=24,radius=r,depth=(b-a).length,location=(a+b)/2); o=bpy.context.object; o.rotation_euler=(b-a).to_track_quat('Z','Y').to_euler(); return finish(o,n,m,.018)
def beam(n,a,b,w,d,m):
 a,b=Vector(a),Vector(b); o=box(n,(a+b)/2,(w,d,(b-a).length),m,.055); o.rotation_euler=(b-a).to_track_quat('Z','Y').to_euler(); return o
def ring(n,loc,major,minor,m,rot=(math.pi/2,0,0)):
 bpy.ops.mesh.primitive_torus_add(major_segments=48,minor_segments=10,location=loc,major_radius=major,minor_radius=minor);o=bpy.context.object;o.rotation_euler=rot; return finish(o,n,m,0)
# The central frame stands behind a full-height, open front pilot volume.
for s in (-1,1):
 beam('Main dorsal load rail',(s*.57,.60,.36),(s*.72,.60,3.08),.25,.32,S)
 beam('Shoulder yoke - continuous load path',(s*.65,.60,2.85),(s*1.70,.20,3.05),.40,.48,S)
 beam('Lower hip frame',(s*.48,.58,.62),(s*1.05,.12,.58),.30,.32,E)
 beam('Cavity side upright',(s*.82,.03,.75),(s*.93,.03,2.67),.17,.22,E)
 beam('Cavity upper brace',(s*.93,.03,2.67),(s*1.63,.20,3.05),.18,.22,E)
 for z in (1.15,1.50,1.85,2.2):
  box('Overlapping lateral rib',(s*.87,-.05,z),(.36,.42,.18),W)
  rod('Rib mounting pin',(s*.68,.4,z),(s*.87,.02,z),.065,C)
box('Shoulder crossmember',(0,.60,3.02),(1.52,.44,.32),S)
box('Pelvic frame crossmember',(0,.56,.52),(1.22,.46,.30),S)
box('Reactor backbone',(0,.85,1.85),(.72,.48,1.83),S,.09)
for z in (1.13,1.40,1.67,1.94,2.21,2.48):
 box('Articulated spine vertebra',(0,1.13,z),(.82,.24,.16),E)
for s in (-1,1):
 for z in (1.25,1.64,2.03,2.42):
  box('Reactor copper heat fin',(s*.55,1.04,z),(.35,.43,.09),C,.015)
# Rear-facing field core: concentric capture rings and magnetic poles.
rod('Reactor core housing',(0,1.09,1.80),(0,1.38,1.80),.47,R)
rod('Reactor luminous field',(0,1.39,1.80),(0,1.44,1.80),.34,J)
ring('Reactor containment ring',(0,1.46,1.80),.46,.065,C)
ring('Reactor inner ring',(0,1.48,1.80),.25,.035,W)
for s in (-1,1):
 box('Reactor pole block',(s*.56,1.31,1.80),(.25,.34,.50),S)
 rod('Pole connection',(s*.37,1.46,1.80),(s*.60,1.46,1.80),.075,C)
# Oversized arms: bearing centers, physical links, piston anchors and wrist assemblies.
for s in (-1,1):
 shoulder=(s*1.70,.20,3.04); elbow=(s*2.48,.15,1.98); wrist=(s*2.63,.05,.83)
 rod('Shoulder bearing axle',(s*1.70,-.35,3.04),(s*1.70,.68,3.04),.46,E)
 rod('Shoulder stator',(s*1.70,-.43,3.04),(s*1.70,-.34,3.04),.34,C)
 box('Shoulder main casting',(s*1.70,.15,3.34),(1.12,1.04,.43),S,.13)
 box('Shoulder top armour',(s*1.70,.10,3.58),(.91,.85,.14),O,.045)
 box('Shoulder ceramic crown',(s*1.70,-.02,3.68),(.70,.56,.12),W)
 beam('Upper load arm',shoulder,elbow,.58,.70,S)
 beam('Upper arm layered armour',(s*1.85,-.26,2.90),(s*2.33,-.26,2.14),.38,.14,O)
 rod('Elbow axle',(s*2.48,-.39,1.98),(s*2.48,.56,1.98),.34,E)
 rod('Elbow collar',(s*2.48,-.48,1.98),(s*2.48,-.39,1.98),.24,C)
 beam('Forearm structural casting',elbow,wrist,.64,.70,S)
 beam('Forearm outer armour',(s*2.79,.02,1.88),(s*2.90,.02,.94),.20,.76,W)
 for z in (1.04,1.20,1.36,1.52,1.68): box('Forearm coil winding',(s*2.58,-.40,z),(.57,.15,.08),C,.015)
 for y in (-.48,.52):
  rod('Elbow actuator barrel',(s*1.84,y,2.87),(s*2.16,y,2.46),.105,S)
  rod('Elbow actuator ram',(s*2.16,y,2.46),(s*2.48,y,2.04),.065,E)
  rod('Wrist guide',(s*2.40,y,1.76),(s*2.54,y,.90),.07,E)
 rod('Wrist bearing',(s*2.63,-.4,.83),(s*2.63,.43,.83),.27,E)
 box('Manipulator palm',(s*2.63,0,.55),(.72,.78,.49),S,.10)
 for j in (-1,1):
  x=s*2.63+j*.37
  beam('Magnetic finger proximal',(x,-.02,.49),(x+j*.12,-.08,.10),.20,.45,E)
  beam('Magnetic finger distal',(x+j*.12,-.08,.10),(x+j*.02,-.13,-.17),.20,.42,S)
  box('Field contact',(x+j*.02,-.37,-.15),(.20,.12,.19),J)
 # bolts and pistons connect shoulders to the rear load rails.
 rod('Yoke to shoulder pivot',(s*1.24,.47,2.85),(s*1.70,.47,3.04),.16,E)
 rod('Shoulder counterbrace',(s*.76,.68,2.32),(s*1.66,.48,2.88),.12,C)
bpy.context.view_layer.update()
for contact in [o for o in parts if o.name.startswith('Field contact')]:
 tip=min([o for o in parts if o.name.startswith('Magnetic finger distal')],key=lambda o:(o.matrix_world.translation-contact.matrix_world.translation).length)
 contact.location=tip.location+Vector((0,-.10,-.08))
# Operator reference approximates 5.5 Roblox studs (1 stud = .28 m), 1.54m tall.
# Reference is in its own collection and excluded from the exported asset.
ref=bpy.data.collections.new('R15 scale reference - not exported'); bpy.context.scene.collection.children.link(ref)
def refbox(n,p,s):
 bpy.ops.mesh.primitive_cube_add(size=1,location=p);o=bpy.context.object;o.name=n;o.dimensions=s;bpy.ops.object.transform_apply(location=False,rotation=False,scale=True);o.data.materials.append(W)
 for c in list(o.users_collection): c.objects.unlink(o)
 ref.objects.link(o)
refbox('R15 torso',(0,-.12,1.65),(.54,.30,.60));refbox('R15 head',(0,-.12,2.13),(.29,.29,.29))
for s in (-1,1):
 refbox('R15 arm',(s*.39,-.12,1.60),(.20,.23,.64));refbox('R15 leg',(s*.15,-.12,.96),(.23,.26,.78))
# render with reference, export model only
scene=bpy.context.scene; scene.render.engine='CYCLES'; scene.cycles.samples=16; scene.render.resolution_x=1200;scene.render.resolution_y=1200;scene.render.resolution_percentage=100
scene.render.image_settings.file_format='PNG';scene.camera.data.type='ORTHO';scene.camera.data.ortho_scale=7.8
cam=scene.camera; target=Vector((0,.15,1.65))
for name,pos in [('front',(0,-11,4.2)),('rear',(0,11,4.2)),('side',(11,0,3.6)),('three-quarter',(8,-10,6))]:
 cam.location=pos;cam.rotation_euler=(target-cam.location).to_track_quat('-Z','Y').to_euler();scene.render.filepath=str(out/('Atlas-V4-'+name+'.png'));bpy.ops.render.render(write_still=True)
bpy.ops.wm.save_as_mainfile(filepath=str(out/'Tidemark-Atlas-v4.blend'))
bpy.ops.object.select_all(action='DESELECT')
for o in parts: o.select_set(True)
root.select_set(True)
bpy.ops.export_scene.gltf(filepath=str(out/'Tidemark-Atlas-v4.glb'),export_format='GLB',use_selection=True,export_apply=True)


