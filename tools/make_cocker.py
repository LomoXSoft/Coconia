"""The cocker spaniel of the Clínica Veterinaria Matritellus (the user, 29 Nov 2026: "que en el mostrador te reciba un
cocker spaniel adulto apoyado en el mostrador como si trabajase allí"), made in Blender from the dog the project
already has: godot/assets/ajedrez/perro.glb (Quaternius's Shiba Inu, CC0), as tools/make_perros.py makes the breeds of
the street. What it does:
  - the breed, on the mesh at rest: long ears hanging wide and low, a domed skull, a squarer muzzle, a short tail,
    thicker legs, a golden-red coat;
  - one animation, "Mostrador", in place of the twelve of the street's dogs: reared up on its hind legs, its forelegs
    lying on a counter before it, its head level, tilting to one side now and then, its tail wagging. A loop of 4 s.
It writes godot/assets/veterinario/cocker.glb. The top of the counter it leans on is COUNTER_TOP above its hind feet
(in the model's own units; veterinario_dentro.gd scales it and stands it on a stool behind its counter).

Run with (never while a Godot is running: 16 GB of RAM):
  blender -b --python tools/make_cocker.py                  the model
  blender -b --python tools/make_cocker.py -- preview.png   ...and two pictures of it at a counter, side by side
"""
import math
import os
import sys
import bpy
from mathutils import Matrix, Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from make_perros import _weight, _vgroups, _ear_factor, _tail_factor, _set_mat_color, _clamp   # noqa: E402

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
SRC = os.path.join(ROOT, "godot", "assets", "ajedrez", "perro.glb")
OUT = os.path.join(ROOT, "godot", "assets", "veterinario", "cocker.glb")
COAT = (0.56, 0.25, 0.08, 1.0)          # golden red
COAT_LIGHT = (0.74, 0.43, 0.18, 1.0)    # its chest, its muzzle, the feathers
REAR = 62.0                             # how far it rears up (degrees from all fours)
COUNTER_TOP = 2.56                      # the top of the counter its forelegs lie on, over its hind feet (model units)
FRAMES = 96                             # the loop: 4 s at 24 a second


def deform(mesh_obj):
    """The Shiba into a cocker, on the mesh at rest (its own space: x across, -y up, z back; a hundredth of a unit)."""
    ear_flap = _vgroups(mesh_obj, ["Ear2", "Ear3", "Ear4"])
    ear_all = _vgroups(mesh_obj, ["Ear"])
    head = _vgroups(mesh_obj, ["Head"])
    tail_tip = _vgroups(mesh_obj, ["Tail2", "Tail3"])
    tail1 = _vgroups(mesh_obj, ["Tail1"])
    legs = _vgroups(mesh_obj, ["FrontUpperLeg", "FrontLowerLeg", "BackLeg", "BackUpperLeg", "BackLowerLeg", "FF", "IK"])
    for v in mesh_obj.data.vertices:
        co = v.co.copy()
        we = _ear_factor(v, ear_flap, ear_all)
        wh = _weight(v, head)
        wt = _tail_factor(v, tail_tip, tail1)
        wl = _weight(v, legs)
        # a domed skull, a longer and squarer muzzle with a little flew
        if wh > 0.05 and we < 0.1:
            if co.y < -0.0272 and co.z > -0.0205:
                co.y -= 0.0007 * wh * _clamp((-0.0272 - co.y) / 0.0012)
            if co.z < -0.0208:
                snout = min(1.0, (-0.0208 - co.z) / 0.0035)
                co.z -= 0.0005 * snout * wh
                co.x *= 1.0 + 0.16 * snout * wh
                if co.y > -0.0258:
                    co.y += 0.0009 * snout * wh
        # the ears: set low, hanging long beside the cheeks, wide as leaves
        if we > 0.01:
            sx = 1.0 if co.x >= 0.0 else -1.0
            up = max(0.0, -0.0282 - co.y)                       # (how far up the Shiba's pricked ear this is)
            new_x = max(abs(co.x), 0.0033) + up * 0.30
            new_y = -0.0276 + up * 3.3                          # (down it goes, more than three times as long)
            new_z = -0.0178 + (co.z + 0.0181) * (1.0 + up / 0.0030 * 1.5) + up * 0.20
            co.x = co.x * (1.0 - we) + sx * new_x * we
            co.y = co.y * (1.0 - we) + new_y * we
            co.z = co.z * (1.0 - we) + new_z * we
        # the tail: short, as the breed's was docked (it still wags)
        if wt > 0.01:
            k = 0.5 * wt                                        # (a short thick stump, drawn in towards its root)
            co.x *= 1.0 + 0.25 * wt
            co.y += (-0.0186 - co.y) * k
            co.z += (0.0108 - co.z) * k
        # feathered legs
        if wl > 0.15:
            sx = 1.0 if co.x >= 0.0 else -1.0
            co.x = sx * (0.0034 + (abs(co.x) - 0.0034) * (1.0 + 0.3 * wl))
        v.co = co
    mesh_obj.data.update()


def _turn(arm, name, pivot, axis, deg):
    """Turn a bone of the pose about a point of the world."""
    pb = arm.pose.bones[name]
    world = arm.matrix_world @ pb.matrix
    r = Matrix.Translation(pivot) @ Matrix.Rotation(math.radians(deg), 4, axis) @ Matrix.Translation(-pivot)
    pb.matrix = arm.matrix_world.inverted() @ (r @ world)
    bpy.context.view_layer.update()


def _head_of(arm, name):
    return (arm.matrix_world @ arm.pose.bones[name].matrix).translation.copy()


def pose(arm, tilt, wag):
    """Reared up at a counter. tilt: its head to one side (degrees); wag: its tail (degrees)."""
    for pb in arm.pose.bones:
        pb.matrix_basis = Matrix.Identity(4)
    bpy.context.view_layer.update()
    hip = _head_of(arm, "BackShoulder.L")
    hip.x = 0.0
    _turn(arm, "Body", hip, "X", -REAR)                         # the whole dog up about its hips...
    for s in ("L", "R"):
        _turn(arm, "BackShoulder." + s, hip, "X", REAR)         # ...its hind legs staying where they were, feet and all
    for s in ("L", "R"):
        _turn(arm, "FrontUpperLeg." + s, _head_of(arm, "FrontUpperLeg." + s), "X", 22.0)
        low = arm.pose.bones["FrontLowerLeg." + s]
        _turn(arm, low.name, _head_of(arm, low.name), "X", -(90.0 - REAR + 22.0) - 4.0)      # the forearm level
        # the paw (its own bone, hung from nothing): carried by the forearm, lying flat as it stood on the ground
        ik = arm.pose.bones["IKFrontLeg." + s]
        carried = low.matrix @ low.bone.matrix_local.inverted() @ ik.bone.matrix_local
        flat = ik.bone.matrix_local.copy()
        flat.translation = carried.translation
        ik.matrix = flat
        bpy.context.view_layer.update()
    for name, deg in (("Neck1", 20.0), ("Neck2", 18.0), ("Neck3", 18.0)):                    # its head level again, looking a little up
        _turn(arm, name, _head_of(arm, name), "X", deg)
    if abs(tilt) > 0.01:
        _turn(arm, "Neck3", _head_of(arm, "Neck3"), "Y", tilt)
    if abs(wag) > 0.01:
        spine = Matrix.Rotation(math.radians(-REAR), 4, "X") @ Vector((0.0, 0.0, 1.0))
        _turn(arm, "Tail1", _head_of(arm, "Tail1"), spine, wag)


def animate(arm):
    for a in list(bpy.data.actions):
        bpy.data.actions.remove(a)
    if arm.animation_data is not None:
        for t in list(arm.animation_data.nla_tracks):
            arm.animation_data.nla_tracks.remove(t)
    arm.animation_data_create()
    act = bpy.data.actions.new("Mostrador")
    arm.animation_data.action = act
    for pb in arm.pose.bones:
        pb.rotation_mode = "QUATERNION"
    for f in range(0, FRAMES + 1, 2):
        g = f % FRAMES
        t = _clamp((g - 30) / 8.0) - _clamp((g - 66) / 8.0)     # (its head to one side between a second and three, eased)
        tilt = 11.0 * t * t * (3.0 - 2.0 * t)
        wag = 24.0 * math.sin(2.0 * math.pi * g / 12.0)
        pose(arm, tilt, wag)
        for pb in arm.pose.bones:
            pb.keyframe_insert("location", frame=f)
            pb.keyframe_insert("rotation_quaternion", frame=f)
            pb.keyframe_insert("scale", frame=f)
    bpy.context.scene.frame_start = 0
    bpy.context.scene.frame_end = FRAMES
    bpy.context.scene.render.fps = 24


def build():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=SRC)
    ico = bpy.data.objects.get("Icosphere")
    if ico:
        bpy.data.objects.remove(ico, do_unlink=True)
    mesh_obj = bpy.data.objects["ShibaInu"]
    arm = bpy.data.objects["AnimalArmature"]
    deform(mesh_obj)
    _set_mat_color(mesh_obj, "Main", COAT)
    _set_mat_color(mesh_obj, "Main_Light", COAT_LIGHT)
    bpy.context.view_layer.objects.active = arm
    animate(arm)
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    bpy.ops.export_scene.gltf(filepath=OUT, export_format="GLB", export_animations=True, export_materials="EXPORT", export_yup=True)
    print("COCKER exported", OUT, os.path.getsize(OUT), "bytes")
    return arm


def preview(path):
    """Two pictures of it at a counter (from its side, and from where a customer stands), side by side."""
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_EEVEE_NEXT"
    scene.render.resolution_x = 760
    scene.render.resolution_y = 760
    world = bpy.data.worlds.new("W")
    scene.world = world
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs["Color"].default_value = (0.85, 0.88, 0.9, 1.0)

    def block(name, loc, size, col):
        bpy.ops.mesh.primitive_cube_add(size=1.0, location=loc)
        o = bpy.context.active_object
        o.scale = size
        m = bpy.data.materials.new(name)
        m.use_nodes = True
        m.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = col
        o.data.materials.append(m)
    block("floor", (0, 0, -0.05), (30, 30, 0.1), (0.75, 0.72, 0.66, 1))
    block("counter", (0, -1.75, COUNTER_TOP / 2.0), (9.0, 2.6, COUNTER_TOP), (0.92, 0.92, 0.9, 1))
    bpy.ops.object.light_add(type="SUN", location=(6, -8, 12))
    sun = bpy.context.active_object
    sun.data.energy = 3.0
    sun.rotation_euler = (math.radians(50), math.radians(10), math.radians(-30))
    bpy.ops.object.camera_add()
    cam = bpy.context.active_object
    cam.data.lens = 40.0
    scene.camera = cam
    scene.frame_set(48)
    outs = []
    for i, (eye, at) in enumerate([((11.0, -1.0, 3.2), (0.0, -0.4, 2.3)), ((3.5, -10.5, 5.0), (0.0, -0.6, 3.0))]):
        cam.location = eye
        cam.rotation_euler = (Vector(at) - Vector(eye)).to_track_quat("-Z", "Y").to_euler()
        p = path.replace(".png", "_%d.png" % i)
        scene.render.filepath = p
        bpy.ops.render.render(write_still=True)
        outs.append(p)
    print("COCKER preview", outs)


if __name__ == "__main__":
    build()
    if "--" in sys.argv and len(sys.argv) > sys.argv.index("--") + 1:
        preview(sys.argv[sys.argv.index("--") + 1])
