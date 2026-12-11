# Unreal runs this file at every start. When MOSES_SHOTS=1 is set, it waits for
# the editor to finish opening and then runs the look-test build and screenshots.
# (Passing the script with -ExecutePythonScript closes the editor straight after
# the script returns, before any picture can be taken.)
import os
import time

import unreal

if os.environ.get("MOSES_SHOTS") == "1":
    _t0 = time.time()
    _handle = None

    def _start(dt):
        if time.time() - _t0 < 25:
            return
        unreal.unregister_slate_post_tick_callback(_handle)
        import runpy
        root = unreal.Paths.convert_relative_path_to_full(unreal.Paths.project_dir())
        runpy.run_path(os.path.join(root, "Scripts", "shots.py"))

    _handle = unreal.register_slate_post_tick_callback(_start)
