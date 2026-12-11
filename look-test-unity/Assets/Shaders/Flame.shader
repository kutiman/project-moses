// One tongue of flame per quad. Each quad turns to face the camera.
// Vertex data: POSITION = base of the flame, TEXCOORD1 = corner offset,
// COLOR.r = phase, COLOR.g = speed / 2.
Shader "Moses/Flame"
{
    Properties
    {
        _NoiseTex ("Noise", 2D) = "gray" {}
        _Intensity ("Intensity", Float) = 60
    }
    SubShader
    {
        Tags { "RenderPipeline"="HDRenderPipeline" "Queue"="Transparent" "RenderType"="Transparent" }
        Pass
        {
            Name "ForwardOnly"
            Tags { "LightMode"="ForwardOnly" }
            Blend One One
            ZWrite Off
            Cull Off

            HLSLPROGRAM
            #pragma target 4.5
            #pragma vertex vert
            #pragma fragment frag
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Common.hlsl"
            #include "Packages/com.unity.render-pipelines.high-definition/Runtime/ShaderLibrary/ShaderVariables.hlsl"

            TEXTURE2D(_NoiseTex);
            SAMPLER(sampler_NoiseTex);
            CBUFFER_START(UnityPerMaterial)
            float4 _NoiseTex_ST;
            float _Intensity;
            CBUFFER_END

            struct Attributes
            {
                float3 positionOS : POSITION;
                float2 uv : TEXCOORD0;
                float2 corner : TEXCOORD1;
                float4 color : COLOR;
            };

            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float2 uv : TEXCOORD0;
                float2 phaseSpeed : TEXCOORD1;
            };

            Varyings vert(Attributes i)
            {
                Varyings o;
                float phase = i.color.r;
                float speed = i.color.g * 2.0;
                float y = i.uv.y;
                float sway = sin(_Time.y * 1.7 * speed + phase * 40.0) * 0.07 + sin(_Time.y * 3.1 * speed + phase * 17.0) * 0.035;
                float3 base = TransformObjectToWorld(i.positionOS);
                float3 right = normalize(float3(UNITY_MATRIX_V[0].x, 0.0, UNITY_MATRIX_V[0].z));
                float3 p = base + right * (i.corner.x + sway * y * y * 0.6) + float3(0.0, 1.0, 0.0) * i.corner.y;
                o.positionCS = TransformWorldToHClip(p);
                o.uv = i.uv;
                o.phaseSpeed = float2(phase, speed);
                return o;
            }

            float4 frag(Varyings i) : SV_Target
            {
                float phase = i.phaseSpeed.x;
                float t = _Time.y * i.phaseSpeed.y;
                float y = i.uv.y;           // 0 at the base, 1 at the tip
                float vy = 1.0 - y;
                float x = (i.uv.x - 0.5) * 2.0;

                float n1 = SAMPLE_TEXTURE2D(_NoiseTex, sampler_NoiseTex, float2(i.uv.x * 0.55 + phase * 3.7, vy * 0.45 + t * 0.55 + phase)).r;
                float n2 = SAMPLE_TEXTURE2D(_NoiseTex, sampler_NoiseTex, float2(i.uv.x * 1.2 - phase * 1.3, vy * 0.9 + t * 1.0)).r;
                float n = n1 * 0.65 + n2 * 0.35;

                x += (n2 - 0.5) * 0.9 * y;

                float prof = max(pow(y, 0.22) * pow(1.0 - y, 0.9) * 1.55, 0.001);
                float body = 1.0 - abs(x) / (0.75 * prof);
                float v = body + (n - 0.5) * 1.3 * (0.45 + y) - y * 0.35;

                float a = smoothstep(0.0, 0.35, v) * 0.75 * smoothstep(0.0, 0.3, y);
                float heat = saturate(v) * (1.0 - y * 0.7);
                float3 edgeCol = float3(0.52, 0.01, 0.0002);
                float3 midCol = float3(1.0, 0.21, 0.007);
                float3 coreCol = float3(1.0, 0.85, 0.45);
                float3 col = lerp(edgeCol, midCol, smoothstep(0.0, 0.35, heat));
                col = lerp(col, coreCol, smoothstep(0.5, 0.95, heat));

                return float4(col * a * _Intensity * GetCurrentExposureMultiplier(), 1.0);
            }
            ENDHLSL
        }
    }
}
