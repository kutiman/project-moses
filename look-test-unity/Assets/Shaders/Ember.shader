// A glowing ember: a soft additive dot, coloured by the particle.
Shader "Moses/Ember"
{
    Properties
    {
        _Intensity ("Intensity", Float) = 200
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

            CBUFFER_START(UnityPerMaterial)
            float _Intensity;
            CBUFFER_END

            struct Attributes
            {
                float3 positionOS : POSITION;
                float2 uv : TEXCOORD0;
                float4 color : COLOR;
            };

            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float2 uv : TEXCOORD0;
                float4 color : COLOR;
            };

            Varyings vert(Attributes i)
            {
                Varyings o;
                o.positionCS = TransformWorldToHClip(TransformObjectToWorld(i.positionOS));
                o.uv = i.uv;
                o.color = i.color;
                return o;
            }

            float4 frag(Varyings i) : SV_Target
            {
                float r = length(i.uv - 0.5) * 2.0;
                float dotShape = pow(saturate(1.0 - r), 3.0);
                float3 col = i.color.rgb * i.color.a * dotShape * _Intensity * GetCurrentExposureMultiplier();
                return float4(col, 1.0);
            }
            ENDHLSL
        }
    }
}
