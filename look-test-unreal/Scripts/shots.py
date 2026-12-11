# Builds the look-test level inside the Unreal editor, then saves the three
# camera views as screenshots and closes the editor.
#
#   MOSES_SHOTS=1 UnrealEditor MosesLook.uproject      (started by Content/Python/init_unreal.py)
import os
import runpy
import time

import unreal

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "shots")
WARM = float(os.environ.get("MOSES_WARM", "180"))   # seconds to let shaders compile and lighting settle
SETTLE = float(os.environ.get("MOSES_SETTLE", "15"))  # seconds per view before the picture is taken

os.makedirs(OUT, exist_ok=True)
runpy.run_path(os.path.join(ROOT, "Scripts", "build_scene.py"))

actors = unreal.get_editor_subsystem(unreal.EditorActorSubsystem)
les = unreal.get_editor_subsystem(unreal.LevelEditorSubsystem)
by_label = {a.get_actor_label(): a for a in actors.get_all_level_actors()}
unreal.log("MOSES actors: %s" % sorted(by_label.keys()))

for fn, args in (("editor_set_viewport_realtime", (True,)), ("editor_set_game_view", (True,))):
    try:
        getattr(les, fn)(*args)
    except Exception as e:
        unreal.log("MOSES %s failed: %s" % (fn, e))


def show_view(i):
    for k in range(3):
        for prefix in ("Flames_View", "Embers_View"):
            a = by_label.get(prefix + str(k))
            if a:
                a.set_is_temporarily_hidden_in_editor(k != i)
    cam = by_label.get("View%d" % i)
    if cam:
        les.pilot_level_actor(cam)


state = {"t": time.time(), "stage": "warm", "view": 0}
handle = None


def tick(dt):
    el = time.time() - state["t"]
    if state["stage"] == "warm":
        if el > WARM:
            state.update(stage="settle", t=time.time())
            show_view(state["view"])
    elif state["stage"] == "settle":
        if el > SETTLE:
            i = state["view"]
            path = os.path.join(OUT, "shot_%d.png" % i)
            ok = unreal.AutomationLibrary.take_high_res_screenshot(1920, 1080, path, camera=by_label.get("View%d" % i))
            unreal.log("MOSES screenshot %d requested: %s -> %s" % (i, ok, path))
            state.update(stage="saved", t=time.time())
    elif state["stage"] == "saved":
        if el > 8:
            state["view"] += 1
            if state["view"] >= 3:
                state["stage"] = "done"
                unreal.log("MOSES shots done")
                unreal.unregister_slate_post_tick_callback(handle)
                unreal.SystemLibrary.quit_editor()
            else:
                state.update(stage="settle", t=time.time())
                show_view(state["view"])


if "View0" in by_label:
    show_view(0)
    handle = unreal.register_slate_post_tick_callback(tick)
else:
    unreal.log("MOSES no cameras found; the build failed, not taking screenshots")
    unreal.SystemLibrary.quit_editor()
