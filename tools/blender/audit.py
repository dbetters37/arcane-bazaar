"""Audit every character and spirit model's rig and animation clips in Blender.

Run: python3 tools/blender/audit.py  (needs the bpy package: pip install bpy)
"""
import bpy, glob, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
WALK = ("Walk", "Casual_Walk")
RUN = ("Run", "Gallop", "RunFast", "Fast_Flying")
JOBS = ("Carry", "Checkout", "Cook", "Craft", "Research", "Gather")

def villagers():
    src = open(os.path.join(ROOT, "scripts/presentation/world.gd")).read()
    i = src.index("const VILLAGERS")
    return [os.path.join(ROOT, p) for p in re.findall(r'"res://([^"]+)"', src[i:src.index("]", i)])]

def audit(path):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=path)
    arms = [o for o in bpy.context.scene.objects if o.type == "ARMATURE"]
    meshes = [o for o in bpy.context.scene.objects if o.type == "MESH"]
    skinned = [m for m in meshes if any(mod.type == "ARMATURE" for mod in m.modifiers)]
    bones = len(arms[0].data.bones) if arms else 0
    clips = sorted(a.name for a in bpy.data.actions)
    names = [c.split("|")[-1] for c in clips]
    walk = next((n for n in names if n in WALK), "-")
    run = next((n for n in names if n in RUN), "-")
    jobs = [j for j in JOBS if j in names]
    return {"file": os.path.basename(path), "armatures": len(arms), "bones": bones,
            "skinned": f"{len(skinned)}/{len(meshes)}", "walk": walk, "run": run,
            "jobs": jobs, "clips": names}

if __name__ == "__main__":
    files = [os.path.join(ROOT, "assets/impact/characters/shaman.glb")] + villagers() + sorted(glob.glob(os.path.join(ROOT, "assets/spirits/*.glb")))
    for f in files:
        r = audit(f)
        print("AUDIT %(file)s arm=%(armatures)d bones=%(bones)d skinned=%(skinned)s walk=%(walk)s run=%(run)s jobs=%(jobs)s clips=%(clips)s" % r, flush=True)
