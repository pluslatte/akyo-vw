Shader "pluslatte/akyo_vw"
{
    Properties
    {
        _MainTex ("Texture", 2D) = "white" {}
        _AcColor ("AcColor", Color) = (1, 1, 1, 1)
        _ColorA ("ColorA", Color) = (1, 0, 0, 1)
        _ColorB ("ColorB", Color) = (0, 1, 0, 1)
    }
    SubShader
    {
        Tags { "RenderType"="Opaque" }
        LOD 100

        Pass
        {
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag

            #include "UnityCG.cginc"

            struct appdata
            {
                float4 vertex : POSITION;
                float2 uv : TEXCOORD0;
            };

            struct v2f
            {
                float2 uv : TEXCOORD0;
                float4 vertex : SV_POSITION;
                float3 pos : TEXCOORD1;
            };

            sampler2D _MainTex;
            float4 _MainTex_ST;
            float3 _AcColor;
            float3 _ColorA;
            float3 _ColorB;

            v2f vert (appdata v)
            {
                v2f o;
                o.vertex = UnityObjectToClipPos(v.vertex);
                o.uv = TRANSFORM_TEX(v.uv, _MainTex);
                o.pos = v.vertex;
                return o;
            }

            float3 cyl2des(float3 cyl) //"cyl" consists of float3(r, theta, h)
            {
                float3 des;
                des.y = cyl.b;
                des.xz = float2(cyl.r * cos(cyl.g), cyl.r * sin(cyl.g));
                return des;
            }

            float3 des2cyl(float3 des)
            {
                float3 cyl;
                cyl.b = des.y;
                cyl.r = length(des.xz);
                cyl.g = atan2(des.z, des.x);
                return cyl;
            }

            float2x2 rotate(float theta)
            {
                return float2x2(cos(theta), -sin(theta), sin(theta), cos(theta));
            }

            float4 frag (v2f i) : SV_Target
            {
                float4 tex = tex2D(_MainTex, i.uv);
                float4 col = float4(0,0,0,1);
                float3 cylPos = des2cyl(i.pos);
                
                float3 rotPos = i.pos;
                rotPos.xz = mul(rotate(_Time.x), rotPos.xz);
                
                float mainMask = 1. - saturate(cylPos.b * 7.5 - sin(cylPos.g + _Time.y) * .1);
                float subMask = saturate(cylPos.b * 10 - sin(rotPos.x * 10 + _Time.y) * .5);
                float subMask2 = 1. - saturate((cylPos.b - .1235) * 7.5 - sin(cylPos.g + _Time.y) * .1);

                float texMask = 1. - length(tex.rgb);
                float3 glow = _AcColor * smoothstep(0.5, 0.6, texMask);
                float glowBoost = 18 * (sin(_Time.y) * .4 + .6) * (sin(frac(_Time.w) * 12) * .1 + .9);
                glow *= glowBoost;

                float3 cocktail = lerp(_ColorA, _ColorB, subMask);
                cocktail += tex.rgb * smoothstep(.4, .0, i.pos.y + .4);

                col.rgb = cocktail * smoothstep(.0, .5, mainMask);//lerp(glow, cocktail, mainMask);
                col.rgb += glow * smoothstep(1.0, .1, subMask2);
                return col;
            }
            ENDCG
        }
    }
}
