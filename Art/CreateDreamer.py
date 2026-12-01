import bpy
import math
from mathutils import Vector

# A small, stylized raincoat dreamer keeps the game's reference mood while remaining original.
bpy.ops.object.select_all(action='SELECT')
bpy.ops.object.delete(use_global=False)

def mat(name, color, metallic=0.0, roughness=0.72):
    m=bpy.data.materials.new(name); m.diffuse_color=(*color,1); m.metallic=metallic; m.roughness=roughness; return m

coat=mat('Ochre raincoat',(0.92,0.37,0.055)); skin=mat('Warm porcelain',(0.78,0.58,0.38)); dark=mat('Shadow fabric',(0.045,0.055,0.08)); eye=mat('Lantern eyes',(1.0,0.75,0.24),0.1,0.25); iron=mat('Old iron',(0.18,0.21,0.22),0.75,0.34)
def cube(name, loc, scale, material, bevel=0.08):
    bpy.ops.mesh.primitive_cube_add(size=1, location=loc); o=bpy.context.object; o.name=name; o.dimensions=scale; bpy.ops.object.transform_apply(location=False, rotation=False, scale=True); o.data.materials.append(material)
    if bevel:
        mod=o.modifiers.new('Soft worn edges','BEVEL'); mod.width=bevel; mod.segments=3
        o.modifiers.new('Weighted corner normals','WEIGHTED_NORMAL')
    return o

# Main figure: hood, coat, legs, and simple luminous eyes.
cube('Raincoat body',(0,0,1.0),(0.72,0.46,1.12),coat,0.12)
cube('Raincoat hem',(0,0,0.52),(0.92,0.52,0.18),coat,0.06)
cube('Little head',(0,-0.015,1.82),(0.48,0.42,0.52),skin,0.15)
cube('Oversized hood',(0,0.05,2.08),(0.68,0.6,0.18),coat,0.08)
for x in [-0.11,0.11]:
    bpy.ops.mesh.primitive_uv_sphere_add(segments=16, ring_count=8, radius=0.045, location=(x,-0.238,1.84)); bpy.context.object.name='Dreamlight eye'; bpy.context.object.data.materials.append(eye)
for x in [-0.2,0.2]: cube('Boot',(x,-0.015,0.12),(0.22,0.38,0.22),dark,0.05)
for x in [-0.47,0.47]: cube('Sleeve',(x,0,1.12),(0.25,0.38,0.68),coat,0.09)
# Oversized, rusty iron key prop.
bpy.ops.mesh.primitive_cylinder_add(vertices=32, radius=0.24, depth=0.11, location=(1.1,0,0.18)); bpy.context.object.name='Old iron key ring'; bpy.context.object.data.materials.append(iron)
bpy.ops.mesh.primitive_cylinder_add(vertices=24, radius=0.075, depth=0.8, location=(1.54,0,0.18), rotation=(0,math.pi/2,0)); bpy.context.object.name='Key shaft'; bpy.context.object.data.materials.append(iron)
for z in [-0.08,0.32]: cube('Key tooth',(1.82,0,z),(0.2,0.13,0.18),iron,0.025)
# Presentation camera and soft theatrical lighting.
bpy.ops.object.light_add(type='AREA', location=(1.5,-4,5)); bpy.context.object.data.energy=500; bpy.context.object.data.shape='DISK'; bpy.context.object.data.size=4
bpy.ops.object.camera_add(location=(3.8,-7,3.2)); cam=bpy.context.object; target=Vector((0.55,0,1.05)); cam.rotation_euler=(target-cam.location).to_track_quat('-Z','Y').to_euler(); cam.data.type='ORTHO'; cam.data.ortho_scale=4.8; bpy.context.scene.camera=cam
bpy.context.scene.render.engine='BLENDER_EEVEE'; bpy.context.scene.render.resolution_x=900; bpy.context.scene.render.resolution_y=900; bpy.context.scene.render.resolution_percentage=100
bpy.ops.wm.save_as_mainfile(filepath=bpy.path.abspath('//little_dreamer.blend'))
bpy.ops.export_scene.gltf(filepath=bpy.path.abspath('//little_dreamer.glb'), export_format='GLB', export_apply=True)

