import bpy
from mathutils import Vector
from pathlib import Path
out=Path(r'C:\Users\User\Downloads\atlas-work')
root=bpy.data.objects['ATLAS V4 - connected exoframe']
bpy.context.view_layer.update()
tips=[o for o in bpy.data.objects if o.name.startswith('Magnetic finger distal')]
for contact in [o for o in bpy.data.objects if o.name.startswith('Field contact')]:
 tip=min(tips,key=lambda o:(o.matrix_world.translation-contact.matrix_world.translation).length)
 mat=contact.matrix_world.copy();mat.translation=tip.matrix_world.translation+Vector((0,-.10,-.08));contact.matrix_world=mat
bpy.context.view_layer.update()
bpy.ops.wm.save_as_mainfile(filepath=str(out/'Tidemark-Atlas-v4.blend'))
bpy.ops.object.select_all(action='DESELECT')
for o in [root]+list(root.children_recursive):
 if o.type in {'MESH','EMPTY'}: o.select_set(True)
bpy.ops.export_scene.gltf(filepath=str(out/'Tidemark-Atlas-v4.glb'),export_format='GLB',use_selection=True,export_apply=True)
scene=bpy.context.scene;cam=scene.camera;target=Vector((0,.15,1.65))
for name,pos in [('front',(0,-11,4.2)),('rear',(0,11,4.2)),('side',(11,0,3.6)),('three-quarter',(8,-10,6))]:
 cam.location=pos;cam.rotation_euler=(target-cam.location).to_track_quat('-Z','Y').to_euler();scene.render.filepath=str(out/('Atlas-V4-'+name+'.png'));bpy.ops.render.render(write_still=True)
