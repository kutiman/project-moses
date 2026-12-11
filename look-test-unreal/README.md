# Look test: Unreal Engine

The burning bush at dusk, built in Unreal Engine 5.9 for [decision record 1](../decisions/0001-game-engine.md).

The shapes and textures are not made here. They are written out by the Unity look test, so every engine shows the same geometry.

## Run it

1. Export the shapes from the Unity project (`LookTestExport.Export`), which fills `source/`.
2. Convert them for Unreal's importer:

   ```bash
   python3 Scripts/convert_source.py
   ```

3. Build the level and save the three views to `shots/`. The editor opens, works for a few minutes, and closes itself:

   ```bash
   MOSES_SHOTS=1 "/Users/Shared/Epic Games/UE_5.9/Engine/Binaries/Mac/UnrealEditor.app/Contents/MacOS/UnrealEditor" "$PWD/MosesLook.uproject" -unattended -nosplash
   ```

Set `MOSES_REIMPORT=1` as well after the shapes change.

## Files

- `Scripts/build_scene.py` builds the materials, level, sky, lights and cameras.
- `Scripts/shots.py` runs the build inside the editor and saves the views.
- `Content/Python/init_unreal.py` starts `shots.py` once the editor is open, when `MOSES_SHOTS=1`.
- `Scripts/convert_source.py` converts the exported shapes.

On a Mac, Xcode's Metal Toolchain must be installed first (`xcodebuild -downloadComponent MetalToolchain`).
