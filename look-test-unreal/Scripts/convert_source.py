# Converts the shapes exported from Unity (source/*.obj) into the form Unreal's
# OBJ importer expects (source_rh/*.obj).   python3 Scripts/convert_source.py
#
# Unity is x right, y up, z forward, in metres. Unreal is X forward, Y right,
# Z up, in centimetres, and its OBJ importer keeps X and Z and flips Y. So each
# point is written as (z, -x, y) * 100, and each face is reversed so surfaces
# still face outward after that flip.
import os

root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
src, dst = os.path.join(root, "source"), os.path.join(root, "source_rh")
os.makedirs(dst, exist_ok=True)
for name in sorted(os.listdir(src)):
    if not name.endswith(".obj"):
        continue
    with open(os.path.join(src, name)) as i, open(os.path.join(dst, name), "w") as o:
        for line in i:
            if line.startswith("v "):
                _, x, y, z = line.split()
                o.write("v %.3f %.3f %.3f\n" % (float(z) * 100, -float(x) * 100, float(y) * 100))
            elif line.startswith("vn "):
                _, x, y, z = line.split()
                o.write("vn %.5f %.5f %.5f\n" % (float(z), -float(x), float(y)))
            elif line.startswith("f "):
                o.write("f " + " ".join(reversed(line.split()[1:])) + "\n")
            else:
                o.write(line)
    print("converted", name)
