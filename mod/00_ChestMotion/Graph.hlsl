// ChestMotion 0.3 | Live trace in model units.
Texture1D<float4> Params : register(t120);
struct Vertex { float4 pos : SV_Position; float2 p : TEXCOORD0; };
#ifdef VERTEX_SHADER
Vertex main(uint id : SV_VertexID){
    Vertex v;
    float2 uv=float2(id&1,id>>1);
    float4 rect=Params[237];
    v.p=uv*float2(420,220);
    v.pos=float4((rect.zw+uv*rect.xy)*float2(2,-2)+float2(-1,1),0,1);
    return v;
}
#endif
#ifdef PIXEL_SHADER
Texture2D<float4> Atlas : register(t100);
Buffer<float4> H : register(t102);
float box(float2 p,float2 b,float radius) {
    float2 d=abs(p)-b+radius;
    return min(max(d.x,d.y),0)+length(max(d,0))-radius;
}
float lineAA(float d,float aa){return saturate(.5-d/aa);}
float sampleText(float2 v){
    float2 xy=v*3-.5;
    int2 i=int2(floor(xy));
    float2 f=frac(xy);
    float4 m=float4(Atlas.Load(int3(i,0)).r,Atlas.Load(int3(i+int2(1,0),0)).r,
        Atlas.Load(int3(i+int2(0,1),0)).r,Atlas.Load(int3(i+1,0)).r);
    return lerp(lerp(m.x,m.y,f.x),lerp(m.z,m.w,f.x),f.y);
}
float ink(float2 p,float aa){
    float2 s=float2(.245,-.245)*aa;
    return .25*(sampleText(p+s)+sampleText(p-s)+sampleText(p+s.xx)+sampleText(p-s.xx));
}
// Atlas row 220 contains 12 glyphs in 16 x 26 cells. Right-align whole digits.
float num(float2 p,float value,float aa,int fraction,bool times){
    if(p.y<0 || p.y>=26 || p.x<0 || p.x>=62) return 0;
    uint v=(uint)floor(value*(fraction==2?100.0:10.0)+0.5);
    int slot=(int)floor((p.x+(p.x>=22?5:0))/11);
    if(p.x>=22 && p.x<28)slot=2;
    uint tens=v/(fraction==2?1000:100);
    if(slot==0 && tens==0) return 0;
    int endSlot=2+fraction;
    if(slot>endSlot+(times?1:0)) return 0;
    uint glyph=slot==0?tens:(slot==1?(v/(fraction==2?100:10))%10:
        (slot==2?10:(slot>endSlot?11:(slot==3 && fraction==2?(v/10)%10:v%10))));
    float cx=slot==2?25:slot*11+5.5-(slot>2?5:0);
    return ink(float2(16*glyph+8+p.x-cx,220+p.y),aa);
}
float2 segment(float2 q,float2 a,float2 b) {
    float2 v=b-a;
    float2 r=q.yy-a;
    float2 t=saturate((v*r + q.x*2.15)/(v*v+2.15*2.15));
    float2 x=q.x-2.15*t;
    float2 y=r-v*t;
    return sqrt(x*x+y*y);
}
float4 main(Vertex v):SV_Target {
    float2 p=v.p;
    float aa=max(fwidth(p.x),.4);
    float4 now=H[0], metric=H[2];
    float scale=max(metric.x,1.0);
    bool valid=now.w>0.5;
    float3 mint=float3(.40,.90,.83);
    float3 gold=float3(1,.812,.496);
    float3 white=float3(.99,.97,.935);
    float3 dim=float3(.65,.68,.75);
    float3 red=float3(1,.54,.39);
    float3 status=now.w>1.5?mint:(valid?gold:dim);
    float d=box(p-float2(210,110),float2(202,102),15);
    float3 bg=lerp(float3(.114,.122,.156),float3(.063,.072,.10),p.y/220);
    bg=lerp(bg,float3(.42,.39,.335),lineAA(-d-1,aa)*.88);
    if(p.y<49) {
        bg=lerp(bg,status,lineAA(length(p-float2(32,32))-4,aa));
        if(p.x>=40 && p.x<164 && p.y>=19 && p.y<45)
            bg=lerp(bg,white,ink(float2(p.x-40,248+26*now.w+p.y-19),aa));
        if(now.z>.5){
            bg=lerp(bg,red*.28,lineAA(box(p-float2(200,32),float2(30,11),6),aa));
            if(p.x>=170 && p.x<230 && p.y>=19 && p.y<45)
                bg=lerp(bg,red,ink(float2(p.x-170+160,p.y-19+248),aa));
        }
        if(Params[238].x>.5 && p.x>=222 && p.x<316 && p.y>=19 && p.y<45)
            bg=lerp(bg,dim,ink(float2(p.x-222+228,p.y-19+248),aa));
        bg=lerp(bg,gold,num(p-float2(332,19),metric.y,aa,2,true));
    }
    if(p.y>=49 && p.y<81) {
        float2 k=p-float2(p.x<210?36:228,63);
        float3 tint=p.x<210?mint:gold;
        bg=lerp(bg,tint,lineAA(box(k,float2(8,1.5),1.5),aa));
        bg=lerp(bg,white,ink(p,aa));
        float2 loc=p-float2(p.x<210?130:322,50);
        if(valid)bg=lerp(bg,tint,num(loc,p.x<210?now.x:now.y,aa,2,false));
        else bg=lerp(bg,dim,lineAA(box(loc-float2(35,13),float2(6,1),1),aa));
    }
    if(p.y>=81 && p.y<186) {
        if(p.x<54 && valid)bg=lerp(bg,dim,num(float2((p.x-18)*1.32,(p.y-84)*1.32),scale,aa*1.32,1,false));
        if(p.x>=57 && p.x<=389 && p.y>=91 && p.y<=177){
            float gy=abs(frac((p.y-91)/21.5+.5)-.5)*21.5;
            float gx=abs(frac((p.x-57)/83+.5)-.5)*83;
            bg=lerp(bg,dim,.14*lineAA(min(gy,gx)-.5,aa));
        }
        if(valid && p.x>=54 && p.x<=394){
            float at=(389-p.x)/2.075;
            int k=clamp((int)floor(at),0,159);
            float2 dist=999;
            [unroll]for(int j=-1;j<=1;j++){
                int idx=clamp(k+j,0,159);
                float4 a=H[7+idx],b=H[8+idx];
                if(a.w>.5 && b.w>.5) {
                    float2 f=177-a.xy*86/scale;
                    float2 g=177-b.xy*86/scale;
                    dist=min(dist,segment(float2((at-idx)*2.15,p.y),f,g));
                }
            }
            float4 a=H[7+k],b=H[8+k];
            if(a.w>.5 && b.w>.5 && at>=0 && at<=160 && p.y<177){
                float2 y=177-lerp(a.xy,b.xy,saturate(at-k))*86/scale;
                bg+=.088*gold*saturate((p.y-y.y)*.55)*saturate((177-p.y)/60);
                if(a.z>.5 && p.y<88 && p.y>85) bg=red;
            }
            bg=lerp(bg,mint,lineAA(dist.x-1.10,aa));
            bg=lerp(bg,gold,lineAA(dist.y-1.28,aa));
            float2 dd=float2(p.y,p.y)-177+now.xy*86/scale;
            float2 dots=sqrt(dd*dd+(p.x-389)*(p.x-389));
            bg=lerp(bg,mint,lineAA(dots.x-3.0,aa));
            bg=lerp(bg,gold,lineAA(dots.y-3.1,aa));
        }
        if(!valid && p.y>=120 && p.y<146) {
            float stage = clamp(Params[238].y,0,3);
            float2 uv = float2(p.x,330+stage*26+p.y-120);
            bg=lerp(bg,dim,ink(uv,aa));
        }
    }
    if(p.y>=161)bg=lerp(bg,dim,ink(p,aa));
    float alpha=lineAA(d,aa);
    return float4(bg*alpha,max(.23*saturate(1-max(d,0)/7),.98*alpha));
}
#endif
