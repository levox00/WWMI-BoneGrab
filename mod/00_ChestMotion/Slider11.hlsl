// ChestMotion 0.8 | reference coordinates 420 x 224
Texture1D<float4> Params : register(t120);
struct Vertex { float4 position : SV_Position; float2 xy : TEXCOORD0; };
#ifdef VERTEX_SHADER
Vertex main(uint id : SV_VertexID) {
    float2 uv = float2(id & 1, id >> 1);
    float4 rect = Params[87];
    Vertex v;
    v.position = float4((uv * rect.xy + rect.zw)*float2(2,-2)+float2(-1,1),0,1);
    v.xy = uv * float2(420,224);
    return v;
}
#endif
#ifdef PIXEL_SHADER
Texture2D<float4> TypeImage : register(t100);
float coverage(float d, float aa) { return saturate(0.5 - d/aa); }
float box(float2 p, float2 size, float radius) {
    float2 q = abs(p) - size + radius;
    return length(max(q,0)) + min(max(q.x,q.y),0) - radius;
}
float tex(float2 p) {
    float2 s = p*3-0.5;
    int2 i = int2(floor(s));
    float2 r = frac(s);
    float4 samples = float4(TypeImage.Load(int3(i,0)).r, TypeImage.Load(int3(i+int2(1,0),0)).r,
        TypeImage.Load(int3(i+int2(0,1),0)).r, TypeImage.Load(int3(i+1,0)).r);
    return lerp(lerp(samples.x,samples.y,r.x), lerp(samples.z,samples.w,r.x), r.y);
}
float label(float2 p, float mark, float aa) {
    float2 o = float2(aa,aa)*0.245;
    float2 uv = p + float2(mark*18, 38);
    return 0.25*(tex(uv+o)+tex(uv-o)+tex(uv+float2(o.x,-o.y))+tex(uv+float2(-o.x,o.y)));
}
float4 main(Vertex v) : SV_Target {
    float2 p = v.xy;
    float aa = max(fwidth(p.x),0.38);
    float3 controls = Params[88].xyz;
    float gain = clamp(controls.x,0,3);
    float active = max(controls.y,controls.z);
    float trackX = 36 + gain*116;
    float3 gold = float3(1.0,0.812,0.496);
    float3 ivory = float3(1,0.97,0.906);
    float d = box(p - float2(210,112),float2(202,104),15);
    float alpha = coverage(d,aa);
    float3 color = lerp(float3(0.114,0.122,0.156),float3(0.066,0.074,0.1),saturate(p.y/216));
    color += float3(0.055,0.036,0.003)*saturate(1-length((p-float2(32,8))/float2(260,100)));
    color = lerp(color, float3(0.42,0.39,0.335),coverage(-d-1,aa)*0.85);
    if(p.y<55) {
        float2 w = p-float2(39,37);
        float bar = min(box(w,float2(1.5,10),1.5),box(float2(abs(w.x)-5,w.y),float2(1.45,6.1),1.45));
        bar = min(bar,box(float2(abs(w.x)-10,w.y),float2(1.35,2.7),1.35));
        color=lerp(color,gold,coverage(bar,aa));
        if(p.x>54 && p.x<244 && p.y>19 && p.y<54) {
            float2 uv = p - float2(55,19);
            float2 q = float2(aa,aa)*0.245;
            float t = (tex(uv+q)+tex(uv-q)+tex(uv+float2(-q.x,q.y))+tex(uv+float2(q.x,-q.y)))*0.25;
            color = lerp(color,ivory,t);
        }
        if(p.y>19 && p.y<54 && p.x>=325 && p.x<391) {
            uint val = (uint)floor(gain*100+0.5);
            float x=p.x-325;
            float off= x<14?0:(x<21?14:(x<35?21:(x<49?35:49)));
            uint glyph = x<14 ? val/100 : (x<21 ? 10 : (x<35 ? (val/10)%10 : (x<49 ? val%10 : 11)));
            float halfWidth = glyph==10 ? 3.5 : (glyph==11 ? 8.5 : 7);
            float2 uv = float2(x-off+9-halfWidth,p.y-19);
            color=lerp(color,gold,label(uv,glyph,aa));
        }
    }
    float2 t = p - float2(210,76);
    float rail=coverage(box(t,float2(176.5,2.5),2.5),aa);
    color=lerp(color, p.x<trackX ? gold : float3(0.297,0.307,0.358)+0.05*active,rail);
    float tick = coverage(length(p-float2(152,76))-1.65,aa);
    color=lerp(color, gain>1?float3(0.36,0.25,0.1):ivory,tick);
    float r=length(p-float2(trackX,76));
    color=lerp(color,gold,0.18*active*coverage(r-16,aa));
    color=lerp(color,float3(0.1,0.1,0.13),coverage(r-10-active,aa));
    color=lerp(color,gold,coverage(r-8.5-active,aa));
    color=lerp(color,ivory,coverage(r-5.8-active,aa));
    // Rows use the same local coordinates as the F7 input hit boxes.
    if(p.y>97 && p.x>=26 && p.x<394){
        float3 mint=float3(.43,.91,.75);
        color=lerp(color,float3(.26,.27,.32),coverage(abs(p.y-102)-.5,aa));
        float2 uv=float2(p.x-24,p.y-103+79);
        float2 q=float2(aa,aa)*.245;
        float ink=(tex(uv+q)+tex(uv-q)+tex(uv+float2(-q.x,q.y))+tex(uv+float2(q.x,-q.y)))*.25;
        if(p.y<105 || p.y>207)ink=0;
        if(p.y<135){
            float badge=coverage(box(p-float2(178,121),float2(62,11),5),aa);
            color=lerp(color,gold,.115*badge);
            color=lerp(color,p.x<112?ivory:gold,ink);
        }else if(p.y<=207){
            uint mode=(uint)Params[88].w;
            bool child=p.y<171;
            bool on=(mode&(child?1u:2u))!=0u;
            float2 sw=p-float2(369,child?153:189);
            color=lerp(color,lerp(ivory,float3(.78,.81,.87),.45),ink);
            color=lerp(color,on?mint:float3(.295,.32,.38),coverage(box(sw,float2(21,11),11),aa));
            float knob=length(sw-float2(on?10:-10,0));
            color=lerp(color,on?float3(.06,.18,.16):float3(.94,.94,.96),coverage(knob-8,aa));
        }
    }
    float shadow=0.28*saturate(1-max(d-1.0,0)/7);
    return float4(color*alpha, max(shadow,0.977*alpha));
}
#endif
