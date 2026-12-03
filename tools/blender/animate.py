"""Add job and playful animation clips to every spirit and customer model, in Blender.

The spirits are foxes, stags, birds, spiders, blobs and robed figures, and the
customers are villagers; none of them came with clips for shop work. This
opens each model, finds its head, neck, front limbs (arms, sleeves, forelegs,
wings, flippers) and root bone, and keyframes new clips on top of the model's
own idle so the body keeps breathing underneath:

  spirits    Carry Checkout Cook Craft Research Gather Happy LookAround
             (+ Walk for the birds, who only had a full-speed flap)
  customers  Browse Happy Sad

Motions ease in and out (anticipation before a hammer strike, a settle after
a hop), so they read as cushioned rather than mechanical. The model is written
back to the same .glb with its original clips kept.

Run:  python3 tools/blender/animate.py [name ...]     (pip install bpy)
"""
import bpy, glob, math, os, re, sys
from mathutils import Quaternion, Vector

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
FPS = 30
LIMB_WORDS = ("arm", "hand", "wing", "flipper", "fore", "shoulder", "claw", "sleeve")
HEAD_WORDS = ("head", "skull", "face", "brow", "canopy")
# Directions in Blender's world after the glTF import (Z up, the model faces -Y).
UP = Vector((0, 0, 1))
NOD = Vector((1, 0, 0))      # + tips the head forward and down
TURN = Vector((0, 0, 1))     # + turns to the model's left
ROLL = Vector((0, 1, 0))     # + tilts the head to one side


def villagers():
    src = open(os.path.join(ROOT, "scripts/presentation/world.gd")).read()
    i = src.index("const VILLAGERS")
    return [os.path.join(ROOT, p) for p in re.findall(r'"res://([^"]+)"', src[i:src.index("]", i)])]


def smooth(x):
    """0..1 eased in and out."""
    x = max(0.0, min(1.0, x))
    return x * x * (3 - 2 * x)


def pulse(t, start, end):
    """Rises and falls smoothly between start and end (0..1 phase), 0 elsewhere."""
    if t < start or t > end:
        return 0.0
    return math.sin((t - start) / (end - start) * math.pi)


class Rig:
    def __init__(self, arm):
        self.arm = arm
        bones = arm.data.bones
        lower = {b.name: b.name.lower() for b in bones}
        world = arm.matrix_world
        self.head = None
        for word in HEAD_WORDS:
            for b in bones:
                n = lower[b.name]
                if self.head is None and word in n and "end" not in n and "top" not in n:
                    self.head = b.name
        self.neck = next((b.name for b in bones if "neck" in lower[b.name]), None)
        if self.head is None:
            self.head = max(bones, key=lambda b: (world @ b.head_local).z).name
        def limbish(n):
            if n.startswith(("ik", "pole", "ff")) or "head" in n:
                return False
            # Four-legged rigs name their forelegs Front...Leg.
            # Spiders: the first pair of legs (leg-1_00, leg1_00) does the work.
            return any(w in n for w in LIMB_WORDS) or ("front" in n and "leg" in n) or (n.startswith("leg") and n.endswith("_00"))
        roots = []
        for b in bones:
            n = lower[b.name]
            if not limbish(n) or "forehead" in n or n == "shoulders":
                continue
            p = b.parent
            if p is not None and limbish(lower[p.name]) and lower[p.name] != "shoulders":
                continue
            # A shoulder barely moves the arm; the upper arm below it does.
            if "shoulder" in n and b.children:
                b = b.children[0]
            roots.append(b.name)
        # Limbs that reach the floor (tendrils, robes) are not arms.
        floor = min((world @ b.head_local).z for b in bones)
        top = max((world @ b.head_local).z for b in bones)
        def tip_of(name):
            b = bones[name]
            while b.children:
                b = b.children[0]
            return b
        # Real arms, wings and legs count wherever they hang; other "limbs"
        # (wave tendrils, robes) only if they end well off the floor.
        def real(r):
            n = lower[r]
            if any(w in n for w in ("arm", "hand", "wing", "sleeve", "leg", "flipper", "fore")):
                return True
            return (world @ tip_of(r).tail_local).z > floor + (top - floor) * 0.3
        self.limbs = [r for r in roots if real(r)][:2]
        joined = " ".join(lower.values())
        if "wing" in joined:
            self.body = "flier"
        elif "arm" in joined or "hand" in joined or "sleeve" in joined:
            self.body = "biped"
        elif "hind" in joined or "torso2" in joined or "leg" in joined:
            self.body = "quadruped"
        else:
            self.body = "other"
        self.root = next(b.name for b in bones if b.parent is None)
        self.height = max(0.3, top - floor)

    def axis_local(self, bone, axis):
        b = self.arm.data.bones[bone]
        m = (self.arm.matrix_world @ b.matrix_local).to_3x3()
        local = m.inverted() @ axis
        return local.normalized() if local.length > 1e-6 else Vector((1, 0, 0))

    def up_local(self, bone, meters):
        b = self.arm.data.bones[bone]
        m = (self.arm.matrix_world @ b.matrix_local).to_3x3()
        return m.inverted() @ (UP * meters)


def sample_base(arm, action):
    """Each bone's idle pose at every frame of the base clip."""
    arm.animation_data.action = action
    if hasattr(arm.animation_data, "action_slot") and action.slots:
        arm.animation_data.action_slot = action.slots[0]
    start, end = (int(v) for v in action.frame_range)
    frames = []
    for f in range(start, end + 1):
        bpy.context.scene.frame_set(f)
        frames.append({pb.name: (pb.location.copy(), pb.rotation_quaternion.copy() if pb.rotation_mode == "QUATERNION" else pb.rotation_euler.to_quaternion(), pb.scale.copy()) for pb in arm.pose.bones})
    return frames


def make_clip(rig, name, base, seconds, motion, loop=True):
    """Keys a new clip: the base clip's pose plus motion(t) for each frame,
    t running 0..1 over the clip. motion returns {bone: (axis, angle) or [..]}
    rotations in world directions, and 'lift' meters for the root."""
    arm = rig.arm
    n = max(len(base), int(round(seconds * FPS)))
    if loop and len(base) > 1:
        n = max(1, round(n / len(base))) * len(base)
    act = bpy.data.actions.new(name)
    act.use_fake_user = True
    arm.animation_data.action = act
    if hasattr(arm.animation_data, "action_slot"):
        slot = act.slots.new(id_type="OBJECT", name=arm.name) if hasattr(act, "slots") else None
        if slot is not None:
            arm.animation_data.action_slot = slot
    for f in range(n + 1):
        t = f / n
        pose = base[f % len(base)] if base else {}
        extra = motion(t)
        for pb in arm.pose.bones:
            pb.rotation_mode = "QUATERNION"
            loc, rot, scl = pose.get(pb.name, (Vector(), Quaternion(), Vector((1, 1, 1))))
            q = rot.copy()
            turns = extra.get(pb.name, [])
            if isinstance(turns, tuple):
                turns = [turns]
            for axis, angle in turns:
                if abs(angle) > 1e-5:
                    q = q @ Quaternion(rig.axis_local(pb.name, axis), angle)
            pb.rotation_quaternion = q
            pb.location = loc + (rig.up_local(pb.name, extra.get("lift", 0.0)) if pb.name == rig.root else Vector())
            pb.scale = scl
            pb.keyframe_insert("rotation_quaternion", frame=f + 1)
            pb.keyframe_insert("location", frame=f + 1)
            pb.keyframe_insert("scale", frame=f + 1)
    return act


def spirit_clips(rig):
    h, k = rig.head, rig.neck or rig.head
    limbs = rig.limbs
    hand = limbs[0] if limbs else None
    tall = rig.height
    clips = {}

    def carry(t):
        sway = math.sin(t * math.tau) * 0.05
        out = {h: [(NOD, -0.12), (ROLL, sway)]}
        if rig.body in ("biped", "flier"):
            for limb in limbs:
                out[limb] = (NOD, -0.95)
        out["lift"] = abs(math.sin(t * math.tau)) * tall * 0.01
        return out
    clips["Carry"] = (1.0, carry)

    def checkout(t):
        # Two nods a cycle, a counter tap between them, a happy little bob.
        nod = pulse(t, 0.05, 0.35) * 0.3 + pulse(t, 0.55, 0.85) * 0.22
        out = {h: [(NOD, 0.08 + nod), (ROLL, pulse(t, 0.55, 0.85) * 0.12)]}
        if hand:
            tap = pulse(t, 0.38, 0.5) + pulse(t, 0.88, 1.0)
            out[hand] = (NOD, -0.55 - tap * 0.3)
        out["lift"] = pulse(t, 0.05, 0.35) * tall * 0.015
        return out
    clips["Checkout"] = (1.8, checkout)

    def cook(t):
        a = t * math.tau
        out = {h: [(NOD, 0.3 + math.sin(a) * 0.05), (TURN, math.sin(a) * 0.12)]}
        if hand:
            out[hand] = [(NOD, -0.7 + math.cos(a) * 0.18), (TURN, math.sin(a) * 0.35)]
        else:
            out[k] = [(NOD, 0.25), (TURN, math.sin(a) * 0.3)]
        if len(limbs) > 1:
            out[limbs[1]] = (NOD, -0.3)
        return out
    clips["Cook"] = (1.2, cook)

    def craft(t):
        # Wind up (slow), strike (fast), a bounce, then settle: anticipation and follow-through.
        if t < 0.55:
            lift = smooth(t / 0.55)
        elif t < 0.66:
            lift = 1.0 - smooth((t - 0.55) / 0.11)
        else:
            lift = math.sin((t - 0.66) / 0.34 * math.pi) * 0.12
        out = {h: [(NOD, 0.28 + (1 - lift) * 0.08)]}
        if hand:
            out[hand] = (NOD, -0.35 - lift * 1.0)
        else:
            out[k] = (NOD, 0.45 - lift * 0.55)
        out["lift"] = -pulse(t, 0.55, 0.75) * tall * 0.02
        return out
    clips["Craft"] = (0.9, craft)

    def research(t):
        # Reading, a page turn, a thoughtful head tilt and a nod of understanding.
        turn = pulse(t, 0.3, 0.42)
        aha = pulse(t, 0.72, 0.9)
        out = {h: [(NOD, 0.42 - aha * 0.25 + aha * 0.0), (ROLL, math.sin(t * math.tau) * 0.1 + aha * 0.15)]}
        if hand:
            out[hand] = [(NOD, -0.6), (TURN, turn * 0.7)]
        return out
    clips["Research"] = (4.0, research)

    def gather(t):
        dip = pulse(t, 0.1, 0.6)
        out = {k: (NOD, 0.2 + dip * 0.5)}
        for limb in limbs:
            out[limb] = (NOD, -0.3 - dip * 0.45)
        out["lift"] = -dip * tall * 0.03
        return out
    clips["Gather"] = (1.1, gather)

    def happy(t):
        # Crouch, spring up, wiggle at the top, land soft.
        crouch = pulse(t, 0.0, 0.25)
        air = pulse(t, 0.2, 0.75)
        land = pulse(t, 0.72, 0.95)
        out = {h: [(NOD, crouch * 0.2 - air * 0.25), (ROLL, math.sin(t * math.tau * 3) * air * 0.25)]}
        for limb in limbs:
            out[limb] = (NOD, -air * 1.1)
        out["lift"] = tall * (air * 0.22 - crouch * 0.04 - land * 0.03)
        return out
    clips["Happy"] = (0.9, happy)

    def look(t):
        left = pulse(t, 0.05, 0.4)
        right = pulse(t, 0.5, 0.85)
        out = {h: [(TURN, left * 0.6 - right * 0.6), (ROLL, (left - right) * 0.1), (NOD, -pulse(t, 0.85, 1.0) * 0.15)]}
        return out
    clips["LookAround"] = (3.2, look)
    return clips


def customer_clips(rig):
    h = rig.head
    limbs = rig.limbs
    tall = rig.height
    clips = {}

    def browse(t):
        # Eyeing the shelf: lean in, look along it, a hand to the chin.
        lean = smooth(min(1.0, t * 4)) if t < 0.5 else smooth(min(1.0, (1 - t) * 4))
        out = {h: [(NOD, 0.18 * lean + 0.1), (TURN, math.sin(t * math.tau) * 0.45)]}
        if limbs:
            out[limbs[0]] = (NOD, -0.5 * pulse(t, 0.3, 0.8))
        return out
    clips["Browse"] = (3.0, browse)

    def happy(t):
        air = pulse(t, 0.15, 0.7)
        out = {h: [(NOD, -air * 0.2), (ROLL, math.sin(t * math.tau * 2) * air * 0.15)]}
        for limb in limbs:
            out[limb] = (NOD, -air * 1.3)
        out["lift"] = tall * (air * 0.08 - pulse(t, 0.0, 0.2) * 0.02)
        return out
    clips["Happy"] = (0.9, happy)

    def sad(t):
        slump = smooth(min(1.0, t * 3))
        out = {h: [(NOD, slump * 0.45), (TURN, math.sin(t * math.tau) * 0.15 * slump)]}
        for limb in limbs:
            out[limb] = (NOD, slump * 0.15)
        out["lift"] = -slump * tall * 0.02
        return out
    clips["Sad"] = (1.6, sad, False)
    return clips


def glider(rig, base):
    """Birds had only a hover and a full-speed flap: a slower forward glide."""
    def walk(t):
        out = {rig.head: (NOD, 0.12)}
        for limb in rig.limbs:
            out[limb] = (NOD, math.sin(t * math.tau) * 0.18)
        out["lift"] = math.sin(t * math.tau) * rig.height * 0.03
        return out
    return walk


def process(path, kind):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=path)
    arm = next(o for o in bpy.context.scene.objects if o.type == "ARMATURE")
    if arm.animation_data is None:
        arm.animation_data_create()
    existing = {a.name.split("|")[-1]: a for a in bpy.data.actions}
    for a in existing.values():
        a.use_fake_user = True
    rig = Rig(arm)
    idle = existing.get("Idle") or existing.get("Flying_Idle")
    base = sample_base(arm, idle) if idle else []
    made = []
    clips = spirit_clips(rig) if kind == "spirit" else customer_clips(rig)
    for name, spec in clips.items():
        if name in existing:
            bpy.data.actions.remove(existing[name])
        seconds, motion = spec[0], spec[1]
        loop = spec[2] if len(spec) > 2 else True
        make_clip(rig, name, base, seconds, motion, loop)
        made.append(name)
    if kind == "spirit" and "Walk" not in existing and rig.body == "flier":
        make_clip(rig, "Walk", base, 1.2, glider(rig, base))
        made.append("Walk")
    arm.animation_data.action = idle
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", export_animations=True,
                              export_animation_mode="ACTIONS", export_force_sampling=True,
                              export_def_bones=False, export_yup=True, export_apply=False)
    print("ANIMATED %s body=%s head=%s limbs=%s made=%s" % (os.path.basename(path), rig.body, rig.head, rig.limbs, made), flush=True)


if __name__ == "__main__":
    only = set(sys.argv[1:])
    for path in sorted(glob.glob(os.path.join(ROOT, "assets/spirits/*.glb"))):
        name = os.path.basename(path)[:-4]
        if not only or name in only:
            process(path, "spirit")
    for path in villagers():
        name = os.path.basename(path)[:-4]
        if not only or name in only:
            process(path, "customer")
