Texture1D<float4> Params : register(t120);
Buffer<float4> BoneLock : register(t101);
struct V { float4 pos : SV_Position; float2 uv : TEXCOORD0; };
#ifdef VERTEX_SHADER
V main(uint id : SV_VertexID) {
    V v;
    v.uv = float2(id&1,(id>>1)&1);
    if (Params[234].x>.5) {
        float2 q = (v.uv-.5)*float2(2,-2);
        float2 center=Params[233].xy;
        if(Params[232].z>=4 && BoneLock[1].w>.5) center=BoneLock[1].xy;
        v.pos=float4(center+q*float2(.038/max(Params[232].w,1.e-3),.038),0,1);
        v.uv.x+=2;
        return v;
    }
    float2 size = Params[232].xy;
    float2 loc = float2(0.5,min(0.82,1-size.y*0.5))+(v.uv-0.5)*size;
    v.pos=float4(loc.x*2-1,1-2*loc.y,0,1);
    return v;
}
#endif
#ifdef PIXEL_SHADER

Texture2D<float4> Atlas : register(t100);

float readMask(float2 xy) {
    float2 p=xy*3-0.5;
    int2 a=int2(floor(p));
    float2 f=frac(p);
    return lerp(lerp(Atlas.Load(int3(a,0)).r,Atlas.Load(int3(a+int2(1,0),0)).r,f.x),
      lerp(Atlas.Load(int3(a+int2(0,1),0)).r,Atlas.Load(int3(a+1,0)).r,f.x),f.y);
}
float4 main(V v) : SV_Target {
    float2 p=v.uv*float2(396,58);
    int status=int(Params[232].z);
    if(status>=4) {
        float code=BoneLock[0].w;
        if(code<.5) status=(code>=0) ? 3 : 5+clamp((int)(-code),1,8);
    }
    if(v.uv.x>1.5) {
        float2 q=(v.uv-float2(2.5,.5))*float2(2.1,-2.1);
        float px=max(fwidth(q.x),.0001);
        float ring=abs(length(q)-1)/px;
        float dotDist=length(q)/px;
        float3 tint=(status==3||status>5)?float3(1,.36,.25):(status==4?float3(.44,.94,.76):float3(1,.82,.52));
        float edge=max(saturate(2.35-ring),saturate(4.5-dotDist));
        float fill=max(saturate(1.05-ring),saturate(3.2-dotDist));
        return float4(lerp(float3(.045,.065,.09),tint,fill),edge*(status==0?.45:.85));
    }
    float aa=max(fwidth(p.x),0.35);
    float2 b=abs(p-float2(198,29))-float2(185,16);
    float d=length(max(b,0))+min(max(b.x,b.y),0)-10;
    float3 accent=(status==4)?float3(.44,.94,.76):((status==0 || status==5)?float3(.99,.82,.52):float3(1,.63,.36));
    float3 bg=lerp(float3(.075,.08,.11),float3(.155,.155,.171),1-v.uv.y);
    bg=lerp(bg,accent*.5,saturate(.5+(d+1)/aa));
    float rr=length(p-float2(22,29));
    bg=lerp(bg,accent,saturate(.5+(4-rr)/aa));
    float2 q=p+float2(0,status*58);
    float2 k=float2(.245,-.245)*aa;
    float ink=.25*(readMask(q+k)+readMask(q-k)+readMask(q+k.xx)+readMask(q-k.xx));
    bg=lerp(bg,p.y<28?float3(1,.985,.94):float3(.85,.85,.86),ink);
    return float4(bg,saturate(.5-d/aa)*.96);
}
#endif
