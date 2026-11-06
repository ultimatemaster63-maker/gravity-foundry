"""Original Gravity Foundry magnetic load frame. Editable procedural Blender source."""
import bpy, math, json
from mathutils import Vector
from pathlib import Path
OUT=Path(r'C:\Dev\gravity-foundry\art\tidemark-atlas')
OUT.mkdir(parents=True,exist_ok=True)
bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
def material(name,color,metal=0.7,rough=0.36,emission=0):
 m=bpy.data.materials.new(name);m.diffuse_color=(*color,1);m.use_nodes=True
 p=m.node_tree.nodes.get('Principled BSDF');p.inputs['Base Color'].default_value=(*color,1);p.inputs['Metallic'].default_value=metal;p.inputs['Roughness'].default_value=rough
 if emission:p.inputs['Emission Color'].default_value=(*color,1);p.inputs['Emission Strength'].default_value=emission
 return m
steel=material('Cast graphite steel',(0.075,0.11,0.13))
edge=material('Machined steel',(0.33,0.4,0.42),0.85,0.26)
copper=material('Conductive copper',(0.51,0.23,0.095),0.8,0.28)
ceramic=material('Warm ceramic shielding',(0.72,0.72,0.64),0.22,0.45)
orange=material('Reclamation orange',(0.56,0.16,0.065),0.45,0.39)
jade=material('Contained field contacts',(0.23,0.69,0.58),0.35,0.23,1.4)
rubber=material('Insulated flexible joints',(0.018,0.025,0.03),0.15,0.6)
asset=[]
def finish(o,name,mat,bevel=0.035):
 o.name=name;o.data.materials.append(mat)
 if bevel:
  mod=o.modifiers.new('Machined edge radius','BEVEL');mod.width=bevel;mod.segments=2
  mod=o.modifiers.new('Weighted production normals','WEIGHTED_NORMAL')
 asset.append(o);return o
def block(name,loc,scale,mat,bevel=0.035):
 bpy.ops.mesh.primitive_cube_add(size=1,location=loc);o=bpy.context.object;o.dimensions=scale;bpy.ops.object.transform_apply(location=False,rotation=False,scale=True);return finish(o,name,mat,bevel)
def rod(name,a,b,r,mat,vertices=12):
 a,b=Vector(a),Vector(b);bpy.ops.mesh.primitive_cylinder_add(vertices=vertices,radius=r,depth=(b-a).length,location=(a+b)*0.5)
 o=bpy.context.object;o.rotation_euler=(b-a).to_track_quat('Z','Y').to_euler();return finish(o,name,mat,0.018)
def link(name,a,b,width,depth,mat):
 a,b=Vector(a),Vector(b);o=block(name,(a+b)*0.5,(width,depth,(b-a).length),mat,0.06);o.rotation_euler=(b-a).to_track_quat('Z','Y').to_euler();return o
def cjaw(name,center,radius,thickness,depth,mat,start=42,end=318):
 n=28;verts=[];faces=[]
 for z in (-depth/2,depth/2):
  for r in (radius-thickness,radius):
   verts.extend([(center[0]+r*math.cos(math.radians(start+(end-start)*i/n)),center[1]+z,center[2]+r*math.sin(math.radians(start+(end-start)*i/n))) for i in range(n+1)])
 N=n+1
 for i in range(n):
  faces.extend([(i,i+1,N+i+1,N+i),(2*N+i,3*N+i,3*N+i+1,2*N+i+1),(i,2*N+i,2*N+i+1,i+1),(N+i,N+i+1,3*N+i+1,3*N+i)])
 faces.extend([(0,N,3*N,2*N),(n,2*N+n,3*N+n,N+n)])
 mesh=bpy.data.meshes.new(name);mesh.from_pydata(verts,[],faces);mesh.update();o=bpy.data.objects.new(name,mesh);bpy.context.collection.objects.link(o);return finish(o,name,mat,0.028)
def parent_keep(o,parent):
 matrix=o.matrix_world.copy();o.parent=parent;o.matrix_world=matrix
def empty(name,loc):
 o=bpy.data.objects.new(name,None);bpy.context.collection.objects.link(o);o.location=loc;return o
root=empty('TIDEMARK_ATLAS_ROOT',(0,0,0))
# Open load-bearing spine leaves the pilot visible; there is no borrowed character head.
for side in (-1,1):
 rod('Spine load rail',(side*.34,.32,.6),(side*.34,.32,2.55),.10,edge)
 link('Splayed shoulder yoke',(side*.30,.35,2.3),(side*1.25,.25,2.52),.25,.32,steel)
 link('Hip suspension strut',(side*.30,.3,1.1),(side*.72,.05,.52),.20,.20,steel)
 block('Pelvic hardpoint',(side*.63,.05,.48),(.34,.55,.38),edge)
 for i in range(4):
  block('Layered floating rib',(side*(.52+i*.035),-.22,1.9-i*.24),(.46,.26,.17),ceramic)
  rod('Rib standoff',(side*.30,.28,1.9-i*.24),(side*.62,-.05,1.9-i*.24),.055,edge)
block('Dorsal reactor cage',(0,.54,1.65),(.68,.5,1.35),steel,.10)
rod('Axial induction reactor',(0,.43,1.08),(0,.43,2.2),.23,copper,24)
for z in (1.18,1.45,1.72,1.99):
 rod('Reactor ceramic separator',(0,.43,z-.04),(0,.43,z+.04),.30,ceramic,24)
 rod('Reactor field window',(0,.43,z+.045),(0,.43,z+.075),.255,jade,24)
for side in (-1,1):
 for z in (1.3,1.7,2.1):block('Back heat-exchanger louvre',(side*.36,.85,z),(.18,.45,.10),edge,.012)
 # Entire external arm has a pivoted shoulder for the editable deployment animation.
 start_index=len(asset)
 shoulder=(side*1.24,.18,2.5);elbow=(side*2.05,.08,1.35);wrist=(side*2.04,-.15,.26)
 rod('Shoulder bearing spindle',(shoulder[0],-.18,2.5),(shoulder[0],.52,2.5),.36,edge,24)
 rod('Shoulder copper stator',(shoulder[0],-.24,2.5),(shoulder[0],-.12,2.5),.29,copper,24)
 block('Shoulder armoured hood',(side*1.35,.12,2.72),(.92,.75,.38),steel,.12)
 block('Shoulder ceramic crown',(side*1.37,-.10,2.88),(.69,.39,.14),ceramic,.05)
 link('Tapered humeral casting',shoulder,elbow,.50,.58,steel)
 link('Upper arm orange service skin',(side*1.52,-.26,2.3),(side*1.91,-.3,1.62),.34,.12,orange)
 for i in range(4):
  block('Upper arm cooling fin',(side*(1.55+i*.10),.45,2.25-i*.16),(.34,.20,.09),edge,.012)
 rod('Elbow hinge axle',(side*2.05,-.30,1.35),(side*2.05,.40,1.35),.29,edge,20)
 rod('Recessed elbow bearing',(side*2.05,-.37,1.35),(side*2.05,-.31,1.35),.19,rubber,20)
 rod('Elbow retaining cap',(side*2.05,-.41,1.35),(side*2.05,-.37,1.35),.11,copper,12)
 link('Forged forearm spine',elbow,wrist,.50,.60,steel)
 for y in (-.38,.38):
  rod('Hydraulic cylinder',(side*1.48,y,2.20),(side*1.8,y,1.70),.105,steel)
  rod('Exposed hydraulic piston',(side*1.8,y,1.70),(side*2.0,y,1.40),.065,edge)
  rod('Forearm tension guide',(side*2.25,y,1.25),(side*2.25,y,.42),.07,edge)
 # Alternating ceramic cheek armour, conductive winding and access covers.
 for i in range(6):
  block('Forearm copper lamination',(side*2.04,-.48,.49+i*.115),(.49,.16,.065),copper,.012)
 for side2 in (-1,1):
  block('Layered forearm cheek',(side*2.04+side2*.35,-.01,.85),(.16,.63,.82),ceramic,.065)
  rod('Captive service screw',(side*2.04+side2*.35,-.37,.63),(side*2.04+side2*.35,-.43,.63),.055,edge,8)
 # Large open magnetic claw; two opposed plates leave a visibly useful working space.
 center=(side*2.04,-.20,-.15)
 for y,mat in ((-.42,edge),(-.14,steel)):
  cjaw('Open reclaiming pole shoe',(center[0],y,center[2]),.68,.22,.16,mat,start=35 if side==1 else 215,end=325 if side==1 else 505)
 cjaw('Inner conductive field rail',(center[0],-.53,center[2]),.51,.055,.08,copper,start=40 if side==1 else 220,end=320 if side==1 else 500)
 for angle in (55,305):
  a=math.radians(angle if side==1 else angle+180)
  block('Contained magnetic contact',(center[0]+.52*math.cos(a),-.55,center[2]+.52*math.sin(a)),(.16,.08,.14),jade,.025)
 pivot=empty('External_arm_deploy_'+str(side),shoulder)
 for o in asset[start_index:]:parent_keep(o,pivot)
 parent_keep(pivot,root)
 for frame,angle in ((1,0),(18,side*-.10),(36,side*.035),(60,0)):
  pivot.rotation_euler[1]=angle;pivot.keyframe_insert(data_path='rotation_euler',frame=frame)
# Suspended counterweights connected by field contacts, with clean intentionally visible gaps.
for side in (-1,1):
 for i in range(3):
  block('Suspended counterweight',(side*(.72+i*.14),.65,2.13-i*.35),(.28,.35,.25),steel,.06)
  block('Counterweight contact',(side*(.72+i*.14),.45,2.13-i*.35),(.16,.04,.06),jade,.008)
for o in asset:
 if not o.parent:parent_keep(o,root)
# A neutral human-size scale silhouette, excluded from GLB export.
pilot=bpy.data.collections.new('SCALE_REFERENCE_ONLY');bpy.context.scene.collection.children.link(pilot)
ref=block('Pilot scale reference',(0,-.12,1.35),(.55,.32,.78),rubber,.09)
for col in list(ref.users_collection):col.objects.unlink(ref)
pilot.objects.link(ref);asset.remove(ref)
scene=bpy.context.scene;scene.frame_end=60;scene.render.fps=30;scene.frame_set(1)
scene.world.color=(.14,.17,.19)
floor=block('Render floor',(0,0,-1.0),(200,200,.12),material('Floor',(.07,.085,.095),.1,.5),0)
asset.remove(floor)
def area(name,pos,power,size):
 bpy.ops.object.light_add(type='AREA',location=pos);o=bpy.context.object;o.name=name;o.data.energy=power;o.data.shape='DISK';o.data.size=size;o.rotation_euler=(Vector((0,0,1))-o.location).to_track_quat('-Z','Y').to_euler()
area('Warm key',(3,-5,7),1400,5);area('Cool fill',(-5,-2,4),1100,5);area('Back rim',(1,4,6),1600,4)
bpy.ops.object.camera_add(location=(6.2,-8,4.4));cam=bpy.context.object;cam.rotation_euler=(Vector((0,0,1))-cam.location).to_track_quat('-Z','Y').to_euler();cam.data.type='ORTHO';cam.data.ortho_scale=7.5;scene.camera=cam
scene.render.engine='CYCLES';scene.cycles.samples=32;scene.render.resolution_x=1400;scene.render.resolution_y=1100;scene.render.resolution_percentage=100
bpy.ops.wm.save_as_mainfile(filepath=str(OUT/'Tidemark-Atlas.blend'))
bpy.ops.object.select_all(action='DESELECT')
for o in asset+[root]+[o for o in bpy.data.objects if o.name.startswith('External_arm_deploy')]:o.select_set(True)
bpy.ops.export_scene.gltf(filepath=str(OUT/'Tidemark-Atlas.glb'),export_format='GLB',use_selection=True,export_apply=True,export_animations=True)
scene.render.filepath=str(OUT/'Tidemark-Atlas-front.png');bpy.ops.render.render(write_still=True)
cam.location=(6,7,4.8);cam.rotation_euler=(Vector((0,0,1))-cam.location).to_track_quat('-Z','Y').to_euler();scene.render.filepath=str(OUT/'Tidemark-Atlas-back.png');bpy.ops.render.render(write_still=True)
evaluated=bpy.context.evaluated_depsgraph_get();triangles=0
for o in asset:
 mesh=o.evaluated_get(evaluated).to_mesh();mesh.calc_loop_triangles();triangles+=len(mesh.loop_triangles)
(OUT/'manifest.json').write_text(json.dumps({'name':'Tidemark Atlas','purpose':'Original aspirational magnetic load frame; not an obtainable tier','mesh_objects':len(asset),'evaluated_triangles':triangles,'editable_animation':'External_arm_deploy / 60 frames at 30fps','source_script':'create_tidemark.py','uploaded':False},indent=2))
print('TIDEMARK ASSET COMPLETE',len(asset),triangles)
