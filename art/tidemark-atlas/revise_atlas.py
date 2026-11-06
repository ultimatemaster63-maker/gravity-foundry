"""Build an editable Atlas revision from the original local Blender file."""
import bpy
import math
from mathutils import Vector
from pathlib import Path

out = Path(r'C:\Dev\gravity-foundry\art\tidemark-atlas')
bpy.ops.wm.open_mainfile(filepath=str(out / 'Tidemark-Atlas.blend'))
steel = bpy.data.materials['Cast graphite steel']
edge = bpy.data.materials['Machined steel']
copper = bpy.data.materials['Conductive copper']
orange = bpy.data.materials['Reclamation orange']
ceramic = bpy.data.materials['Warm ceramic shielding']
root = bpy.data.objects['TIDEMARK_ATLAS_ROOT']
added = []

def block(name, location, size, material, angle=0):
    bpy.ops.mesh.primitive_cube_add(size=1, location=location)
    ob = bpy.context.object
    ob.name = name
    ob.dimensions = size
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    ob.rotation_euler[1] = angle
    ob.data.materials.append(material)
    bevel = ob.modifiers.new('Forged edges', 'BEVEL')
    bevel.width, bevel.segments = .07, 3
    ob.modifiers.new('Weighted normals', 'WEIGHTED_NORMAL')
    ob.parent = root
    added.append(ob)
    return ob

def cylinder(name, location, radius, depth, material):
    bpy.ops.mesh.primitive_cylinder_add(vertices=24, radius=radius, depth=depth, location=location, rotation=(math.pi/2, 0, 0))
    ob = bpy.context.object
    ob.name = name
    ob.data.materials.append(material)
    ob.parent = root
    added.append(ob)

# Separate floating shields broaden the silhouette without enclosing the pilot.
for side in (-1, 1):
    for layer in range(3):
        block('Suspended shoulder lamina', (side*(1.38+layer*.19), .05+layer*.04, 3.03+layer*.09),
              (.85-layer*.08, .76, .14), steel if layer != 1 else edge, side*.16)
    block('Outer shoulder shield', (side*1.83, .05, 2.75), (.30, .85, .73), orange, side*.20)
    for z in (2.58, 2.75, 2.92):
        cylinder('Shield suspension bearing', (side*1.90, -.41, z), .08, .12, copper)
    for i in range(3):
        block('Floating forearm armour', (side*(2.50+i*.09), -.03, .52+i*.31),
              (.24, .65, .24), steel if i != 1 else ceramic, side*.12)
        cylinder('Armour field socket', (side*(2.37+i*.09), -.37, .52+i*.31), .075, .12, copper)
    block('Reinforced dorsal spar', (side*.57, .65, 1.70), (.18, .25, 1.75), edge, side*.10)
    for z in (1.1, 1.45, 1.8, 2.15):
        cylinder('Reactor cage fastener', (side*.43, .90, z), .075, .16, copper)
block('Upper reactor crown', (0, .68, 2.40), (1.06, .58, .22), steel)
block('Lower reactor guard', (0, .72, .88), (.94, .55, .24), steel)
bpy.ops.wm.save_as_mainfile(filepath=str(out / 'Tidemark-Atlas-v2.blend'))
bpy.ops.object.select_all(action='DESELECT')
for ob in bpy.data.objects:
    if ob == root or ob.parent or ob in added:
        if ob.type in {'MESH', 'EMPTY'} and ob.name != 'Pilot scale reference':
            ob.select_set(True)
bpy.ops.export_scene.gltf(filepath=str(out / 'Tidemark-Atlas-v2.glb'), export_format='GLB', use_selection=True, export_apply=True, export_animations=True)
bpy.context.scene.render.filepath = str(out / 'Tidemark-Atlas-v2-front.png')
bpy.ops.render.render(write_still=True)
