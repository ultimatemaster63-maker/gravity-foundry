import bpy
from mathutils import Vector
from pathlib import Path
out=Path(r'C:\Users\User\Downloads\atlas-work')
root=bpy.data.objects['ATLAS V4 - connected exoframe']
# Correct the field contacts so they meet the distal fingertips.
for o in bpy.data.objects:
 if o.name.startswith('Field contact'): o.location.y=-.16
# Organize real editable pivot hierarchy while preserving every part's world position.
def pivot(name,loc,parent):
 o=bpy.data.objects.new(name,None); bpy.context.scene.collection.objects.link(o); o.location=loc; o.parent=parent; o.matrix_parent_inverse=parent.matrix_world.inverted(); return o
def adopt(o,p):
 m=o.matrix_world.copy();o.parent=p;o.matrix_world=m
for s in (-1,1):
 shoulder=pivot(('Left' if s<0 else 'Right')+' shoulder pivot',(s*1.70,.20,3.04),root)
 elbow=pivot(('Left' if s<0 else 'Right')+' elbow pivot',(s*2.48,.15,1.98),shoulder)
 wrist=pivot(('Left' if s<0 else 'Right')+' wrist pivot',(s*2.63,.05,.83),elbow)
 for o in list(root.children):
  if o.type!='MESH' or o.location.x*s<1.25: continue
  name=o.name
  if any(name.startswith(x) for x in ('Manipulator palm','Magnetic finger','Field contact','Wrist bearing')): adopt(o,wrist)
  elif any(name.startswith(x) for x in ('Forearm','Elbow axle','Elbow collar','Wrist guide')): adopt(o,elbow)
  elif any(name.startswith(x) for x in ('Shoulder bearing','Shoulder stator','Shoulder main','Shoulder top','Shoulder ceramic','Upper load','Upper arm layered','Elbow actuator')): adopt(o,shoulder)
bpy.context.view_layer.update()
bpy.ops.wm.save_as_mainfile(filepath=str(out/'Tidemark-Atlas-v4.blend'))
bpy.ops.object.select_all(action='DESELECT')
for o in [root]+list(root.children_recursive):
 if o.type in {'MESH','EMPTY'}: o.select_set(True)
bpy.ops.export_scene.gltf(filepath=str(out/'Tidemark-Atlas-v4.glb'),export_format='GLB',use_selection=True,export_apply=True)
scene=bpy.context.scene; cam=scene.camera; target=Vector((0,.15,1.65))
for name,pos in [('front',(0,-11,4.2)),('rear',(0,11,4.2)),('side',(11,0,3.6)),('three-quarter',(8,-10,6))]:
 cam.location=pos;cam.rotation_euler=(target-cam.location).to_track_quat('-Z','Y').to_euler();scene.render.filepath=str(out/('Atlas-V4-'+name+'.png'));bpy.ops.render.render(write_still=True)
