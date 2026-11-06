"""Tidemark Atlas V3: enlarged external limbs and an open pilot cradle."""
import bpy
import math
from pathlib import Path
from mathutils import Vector

out = Path(r'C:\Dev\gravity-foundry\art\tidemark-atlas')
bpy.ops.wm.open_mainfile(filepath=str(out / 'Tidemark-Atlas.blend'))
root = bpy.data.objects['TIDEMARK_ATLAS_ROOT']
steel = bpy.data.materials['Cast graphite steel']
edge = bpy.data.materials['Machined steel']
copper = bpy.data.materials['Conductive copper']
ceramic = bpy.data.materials['Warm ceramic shielding']
orange = bpy.data.materials['Reclamation orange']
new = []

def block(name, pos, size, mat, tilt=0):
    bpy.ops.mesh.primitive_cube_add(size=1, location=pos)
    ob = bpy.context.object
    ob.name = name
    ob.dimensions = size
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    ob.rotation_euler[1] = tilt
    ob.data.materials.append(mat)
    bevel = ob.modifiers.new('Rounded cast edges', 'BEVEL')
    bevel.width, bevel.segments = .06, 3
    ob.modifiers.new('Weighted normals', 'WEIGHTED_NORMAL')
    ob.parent = root
    new.append(ob)
    return ob

def rod(name, a, b, radius, mat):
    a, b = Vector(a), Vector(b)
    bpy.ops.mesh.primitive_cylinder_add(vertices=16, radius=radius, depth=(b-a).length, location=(a+b)/2)
    ob = bpy.context.object
    ob.name = name
    ob.rotation_euler = (b-a).to_track_quat('Z', 'Y').to_euler()
    ob.data.materials.append(mat)
    ob.parent = root
    new.append(ob)

# Scale the existing articulated assemblies at their own shoulder pivots.
for side in (-1, 1):
    pivot = bpy.data.objects['External_arm_deploy_' + str(side)]
    pivot.scale = (1.38, 1.25, 1.32)
    pivot.location.x += side * .43
    # Broad interlocking shoulder shells and spaced magnetic field plates.
    for i in range(3):
        block('Suspended shoulder armour', (side*(1.65+i*.25), -.03+i*.04, 3.08+i*.08),
              (1.12-i*.13, .90, .20), (steel, orange, edge)[i], side*.18)
    block('Shoulder guard outer cheek', (side*2.28, -.02, 2.78), (.36, .88, .72), steel, side*.17)
    for z in (2.55, 2.78, 3.01):
        rod('Shield suspension bearing', (side*2.12,-.45,z), (side*2.37,-.45,z), .09, copper)
    # A second actuator pair carries the frame's larger working load.
    for y in (-.64, .62):
        rod('Load actuator barrel', (side*1.48,y,2.42), (side*2.25,y,1.72), .13, steel)
        rod('Load actuator ram', (side*2.25,y,1.72), (side*2.66,y,1.32), .075, edge)
    # Long outer pole guards make the manipulator readable from a distance.
    for i in range(3):
        block('Floating manipulator shield', (side*(3.05+i*.09), -.12, -.05+i*.33),
              (.30,.75,.25), ceramic if i==1 else steel, side*.10)
        rod('Shield field mount', (side*2.81,-.15,-.05+i*.33), (side*3.09,-.15,-.05+i*.33), .07, copper)
    # Strong rear uprights and hip braces frame an unobstructed pilot cavity.
    rod('Dorsal load spar', (side*.58,.75,.42), (side*.76,.75,2.75), .12, edge)
    rod('Hip brace', (side*.48,.60,.60), (side*1.06,.28,.35), .12, steel)
    block('Hip anchor casting', (side*.97,.24,.38), (.52,.65,.35), steel, side*.12)
    for z in (1.0,1.4,1.8,2.2):
        block('Reactor heat sink vane', (side*.63,1.00,z), (.22,.55,.12), copper)
block('Reactor overhead bridge', (0,.70,2.72), (1.8,.50,.27), steel)
block('Reactor base support', (0,.70,.52), (1.35,.56,.25), steel)
for z in (1.15,1.55,1.95,2.35):
    block('Reactor spine guard', (0,1.01,z), (.55,.18,.14), ceramic)

scene=bpy.context.scene
scene.frame_set(1)
scene.camera.data.ortho_scale=10.5
bpy.ops.wm.save_as_mainfile(filepath=str(out/'Tidemark-Atlas-v3.blend'))
bpy.ops.object.select_all(action='DESELECT')
for ob in bpy.data.objects:
    if (ob == root or ob.parent) and ob.type in {'MESH','EMPTY'}:
        ob.select_set(True)
bpy.ops.export_scene.gltf(filepath=str(out/'Tidemark-Atlas-v3.glb'), export_format='GLB', use_selection=True, export_apply=True, export_animations=True)
scene.render.filepath=str(out/'Tidemark-Atlas-v3-front.png')
bpy.ops.render.render(write_still=True)
