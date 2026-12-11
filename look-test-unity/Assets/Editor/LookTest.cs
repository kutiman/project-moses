using System.Collections.Generic;
using System.IO;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.Rendering;
using UnityEngine.Rendering.HighDefinition;

// Look test for Project Moses in Unity (High Definition Render Pipeline):
// the burning bush at dusk on Horeb. A port of the Godot look test, built
// entirely in code so the two engines can be compared like for like.
//
// Build and render:  Unity -batchmode -projectPath . -executeMethod LookTest.Build -quit
public static class LookTest
{
    const string Gen = "Assets/Generated";
    const float Half = 450f;
    const int N = 320;

    // Direction toward the sun, which is a few degrees below the horizon.
    static readonly Vector3 SunDir = new Vector3(0.55f, -0.045f, 0.83f).normalized;

    static float shelfH;
    static Vector3 bushPos;
    static Camera cam;
    static readonly List<(Vector3 pos, Vector3 target, float fov)> views = new List<(Vector3, Vector3, float)>();
    static System.Random rng;

    public static void Build()
    {
        ShaderUtil.allowAsyncCompilation = false;
        Directory.CreateDirectory(Gen);
        var scene = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);

        shelfH = BaseHeight(0f, 0f);
        bushPos = new Vector3(0f, Height(0f, 0f), 0f);

        BuildEnvironment();
        BuildTerrain();
        BuildRocks();
        BuildBush();
        BuildFire();
        BuildFigure();
        BuildCamera();

        AssetDatabase.SaveAssets();
        EditorSceneManager.SaveScene(scene, "Assets/LookTest.unity");
        Shots(Path.Combine(Directory.GetCurrentDirectory(), "shots"));
        Debug.Log("LOOKTEST build done");
    }

    // ------------------------------------------------------------ helpers

    static float R() { return (float)rng.NextDouble(); }
    static float R(float a, float b) { return a + (b - a) * R(); }
    static float SS(float e0, float e1, float x)
    {
        float t = Mathf.Clamp01((x - e0) / (e1 - e0));
        return t * t * (3f - 2f * t);
    }

    static T Save<T>(T obj, string name) where T : Object
    {
        string ext = obj is Material ? ".mat" : ".asset";
        AssetDatabase.CreateAsset(obj, Gen + "/" + name + ext);
        return obj;
    }

    static float P(float x, float y) { return Mathf.PerlinNoise(x + 1537.3f, y + 2741.7f) * 2f - 1f; }

    static float Fbm(float x, float z, float freq, int oct, float seed)
    {
        float a = 1f, sum = 0f, norm = 0f;
        for (int i = 0; i < oct; i++)
        {
            sum += a * P(x * freq + seed, z * freq + seed * 1.31f);
            norm += a;
            a *= 0.5f;
            freq *= 2f;
        }
        return Mathf.Clamp(sum / norm * 1.7f, -1f, 1f);
    }

    static float Ridged(float x, float z, float freq, int oct, float seed)
    {
        float a = 1f, sum = 0f, norm = 0f;
        for (int i = 0; i < oct; i++)
        {
            float n = Mathf.Clamp(P(x * freq + seed, z * freq + seed * 1.31f) * 1.7f, -1f, 1f);
            sum += a * (1f - Mathf.Abs(n));
            norm += a;
            a *= 0.5f;
            freq *= 2f;
        }
        return sum / norm * 2f - 1f;
    }

    // Noise that repeats over the unit square, for tiling textures.
    static float TileFbm(float u, float v, float period, int oct, float seed)
    {
        float x = u * period, y = v * period;
        float a = Fbm(x, y, 1f, oct, seed);
        float b = Fbm(x - period, y, 1f, oct, seed);
        float c = Fbm(x, y - period, 1f, oct, seed);
        float d = Fbm(x - period, y - period, 1f, oct, seed);
        return Mathf.Lerp(Mathf.Lerp(a, b, u), Mathf.Lerp(c, d, u), v);
    }

    static Material Lit(string name, Color color, float smoothness, bool doubleSided)
    {
        var m = new Material(Shader.Find("HDRP/Lit"));
        m.SetColor("_BaseColor", color);
        m.SetFloat("_Smoothness", smoothness);
        m.SetFloat("_Metallic", 0f);
        if (doubleSided) m.SetFloat("_DoubleSidedEnable", 1f);
        HDMaterial.ValidateMaterial(m);
        return Save(m, name);
    }

    static GameObject MeshObject(string name, Mesh mesh, Material mat, Transform parent = null)
    {
        var go = new GameObject(name);
        if (parent != null) go.transform.SetParent(parent, false);
        go.AddComponent<MeshFilter>().sharedMesh = mesh;
        go.AddComponent<MeshRenderer>().sharedMaterial = mat;
        return go;
    }

    // ------------------------------------------------------------ terrain shape

    static float BaseHeight(float x, float z)
    {
        // The mountain, behind the bush and a little to the left.
        float rp = Mathf.Sqrt((x + 70f) * (x + 70f) + (z - 320f) * (z - 320f));
        float peak = 150f * Mathf.Exp(-Mathf.Pow(rp / 120f, 1.4f));
        peak *= 1f + 0.12f * Ridged(x, z, 0.0055f, 4, 21f);
        // A lower shoulder on the left.
        float rs = Mathf.Sqrt((x + 170f) * (x + 170f) + (z - 90f) * (z - 90f));
        float shoulder = 42f * Mathf.Exp(-Mathf.Pow(rs / 95f, 1.6f));
        // A far ring of hills.
        float d = Mathf.Sqrt(x * x + z * z);
        float ring = 50f * SS(250f, 440f, d) * (0.7f + 0.6f * Fbm(x, z, 0.008f, 4, 57f));
        // The land falls away to the right into a valley.
        float fall = -0.07f * x + 0.02f * z;
        float big = Fbm(x, z, 0.004f, 4, 7f) * 14f;
        float mount = Mathf.Clamp((peak + shoulder + ring) / 50f, 0f, 1.6f);
        float ridged = Ridged(x, z, 0.011f, 4, 21f) * 14f * (0.15f + mount);
        return peak + shoulder + ring + fall + big + ridged;
    }

    static float Height(float x, float z)
    {
        float h = BaseHeight(x, z);
        float d = Mathf.Sqrt(x * x + z * z);
        float flat = 1f - SS(14f, 60f, d);
        float shelf = shelfH + Fbm(x, z, 0.024f, 4, 7f) * 0.5f;
        h = Mathf.Lerp(h, shelf, flat);
        return h + Fbm(x, z, 0.09f, 3, 33f) * 0.3f;
    }

    static float Warp(float u) { return Half * (0.12f * u + 0.88f * u * u * u); }

    static Texture2D BakeTerrainAlbedo(int size)
    {
        var rockC = new Color(0.34f, 0.235f, 0.17f);
        var rockDark = new Color(0.15f, 0.105f, 0.085f);
        var sandC = new Color(0.47f, 0.355f, 0.24f);
        var px = new Color[size * size];
        for (int y = 0; y < size; y++)
        {
            for (int x = 0; x < size; x++)
            {
                float wx = (x + 0.5f) / size * 2f * Half - Half;
                float wz = (y + 0.5f) / size * 2f * Half - Half;
                float h = Height(wx, wz);
                float dx = Height(wx + 1f, wz) - h;
                float dz = Height(wx, wz + 1f) - h;
                float slope = 1f - 1f / Mathf.Sqrt(1f + dx * dx + dz * dz);
                float nBig = Fbm(wx, wz, 0.035f, 3, 11f) * 0.5f + 0.5f;
                float nMid = Fbm(wx, wz, 0.31f, 2, 23f) * 0.5f + 0.5f;
                float sand = 1f - SS(0.1f, 0.34f, slope + (nMid - 0.5f) * 0.25f);
                float strata = Mathf.Sin(h * 2.4f + nBig * 9f) * 0.5f + 0.5f;
                Color rock = Color.Lerp(rockDark, rockC, nBig * 0.6f + nMid * 0.4f) * Mathf.Lerp(0.8f, 1.12f, strata);
                Color c = Color.Lerp(rock, sandC * Mathf.Lerp(0.9f, 1.05f, nBig), sand);
                c.a = 1f;
                px[y * size + x] = c;
            }
        }
        var tex = new Texture2D(size, size, TextureFormat.RGBA32, true, false);
        tex.wrapMode = TextureWrapMode.Clamp;
        tex.SetPixels(px);
        tex.Apply(true);
        return Save(tex, "terrain_albedo");
    }

    // HDRP detail map: R = albedo variation, G = normal Y, B = smoothness, A = normal X.
    static Texture2D BakeDetailMap(int size)
    {
        var hgt = new float[size * size];
        for (int y = 0; y < size; y++)
            for (int x = 0; x < size; x++)
                hgt[y * size + x] = TileFbm((x + 0.5f) / size, (y + 0.5f) / size, 12f, 5, 101f);
        var px = new Color[size * size];
        for (int y = 0; y < size; y++)
        {
            for (int x = 0; x < size; x++)
            {
                float h = hgt[y * size + x];
                float hx = hgt[y * size + (x + 1) % size];
                float hy = hgt[((y + 1) % size) * size + x];
                var n = new Vector3((h - hx) * 6f, (h - hy) * 6f, 1f).normalized;
                px[y * size + x] = new Color(0.5f + h * 0.22f, n.y * 0.5f + 0.5f, 0.5f, n.x * 0.5f + 0.5f);
            }
        }
        var tex = new Texture2D(size, size, TextureFormat.RGBA32, true, true);
        tex.wrapMode = TextureWrapMode.Repeat;
        tex.SetPixels(px);
        tex.Apply(true);
        return Save(tex, "detail_map");
    }

    static void BuildTerrain()
    {
        int side = N + 1;
        var xs = new float[side];
        for (int i = 0; i < side; i++) xs[i] = Warp((float)i / N * 2f - 1f);

        var verts = new Vector3[side * side];
        var uvs = new Vector2[side * side];
        for (int j = 0; j < side; j++)
        {
            for (int i = 0; i < side; i++)
            {
                int k = j * side + i;
                verts[k] = new Vector3(xs[i], Height(xs[i], xs[j]), xs[j]);
                uvs[k] = new Vector2(xs[i] / (2f * Half) + 0.5f, xs[j] / (2f * Half) + 0.5f);
            }
        }
        var tris = new int[N * N * 6];
        int q = 0;
        for (int j = 0; j < N; j++)
        {
            for (int i = 0; i < N; i++)
            {
                int a = j * side + i, b = a + 1, c = a + side, d = c + 1;
                tris[q++] = a; tris[q++] = c; tris[q++] = b;
                tris[q++] = b; tris[q++] = c; tris[q++] = d;
            }
        }
        var mesh = new Mesh();
        mesh.indexFormat = IndexFormat.UInt32;
        mesh.vertices = verts;
        mesh.uv = uvs;
        mesh.triangles = tris;
        mesh.RecalculateNormals();
        mesh.RecalculateTangents();
        mesh.RecalculateBounds();
        Save(mesh, "terrain_mesh");

        var m = new Material(Shader.Find("HDRP/Lit"));
        m.SetColor("_BaseColor", Color.white);
        m.SetTexture("_BaseColorMap", BakeTerrainAlbedo(1024));
        m.SetFloat("_Smoothness", 0.08f);
        m.SetFloat("_Metallic", 0f);
        m.SetTexture("_DetailMap", BakeDetailMap(512));
        m.SetTextureScale("_DetailMap", new Vector2(320f, 320f));
        m.SetFloat("_DetailAlbedoScale", 1.2f);
        m.SetFloat("_DetailNormalScale", 0.8f);
        HDMaterial.ValidateMaterial(m);
        Save(m, "terrain_mat");

        MeshObject("Terrain", mesh, m);
    }

    // ------------------------------------------------------------ rocks

    static float N3(Vector3 p, float s)
    {
        return (P(p.x + s, p.y) + P(p.y + s, p.z + 31f) + P(p.z + s, p.x + 77f)) / 3f * 1.7f;
    }

    static Mesh RockMesh(float seed)
    {
        int rings = 10, segs = 20;
        var v = new List<Vector3>();
        var t = new List<int>();
        v.Add(Vector3.up);
        for (int r = 1; r < rings; r++)
        {
            float phi = Mathf.PI * r / rings;
            for (int s = 0; s < segs; s++)
            {
                float th = 2f * Mathf.PI * s / segs;
                v.Add(new Vector3(Mathf.Sin(phi) * Mathf.Cos(th), Mathf.Cos(phi), Mathf.Sin(phi) * Mathf.Sin(th)));
            }
        }
        v.Add(Vector3.down);
        int last = v.Count - 1;
        for (int s = 0; s < segs; s++)
        {
            int s1 = (s + 1) % segs;
            t.Add(0); t.Add(1 + s1); t.Add(1 + s);
            int b = 1 + (rings - 2) * segs;
            t.Add(last); t.Add(b + s); t.Add(b + s1);
        }
        for (int r = 0; r < rings - 2; r++)
        {
            for (int s = 0; s < segs; s++)
            {
                int s1 = (s + 1) % segs;
                int a = 1 + r * segs + s, b = 1 + r * segs + s1;
                int c = a + segs, d = b + segs;
                t.Add(a); t.Add(b); t.Add(c);
                t.Add(b); t.Add(d); t.Add(c);
            }
        }
        for (int i = 0; i < v.Count; i++)
        {
            Vector3 dir = v[i].normalized;
            float k = 1f + N3(dir * 1.2f, seed) * 0.5f + N3(dir * 3.7f, seed + 9f) * 0.14f;
            Vector3 p = dir * k;
            p.y *= 0.72f;
            v[i] = p;
        }
        var mesh = new Mesh();
        mesh.SetVertices(v);
        mesh.SetTriangles(t, 0);
        mesh.RecalculateNormals();
        return mesh;
    }

    static Matrix4x4 RockXform(float x, float z, float s, float sink = 0.25f)
    {
        var rot = Quaternion.Euler(R() * 360f, R() * 360f, R() * 360f);
        var scl = new Vector3(s, s * R(0.65f, 1f), s);
        return Matrix4x4.TRS(new Vector3(x, Height(x, z) - s * sink, z), rot, scl);
    }

    static Texture2D BakeRockTextures(out Texture2D normal)
    {
        int size = 512;
        var hgt = new float[size * size];
        var col = new Color[size * size];
        var rockC = new Color(0.36f, 0.26f, 0.19f);
        var rockDark = new Color(0.17f, 0.12f, 0.095f);
        for (int y = 0; y < size; y++)
        {
            for (int x = 0; x < size; x++)
            {
                float u = (x + 0.5f) / size, v = (y + 0.5f) / size;
                float a = TileFbm(u, v, 5f, 5, 201f) * 0.5f + 0.5f;
                float b = TileFbm(u, v, 21f, 3, 301f) * 0.5f + 0.5f;
                hgt[y * size + x] = a * 0.7f + b * 0.3f;
                Color c = Color.Lerp(rockDark, rockC, a * 0.65f + b * 0.35f);
                c.a = 1f;
                col[y * size + x] = c;
            }
        }
        var albedo = new Texture2D(size, size, TextureFormat.RGBA32, true, false);
        albedo.SetPixels(col);
        albedo.Apply(true);
        Save(albedo, "rock_albedo");

        var npx = new Color[size * size];
        for (int y = 0; y < size; y++)
        {
            for (int x = 0; x < size; x++)
            {
                float h = hgt[y * size + x];
                float hx = hgt[y * size + (x + 1) % size];
                float hy = hgt[((y + 1) % size) * size + x];
                var n = new Vector3((h - hx) * 10f, (h - hy) * 10f, 1f).normalized;
                npx[y * size + x] = new Color(1f, n.y * 0.5f + 0.5f, 1f, n.x * 0.5f + 0.5f);
            }
        }
        normal = new Texture2D(size, size, TextureFormat.RGBA32, true, true);
        normal.SetPixels(npx);
        normal.Apply(true);
        Save(normal, "rock_normal");
        return albedo;
    }

    static void BuildRocks()
    {
        rng = new System.Random(3);
        Texture2D rockNormal;
        Texture2D rockAlbedo = BakeRockTextures(out rockNormal);
        var mat = new Material(Shader.Find("HDRP/Lit"));
        mat.SetColor("_BaseColor", Color.white);
        mat.SetTexture("_BaseColorMap", rockAlbedo);
        mat.SetTexture("_NormalMap", rockNormal);
        mat.SetFloat("_NormalScale", 1.2f);
        mat.SetFloat("_Smoothness", 0.1f);
        mat.SetFloat("_Metallic", 0f);
        mat.SetFloat("_UVBase", 5f); // triplanar, in world space
        mat.SetFloat("_TexWorldScale", 0.35f);
        HDMaterial.ValidateMaterial(mat);
        Save(mat, "rock_mat");

        for (int variant = 0; variant < 3; variant++)
        {
            Mesh rock = RockMesh(20f + variant * 13f);
            var parts = new List<CombineInstance>();
            for (int i = 0; i < 260; i++)
            {
                float r = 2.6f + Mathf.Pow(R(), 1.6f) * 95f;
                float a = R() * Mathf.PI * 2f;
                float s = 0.08f + Mathf.Pow(R(), 4f) * 1.3f;
                if (r > 40f) s *= 2.4f;
                float rx = Mathf.Cos(a) * r, rz = Mathf.Sin(a) * r;
                // Keep the ground by the bush and the camera's line of sight clear.
                if (s > 0.12f && (r < 7f || (Mathf.Abs(rx - 2.5f) < 4f && rz < 0f && rz > -32f)))
                    s = R(0.04f, 0.11f);
                parts.Add(new CombineInstance { mesh = rock, transform = RockXform(rx, rz, s) });
            }
            for (int i = 0; i < 420; i++)
            {
                float r = 0.9f + Mathf.Pow(R(), 1.3f) * 26f;
                float a = R() * Mathf.PI * 2f;
                parts.Add(new CombineInstance { mesh = rock, transform = RockXform(Mathf.Cos(a) * r, Mathf.Sin(a) * r, R(0.02f, 0.075f), 0.1f) });
            }
            if (variant == 0)
            {
                // A few placed boulders for composition.
                parts.Add(new CombineInstance { mesh = rock, transform = RockXform(-3.4f, 2.2f, 1.9f) });
                parts.Add(new CombineInstance { mesh = rock, transform = RockXform(3.9f, 1.3f, 1.15f) });
                parts.Add(new CombineInstance { mesh = rock, transform = RockXform(-5.5f, -1.5f, 0.8f) });
                parts.Add(new CombineInstance { mesh = rock, transform = RockXform(6.5f, 6f, 2.6f) });
                parts.Add(new CombineInstance { mesh = rock, transform = RockXform(-9f, 8f, 3.2f) });
            }
            var combined = new Mesh();
            combined.indexFormat = IndexFormat.UInt32;
            combined.CombineMeshes(parts.ToArray(), true, true);
            combined.RecalculateBounds();
            Save(combined, "rocks_" + variant);
            MeshObject("Rocks" + variant, combined, mat);
        }
    }

    // ------------------------------------------------------------ the bush

    static readonly List<Vector3> bv = new List<Vector3>();
    static readonly List<int> bt = new List<int>();
    static readonly List<Vector3> lv = new List<Vector3>();
    static readonly List<int> lt = new List<int>();

    static Vector3[] Ring(Vector3 center, Vector3 dir, float radius, int sides)
    {
        Vector3 up = Mathf.Abs(dir.y) < 0.95f ? Vector3.up : Vector3.right;
        Vector3 a = Vector3.Cross(dir, up).normalized;
        Vector3 b = Vector3.Cross(dir, a).normalized;
        var o = new Vector3[sides];
        for (int i = 0; i < sides; i++)
        {
            float ang = 2f * Mathf.PI * i / sides;
            o[i] = center + (a * Mathf.Cos(ang) + b * Mathf.Sin(ang)) * radius;
        }
        return o;
    }

    static void Tube(Vector3[] r0, Vector3[] r1)
    {
        int n = r0.Length;
        int b0 = bv.Count;
        bv.AddRange(r0);
        bv.AddRange(r1);
        for (int i = 0; i < n; i++)
        {
            int j = (i + 1) % n;
            bt.Add(b0 + i); bt.Add(b0 + n + i); bt.Add(b0 + j);
            bt.Add(b0 + j); bt.Add(b0 + n + i); bt.Add(b0 + n + j);
        }
    }

    static void AddLeaves(Vector3 p, int count)
    {
        for (int i = 0; i < count; i++)
        {
            Vector3 off = new Vector3(R(-1f, 1f), R(-0.6f, 1f), R(-1f, 1f)) * 0.07f;
            var rot = Quaternion.Euler(R() * 360f, R() * 360f, R() * 360f);
            float s = R(0.7f, 1.4f);
            int b0 = lv.Count;
            lv.Add(p + off + rot * new Vector3(-0.022f, 0f, 0f) * s);
            lv.Add(p + off + rot * new Vector3(0f, 0.009f, 0.004f) * s);
            lv.Add(p + off + rot * new Vector3(0.022f, 0f, 0f) * s);
            lv.Add(p + off + rot * new Vector3(0f, -0.009f, 0.004f) * s);
            lt.Add(b0); lt.Add(b0 + 1); lt.Add(b0 + 2);
            lt.Add(b0); lt.Add(b0 + 2); lt.Add(b0 + 3);
        }
    }

    static void Branch(Vector3 start, Vector3 dir, float length, float radius, int depth)
    {
        int segs = 4;
        Vector3 p = start;
        Vector3 d = dir;
        Vector3[] ring0 = Ring(p, d, radius, 5);
        for (int s = 0; s < segs; s++)
        {
            float rr = radius * Mathf.Lerp(1f, 0.68f, (float)(s + 1) / segs);
            Vector3 bend = new Vector3(R(-1f, 1f), R(-0.3f, 0.6f), R(-1f, 1f));
            d = (d + bend * 0.3f).normalized;
            p += d * (length / segs);
            Vector3[] ring1 = Ring(p, d, rr, 5);
            Tube(ring0, ring1);
            ring0 = ring1;
            if (depth >= 2) AddLeaves(p, 2 + depth * 2);
        }
        if (depth < 4)
        {
            int kids = rng.Next(2, 4);
            for (int k = 0; k < kids; k++)
            {
                Vector3 axis = Vector3.Cross(d, new Vector3(R(-1f, 1f), R(-1f, 1f), R(-1f, 1f)));
                if (axis.magnitude < 0.01f) axis = Vector3.right;
                Vector3 nd = Quaternion.AngleAxis(R(22f, 52f), axis.normalized) * d;
                nd = (nd + Vector3.up * 0.25f).normalized;
                Branch(p, nd, length * R(0.62f, 0.8f), radius * 0.66f, depth + 1);
            }
        }
        else
        {
            AddLeaves(p, 12);
        }
    }

    static void BuildBush()
    {
        rng = new System.Random(42);
        bv.Clear(); bt.Clear(); lv.Clear(); lt.Clear();
        int stems = 7;
        for (int i = 0; i < stems; i++)
        {
            float ang = 2f * Mathf.PI * i / stems + R(-0.3f, 0.3f);
            Vector3 dir = new Vector3(Mathf.Cos(ang) * 0.6f, 1f, Mathf.Sin(ang) * 0.6f).normalized;
            Vector3 b = bushPos + new Vector3(Mathf.Cos(ang) * 0.07f, -0.05f, Mathf.Sin(ang) * 0.07f);
            Branch(b, dir, R(0.5f, 0.75f), 0.036f, 0);
        }

        var wood = new Mesh();
        wood.indexFormat = IndexFormat.UInt32;
        wood.SetVertices(bv);
        wood.SetTriangles(bt, 0);
        wood.RecalculateNormals();
        Save(wood, "bush_wood");
        MeshObject("Bush", wood, Lit("bark_mat", new Color(0.2f, 0.15f, 0.1f), 0.1f, true));

        // Leaves: still green in the middle of the fire.
        var leaves = new Mesh();
        leaves.indexFormat = IndexFormat.UInt32;
        leaves.SetVertices(lv);
        leaves.SetTriangles(lt, 0);
        leaves.RecalculateNormals();
        Save(leaves, "bush_leaves");
        MeshObject("Leaves", leaves, Lit("leaf_mat", new Color(0.13f, 0.19f, 0.06f), 0.3f, true));
    }

    // ------------------------------------------------------------ the fire

    static void BuildFire()
    {
        rng = new System.Random(77);

        // A tiling noise texture for the flames.
        int size = 256;
        var px = new Color[size * size];
        for (int y = 0; y < size; y++)
            for (int x = 0; x < size; x++)
            {
                float n = TileFbm((x + 0.5f) / size, (y + 0.5f) / size, 4.6f, 4, 401f) * 0.5f + 0.5f;
                px[y * size + x] = new Color(n, n, n, 1f);
            }
        var noise = new Texture2D(size, size, TextureFormat.RGBA32, true, true);
        noise.wrapMode = TextureWrapMode.Repeat;
        noise.SetPixels(px);
        noise.Apply(true);
        Save(noise, "flame_noise");

        // Tongues of flame: one quad each, folded into a single mesh.
        var v = new List<Vector3>();
        var uv0 = new List<Vector2>();
        var uv1 = new List<Vector2>();
        var cols = new List<Color>();
        var t = new List<int>();
        int count = 16;
        for (int i = 0; i < count; i++)
        {
            float r = Mathf.Sqrt(R()) * 0.75f;
            float a = R() * Mathf.PI * 2f;
            float y = R(0.05f, 0.9f) * (1f - r * 0.5f);
            float w = R(0.32f, 0.62f);
            float h = R(0.9f, 1.9f) * (1f - r * 0.4f);
            Vector3 basePos = bushPos + new Vector3(Mathf.Cos(a) * r, y, Mathf.Sin(a) * r);
            var c = new Color(R(), R(0.8f, 1.3f) * 0.5f, 0f, 1f);
            int b0 = v.Count;
            for (int k = 0; k < 4; k++)
            {
                float cu = (k == 1 || k == 2) ? 1f : 0f;
                float cv = (k >= 2) ? 1f : 0f;
                v.Add(basePos);
                uv0.Add(new Vector2(cu, cv));
                uv1.Add(new Vector2((cu - 0.5f) * w, cv * h));
                cols.Add(c);
            }
            t.Add(b0); t.Add(b0 + 1); t.Add(b0 + 2);
            t.Add(b0); t.Add(b0 + 2); t.Add(b0 + 3);
        }
        var mesh = new Mesh();
        mesh.SetVertices(v);
        mesh.SetUVs(0, uv0);
        mesh.SetUVs(1, uv1);
        mesh.SetColors(cols);
        mesh.SetTriangles(t, 0);
        mesh.bounds = new Bounds(bushPos + Vector3.up * 1.5f, new Vector3(6f, 6f, 6f));
        Save(mesh, "flames_mesh");

        var flameMat = new Material(Shader.Find("Moses/Flame"));
        flameMat.SetTexture("_NoiseTex", noise);
        flameMat.SetFloat("_Intensity", 40f);
        Save(flameMat, "flame_mat");
        var flames = MeshObject("Flames", mesh, flameMat);
        flames.GetComponent<MeshRenderer>().shadowCastingMode = ShadowCastingMode.Off;

        // Embers rising on the evening wind.
        var emberMat = new Material(Shader.Find("Moses/Ember"));
        emberMat.SetFloat("_Intensity", 120f);
        Save(emberMat, "ember_mat");

        var ego = new GameObject("Embers");
        ego.transform.position = bushPos + Vector3.up * 0.8f;
        var ps = ego.AddComponent<ParticleSystem>();
        ps.Stop(true, ParticleSystemStopBehavior.StopEmittingAndClear);
        var main = ps.main;
        main.duration = 10f;
        main.loop = true;
        main.prewarm = true;
        main.startLifetime = 5f;
        main.startSpeed = new ParticleSystem.MinMaxCurve(0.4f, 2.2f);
        main.startSize = new ParticleSystem.MinMaxCurve(0.012f, 0.04f);
        main.maxParticles = 600;
        main.simulationSpace = ParticleSystemSimulationSpace.World;
        var em = ps.emission;
        em.rateOverTime = 56f;
        var sh = ps.shape;
        sh.shapeType = ParticleSystemShapeType.Cone;
        sh.angle = 32f;
        sh.radius = 0.6f;
        sh.rotation = new Vector3(-90f, 0f, 0f);
        var force = ps.forceOverLifetime;
        force.enabled = true;
        force.space = ParticleSystemSimulationSpace.World;
        force.x = 0.18f;
        force.y = 0.55f;
        force.z = -0.05f;
        var nz = ps.noise;
        nz.enabled = true;
        nz.strength = 0.22f;
        nz.frequency = 0.5f;
        var col = ps.colorOverLifetime;
        col.enabled = true;
        var g = new Gradient();
        g.SetKeys(
            new[] { new GradientColorKey(new Color(1f, 0.9f, 0.6f), 0f), new GradientColorKey(new Color(1f, 0.45f, 0.12f), 0.55f), new GradientColorKey(new Color(0.7f, 0.12f, 0f), 1f) },
            new[] { new GradientAlphaKey(1f, 0f), new GradientAlphaKey(1f, 0.55f), new GradientAlphaKey(0f, 1f) });
        col.color = g;
        var pr = ego.GetComponent<ParticleSystemRenderer>();
        pr.renderMode = ParticleSystemRenderMode.Billboard;
        pr.sharedMaterial = emberMat;
        pr.shadowCastingMode = ShadowCastingMode.Off;
        ps.Simulate(6f, true, true, true);

        // The fire as a light, inside the bush, so the branches throw shadows.
        var lgo = new GameObject("FireLight");
        lgo.transform.position = bushPos + Vector3.up * 0.85f;
        var l = lgo.AddComponent<Light>();
        l.type = LightType.Point;
        var hd = lgo.AddComponent<HDAdditionalLightData>();
        l.color = new Color(1f, 0.56f, 0.22f);
        l.lightUnit = LightUnit.Lumen;
        l.intensity = 2000f;
        l.range = 38f;
        l.shadows = LightShadows.Soft;
        hd.volumetricDimmer = 0.5f;
    }

    // ------------------------------------------------------------ the shepherd

    static Mesh Lathe(float rBottom, float rTop, float height, int segs)
    {
        var v = new List<Vector3>();
        var t = new List<int>();
        for (int s = 0; s < segs; s++)
        {
            float a = 2f * Mathf.PI * s / segs;
            var d = new Vector3(Mathf.Cos(a), 0f, Mathf.Sin(a));
            v.Add(d * rBottom - Vector3.up * height * 0.5f);
            v.Add(d * rTop + Vector3.up * height * 0.5f);
        }
        for (int s = 0; s < segs; s++)
        {
            int a = s * 2, b = ((s + 1) % segs) * 2;
            t.Add(a); t.Add(a + 1); t.Add(b);
            t.Add(b); t.Add(a + 1); t.Add(b + 1);
        }
        var m = new Mesh();
        m.SetVertices(v);
        m.SetTriangles(t, 0);
        m.RecalculateNormals();
        return m;
    }

    static void Part(Transform parent, string name, Mesh mesh, Material mat, Vector3 pos, Vector3 scale, Vector3 rotDeg)
    {
        var go = MeshObject(name, mesh, mat, parent);
        go.transform.localPosition = pos;
        go.transform.localRotation = Quaternion.Euler(rotDeg);
        go.transform.localScale = scale;
    }

    static void BuildFigure()
    {
        // A placeholder for scale and story: a robed shepherd seen from behind,
        // barefoot, his sandals set down beside him. No face is modelled.
        var root = new GameObject("Shepherd").transform;
        float fx = -1.9f, fz = -4.6f;
        root.position = new Vector3(fx, Height(fx, fz) - 0.02f, fz);
        root.LookAt(new Vector3(bushPos.x, root.position.y, bushPos.z), Vector3.up);

        var cloth = Lit("cloth_mat", new Color(0.3f, 0.25f, 0.2f), 0.05f, true);
        var cloak = Lit("cloak_mat", new Color(0.23f, 0.12f, 0.09f), 0.05f, true);
        var wood = Lit("staff_mat", new Color(0.17f, 0.12f, 0.08f), 0.15f, true);

        Mesh sphere = Resources.GetBuiltinResource<Mesh>("Sphere.fbx");
        Mesh capsule = Resources.GetBuiltinResource<Mesh>("Capsule.fbx");
        Mesh cylinder = Resources.GetBuiltinResource<Mesh>("Cylinder.fbx");
        Mesh cube = Resources.GetBuiltinResource<Mesh>("Cube.fbx");

        Part(root, "Robe", Save(Lathe(0.27f, 0.15f, 1.36f, 24), "fig_robe"), cloth, new Vector3(0f, 0.68f, 0f), new Vector3(1f, 1f, 0.8f), Vector3.zero);
        Part(root, "Shoulders", sphere, cloak, new Vector3(0f, 1.36f, 0f), new Vector3(0.48f, 0.24f, 0.32f), Vector3.zero);
        Part(root, "Head", sphere, cloth, new Vector3(0f, 1.59f, 0f), new Vector3(0.21f, 0.23f, 0.22f), Vector3.zero);
        Part(root, "HeadCloth", sphere, cloak, new Vector3(0f, 1.61f, -0.02f), new Vector3(0.25f, 0.25f, 0.26f), Vector3.zero);
        Part(root, "Drape", Save(Lathe(0.19f, 0.12f, 0.34f, 20), "fig_drape"), cloak, new Vector3(0f, 1.42f, -0.05f), new Vector3(1f, 1f, 0.7f), Vector3.zero);
        Part(root, "Cloak", Save(Lathe(0.27f, 0.2f, 0.95f, 24), "fig_cloak"), cloak, new Vector3(0f, 0.9f, -0.05f), new Vector3(1f, 1f, 0.75f), Vector3.zero);
        Part(root, "Arm", capsule, cloth, new Vector3(0.25f, 1.17f, 0.07f), new Vector3(0.11f, 0.275f, 0.11f), new Vector3(-25f, 0f, 22f));
        Part(root, "Staff", cylinder, wood, new Vector3(0.36f, 0.94f, 0.16f), new Vector3(0.036f, 0.95f, 0.036f), new Vector3(3f, 0f, -2f));
        Part(root, "SandalA", cube, wood, new Vector3(-0.42f, 0.03f, -0.12f), new Vector3(0.095f, 0.02f, 0.25f), new Vector3(0f, -18f, 0f));
        Part(root, "SandalB", cube, wood, new Vector3(-0.55f, 0.03f, -0.02f), new Vector3(0.095f, 0.02f, 0.25f), new Vector3(0f, 25f, 0f));
    }

    // ------------------------------------------------------------ sky, light, air

    static T AddOverride<T>(VolumeProfile profile) where T : VolumeComponent
    {
        var c = profile.Add<T>(false);
        AssetDatabase.AddObjectToAsset(c, profile);
        return c;
    }

    static Cubemap BakeStars(int size)
    {
        rng = new System.Random(9);
        var cube = new Cubemap(size, TextureFormat.RGBAHalf, false);
        var px = new Color[size * size];
        for (int face = 0; face < 6; face++)
        {
            for (int y = 0; y < size; y++)
            {
                for (int x = 0; x < size; x++)
                {
                    float u = (x + 0.5f) / size * 2f - 1f;
                    float v = (y + 0.5f) / size * 2f - 1f;
                    // Texels near the cube's corners cover less sky; thin them out to match.
                    float weight = 1f / Mathf.Pow(1f + u * u + v * v, 1.5f);
                    Color c = Color.black;
                    if (R() < 0.0011f * weight)
                    {
                        float b = R();
                        float lum = 0.15f + 2.5f * b * b * b;
                        c = new Color(0.9f * lum, 0.95f * lum, 1f * lum, 1f);
                    }
                    px[y * size + x] = c;
                }
            }
            cube.SetPixels(px, (CubemapFace)face);
        }
        cube.Apply(false);
        return Save(cube, "stars");
    }

    static void BuildEnvironment()
    {
        var profile = ScriptableObject.CreateInstance<VolumeProfile>();
        Save(profile, "sky_and_air");

        var env = AddOverride<VisualEnvironment>(profile);
        env.skyType.Override((int)SkyType.PhysicallyBased);
        env.skyAmbientMode.Override(SkyAmbientMode.Dynamic);

        var sky = AddOverride<PhysicallyBasedSky>(profile);
        sky.spaceEmissionTexture.Override(BakeStars(1024));
        sky.spaceEmissionMultiplier.Override(10f);
        sky.horizonTint.Override(new Color(1f, 0.5f, 0.3f));
        sky.zenithTint.Override(new Color(0.16f, 0.3f, 1f));

        var clouds = AddOverride<VolumetricClouds>(profile);
        clouds.enable.Override(true);
        clouds.cloudPreset = VolumetricClouds.CloudPresets.Sparse;

        var fog = AddOverride<Fog>(profile);
        fog.enabled.Override(true);
        fog.meanFreePath.Override(700f);
        fog.baseHeight.Override(shelfH - 20f);
        fog.maximumHeight.Override(shelfH + 220f);
        fog.enableVolumetricFog.Override(true);
        fog.anisotropy.Override(0.5f);
        fog.depthExtent.Override(160f);

        var exposure = AddOverride<Exposure>(profile);
        exposure.mode.Override(ExposureMode.Fixed);
        exposure.fixedExposure.Override(3f);

        var bloom = AddOverride<Bloom>(profile);
        bloom.threshold.Override(0f);
        bloom.intensity.Override(0.25f);
        bloom.scatter.Override(0.45f);

        var tone = AddOverride<Tonemapping>(profile);
        tone.mode.Override(TonemappingMode.ACES);

        var shadows = AddOverride<HDShadowSettings>(profile);
        shadows.maxShadowDistance.Override(300f);

        var gi = AddOverride<GlobalIllumination>(profile);
        gi.enable.Override(true);

        EditorUtility.SetDirty(profile);

        var vgo = new GameObject("SkyAndAir");
        var vol = vgo.AddComponent<Volume>();
        vol.isGlobal = true;
        vol.sharedProfile = profile;

        // The sun, already below the horizon. It drives the colour of the sky.
        var sgo = new GameObject("Sun");
        sgo.transform.rotation = Quaternion.LookRotation(-SunDir, Vector3.up);
        var sun = sgo.AddComponent<Light>();
        sun.type = LightType.Directional;
        sgo.AddComponent<HDAdditionalLightData>();
        sun.color = Color.white;
        sun.lightUnit = LightUnit.Lux;
        sun.intensity = 1700f;
        sun.shadows = LightShadows.Soft;

        // The afterglow: a weak, warm light from where the sun went down.
        AddFill("Afterglow", new Vector3(SunDir.x, 0.07f, SunDir.z).normalized, new Color(1f, 0.52f, 0.3f), 2.5f);
        // The last light of the sky: a faint, cool fill from above.
        AddFill("SkyFill", new Vector3(-0.5f, 0.7f, -0.5f).normalized, new Color(0.4f, 0.55f, 1f), 4f);
    }

    static void AddFill(string name, Vector3 toward, Color color, float lux)
    {
        var go = new GameObject(name);
        go.transform.rotation = Quaternion.LookRotation(-toward, Vector3.up);
        var l = go.AddComponent<Light>();
        l.type = LightType.Directional;
        var hd = go.AddComponent<HDAdditionalLightData>();
        hd.interactsWithSky = false;
        l.color = color;
        l.lightUnit = LightUnit.Lux;
        l.intensity = lux;
        l.shadows = LightShadows.None;
    }

    // ------------------------------------------------------------ camera

    static Vector3 OnGround(float x, float z, float above) { return new Vector3(x, Height(x, z) + above, z); }

    static void BuildCamera()
    {
        // 0: the bush with the land behind it. 1: wide, the mountain over the bush. 2: close.
        FillViews();

        var go = new GameObject("Camera");
        go.tag = "MainCamera";
        cam = go.AddComponent<Camera>();
        var hd = go.AddComponent<HDAdditionalCameraData>();
        hd.antialiasing = HDAdditionalCameraData.AntialiasingMode.TemporalAntialiasing;
        cam.nearClipPlane = 0.05f;
        cam.farClipPlane = 3000f;
        ApplyView(0);
    }

    static void FillViews()
    {
        views.Clear();
        views.Add((OnGround(2.8f, -10.5f, 1.05f), bushPos + new Vector3(-0.6f, 1.9f, 0f), 42f));
        views.Add((OnGround(4f, -17f, 1f), bushPos + new Vector3(-6f, 11f, 40f), 52f));
        views.Add((OnGround(1.3f, -3.4f, 0.9f), bushPos + new Vector3(0f, 0.95f, 0f), 38f));
    }

    // Scene facts the exporter needs.
    public static void PrepareForExport(out Vector3 bush, out List<(Vector3 pos, Vector3 target, float fov)> v)
    {
        shelfH = BaseHeight(0f, 0f);
        bushPos = new Vector3(0f, Height(0f, 0f), 0f);
        FillViews();
        bush = bushPos;
        v = views;
    }

    static void ApplyView(int i)
    {
        cam.fieldOfView = views[i].fov;
        cam.transform.position = views[i].pos;
        cam.transform.LookAt(views[i].target, Vector3.up);
    }

    // ------------------------------------------------------------ screenshots

    static void Shots(string dir)
    {
        Directory.CreateDirectory(dir);
        var rt = new RenderTexture(1920, 1080, 24, RenderTextureFormat.ARGB32, RenderTextureReadWrite.sRGB);
        rt.Create();
        cam.targetTexture = rt;
        var tex = new Texture2D(1920, 1080, TextureFormat.RGB24, false);
        for (int i = 0; i < views.Count; i++)
        {
            ApplyView(i);
            for (int f = 0; f < 48; f++) cam.Render();
            RenderTexture.active = rt;
            tex.ReadPixels(new Rect(0, 0, 1920, 1080), 0, 0);
            tex.Apply();
            RenderTexture.active = null;
            string path = Path.Combine(dir, "shot_" + i + ".png");
            File.WriteAllBytes(path, tex.EncodeToPNG());
            Debug.Log("LOOKTEST saved " + path);
        }
        cam.targetTexture = null;
    }
}
