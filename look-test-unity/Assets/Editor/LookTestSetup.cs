using System.IO;
using UnityEditor;
using UnityEngine;
using UnityEngine.Rendering;
using UnityEngine.Rendering.HighDefinition;

// Step 1 of the Unity look test: switch the project to linear colour and
// the High Definition Render Pipeline.
public static class LookTestSetup
{
    public static void Setup()
    {
        PlayerSettings.colorSpace = ColorSpace.Linear;
        Directory.CreateDirectory("Assets/Generated");
        var asset = ScriptableObject.CreateInstance<HDRenderPipelineAsset>();
        AssetDatabase.CreateAsset(asset, "Assets/Generated/HDRP.asset");
        var so = new SerializedObject(asset);
        var p = so.FindProperty("m_RenderPipelineSettings.supportSSGI");
        if (p != null) p.boolValue = true;
        so.ApplyModifiedPropertiesWithoutUndo();
        GraphicsSettings.defaultRenderPipeline = asset;
        EditorUtility.SetDirty(asset);
        AssetDatabase.SaveAssets();
        Debug.Log("LOOKTEST setup done, pipeline = " + GraphicsSettings.defaultRenderPipeline);
    }
}
