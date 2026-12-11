using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.Text;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;

// Writes the look-test scene out as plain files (OBJ meshes, PNG textures and
// one JSON file of scene facts) so that another engine can load the very
// same shapes.   Unity -batchmode -projectPath . -executeMethod LookTestExport.Export -quit
public static class LookTestExport
{
    static string F(float v) { return v.ToString("0.#####", CultureInfo.InvariantCulture); }
    static string V(Vector3 v) { return "[" + F(v.x) + "," + F(v.y) + "," + F(v.z) + "]"; }

    class Group
    {
        public StringBuilder sb = new StringBuilder();
        public int offset = 0;
    }

    public static void Export()
    {
        EditorSceneManager.OpenScene("Assets/LookTest.unity");
        string dir = Path.GetFullPath(Path.Combine(Directory.GetCurrentDirectory(), "../look-test-unreal/source"));
        Directory.CreateDirectory(dir);

        // Meshes, grouped by material, with every transform baked in. Units are metres, Y is up.
        var groups = new Dictionary<string, Group>();
        foreach (var mf in Object.FindObjectsByType<MeshFilter>(FindObjectsSortMode.None))
        {
            var mr = mf.GetComponent<MeshRenderer>();
            if (mr == null || mr.sharedMaterial == null || mf.sharedMesh == null) continue;
            string mat = mr.sharedMaterial.name.Replace("_mat", "");
            if (mat == "flame") continue;
            if (!groups.ContainsKey(mat)) groups[mat] = new Group();
            var g = groups[mat];
            Mesh m = mf.sharedMesh;
            Matrix4x4 l2w = mf.transform.localToWorldMatrix;
            Matrix4x4 nrm = l2w.inverse.transpose;
            var verts = m.vertices;
            var normals = m.normals;
            var uvs = m.uv;
            bool hasUv = uvs != null && uvs.Length == verts.Length;
            for (int i = 0; i < verts.Length; i++)
            {
                Vector3 p = l2w.MultiplyPoint3x4(verts[i]);
                g.sb.Append("v ").Append(F(p.x)).Append(' ').Append(F(p.y)).Append(' ').Append(F(p.z)).Append('\n');
            }
            for (int i = 0; i < verts.Length; i++)
            {
                Vector3 n = nrm.MultiplyVector(normals[i]).normalized;
                g.sb.Append("vn ").Append(F(n.x)).Append(' ').Append(F(n.y)).Append(' ').Append(F(n.z)).Append('\n');
            }
            for (int i = 0; i < verts.Length; i++)
            {
                Vector2 uv = hasUv ? uvs[i] : Vector2.zero;
                g.sb.Append("vt ").Append(F(uv.x)).Append(' ').Append(F(uv.y)).Append('\n');
            }
            var tris = m.triangles;
            for (int i = 0; i < tris.Length; i += 3)
            {
                int a = tris[i] + 1 + g.offset, b = tris[i + 1] + 1 + g.offset, c = tris[i + 2] + 1 + g.offset;
                g.sb.Append("f ").Append(a).Append('/').Append(a).Append('/').Append(a).Append(' ')
                    .Append(b).Append('/').Append(b).Append('/').Append(b).Append(' ')
                    .Append(c).Append('/').Append(c).Append('/').Append(c).Append('\n');
            }
            g.offset += verts.Length;
        }
        foreach (var kv in groups)
            File.WriteAllText(Path.Combine(dir, kv.Key + ".obj"), "o " + kv.Key + "\n" + kv.Value.sb);

        // Textures.
        SavePng(dir, "terrain_albedo", false);
        SavePng(dir, "rock_albedo", false);
        SavePng(dir, "flame_noise", false);
        SavePng(dir, "rock_normal", true);
        SavePng(dir, "detail_map", true, "sand_normal");

        // Scene facts.
        Vector3 bush;
        List<(Vector3 pos, Vector3 target, float fov)> views;
        LookTest.PrepareForExport(out bush, out views);
        var js = new StringBuilder();
        js.Append("{\n  \"units\": \"metres, Y up, left-handed (Unity)\",\n");
        js.Append("  \"bush\": ").Append(V(bush)).Append(",\n");
        js.Append("  \"fire_light\": ").Append(V(bush + Vector3.up * 0.85f)).Append(",\n");
        js.Append("  \"sun_dir\": [0.55,-0.045,0.83],\n");
        js.Append("  \"views\": [");
        for (int i = 0; i < views.Count; i++)
            js.Append(i > 0 ? "," : "").Append("\n    {\"pos\": ").Append(V(views[i].pos)).Append(", \"target\": ").Append(V(views[i].target)).Append(", \"fov\": ").Append(F(views[i].fov)).Append("}");
        js.Append("\n  ],\n  \"flames\": [");
        var fm = AssetDatabase.LoadAssetAtPath<Mesh>("Assets/Generated/flames_mesh.asset");
        var fv = fm.vertices;
        var fuv1 = new List<Vector2>();
        fm.GetUVs(1, fuv1);
        var fc = fm.colors;
        for (int i = 0; i < fv.Length; i += 4)
            js.Append(i > 0 ? "," : "").Append("\n    {\"base\": ").Append(V(fv[i])).Append(", \"width\": ").Append(F(fuv1[i + 1].x * 2f)).Append(", \"height\": ").Append(F(fuv1[i + 2].y)).Append(", \"phase\": ").Append(F(fc[i].r)).Append(", \"speed\": ").Append(F(fc[i].g * 2f)).Append("}");
        js.Append("\n  ],\n  \"embers\": [");
        var ps = Object.FindFirstObjectByType<ParticleSystem>();
        ps.Simulate(6f, true, true, true);
        var parts = new ParticleSystem.Particle[ps.main.maxParticles];
        int emberCount = ps.GetParticles(parts);
        for (int i = 0; i < emberCount; i++)
        {
            Color32 c = parts[i].GetCurrentColor(ps);
            js.Append(i > 0 ? "," : "").Append("\n    {\"pos\": ").Append(V(parts[i].position)).Append(", \"size\": ").Append(F(parts[i].GetCurrentSize(ps)))
                .Append(", \"color\": [").Append(c.r).Append(',').Append(c.g).Append(',').Append(c.b).Append(',').Append(c.a).Append("]}");
        }
        js.Append("\n  ]\n}\n");
        File.WriteAllText(Path.Combine(dir, "scene.json"), js.ToString());
        Debug.Log("LOOKTEST export done: " + dir + " embers=" + emberCount);
    }

    // Normal maps are stored for Unity with X in alpha and Y in green; write them as ordinary RGB normals.
    static void SavePng(string dir, string asset, bool isPackedNormal, string outName = null)
    {
        var tex = AssetDatabase.LoadAssetAtPath<Texture2D>("Assets/Generated/" + asset + ".asset");
        var px = tex.GetPixels();
        if (isPackedNormal)
        {
            for (int i = 0; i < px.Length; i++)
            {
                float x = px[i].a * 2f - 1f, y = px[i].g * 2f - 1f;
                float z = Mathf.Sqrt(Mathf.Clamp01(1f - x * x - y * y));
                px[i] = new Color(x * 0.5f + 0.5f, y * 0.5f + 0.5f, z * 0.5f + 0.5f, 1f);
            }
        }
        var o = new Texture2D(tex.width, tex.height, TextureFormat.RGBA32, false, true);
        o.SetPixels(px);
        o.Apply();
        File.WriteAllBytes(Path.Combine(dir, (outName ?? asset) + ".png"), o.EncodeToPNG());
    }
}
