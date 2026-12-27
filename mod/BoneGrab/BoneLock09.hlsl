// Distances in fractions of the screen height. The ring in Hint09 has
// NDC half size .038, and its centre line is at UV radius 1/2.1.
Texture1D<float4> Params : register(t120);
Texture2D<float4> Pick : register(t46);
RWBuffer<float4> Result : register(u5);
groupshared float4 Shared[1024];

bool validHit(float4 m){
    return m.w>.5 && m.x>=1 && m.y>=1 && m.y<=1024 && m.z>0;
}
bool better(float4 a,float4 b){
    if(a.x!=b.x) return a.x<b.x;
    if(a.y!=b.y) return a.y>b.y;
    if(a.w!=b.w) return a.w<b.w;
    return a.z<b.z;
}

[numthreads(32,32,1)]
void main(uint3 tid:SV_DispatchThreadID, uint lane:SV_GroupIndex) {
    uint w,h;
    Pick.GetDimensions(w,h);
    float4 cfg=Params[241];
    float2 size=max(float2(w,h),1.0);
    float2 pos=(cfg.xy*float2(.5,-.5)+.5)*size;
    float2 scale=float2(max(cfg.z,.01),1)/size;
    const float radius=.038/2.1;
    int2 lo=max(int2(0,0),int2(floor(pos-radius/scale)));
    int2 hi=min(int2(w,h),int2(ceil(pos+radius/scale)));
    float4 best=float4(1.e30,0,-1,-1);
    [loop] for(int y=lo.y+int(tid.y);y<hi.y;y+=32){
        [loop] for(int x=lo.x+int(tid.x);x<hi.x;x+=32){
            float2 delta=(float2(x,y)+.5-pos)*scale;
            float ds=dot(delta,delta);
            if(ds>radius*radius) continue;
            float4 m=Pick.Load(int3(x,y,0));
            if(!validHit(m)) continue;
            float4 c=float4(ds,m.z,float2(x,y));
            if(better(c,best)) best=c;
        }
    }
    Shared[lane]=best;
    GroupMemoryBarrierWithGroupSync();
    [unroll] for(uint step=512;step>0;step>>=1){
        if(lane<step){
            float4 b=Shared[lane+step];
            if(better(b,Shared[lane])) Shared[lane]=b;
        }
        GroupMemoryBarrierWithGroupSync();
    }
    float4 pick=Shared[0];
    bool found=pick.z>=0;
    float4 hit=0;
    if(found) hit=Pick.Load(int3(int2(pick.zw),0));
    // Check whether the candidate is only a detached speck on this part of
    // the screen. A different model using the same joint number is unrelated.
    float4 counts=0;
    [loop] for(uint sy=tid.y;sy<h;sy+=32u){
        [loop] for(uint sx=tid.x;sx<w;sx+=32u){
            float4 m=Pick.Load(int3(sx,sy,0));
            if(!found){
                counts.w=max(counts.w,validHit(m)?6.0:-m.w);
            }else if(all(m.xy==hit.xy) && validHit(m)){
                float2 d=(float2(sx,sy)-pick.zw)*scale;
                float r2=dot(d,d);
                if(r2<=.08*.08) counts.x++;
                else if(r2<=.16*.16) counts.y++;
                else counts.z++;
            }
        }
    }
    GroupMemoryBarrierWithGroupSync();
    Shared[lane]=counts;
    GroupMemoryBarrierWithGroupSync();
    [unroll] for(uint stride=512;stride>0;stride>>=1){
        if(lane<stride){
            float4 a=Shared[lane], b=Shared[lane+stride];
            Shared[lane]=float4(a.xyz+b.xyz,max(a.w,b.w));
        }
        GroupMemoryBarrierWithGroupSync();
    }
    if(lane) return;
    float4 total=Shared[0];
    float4 marker=0;
    if(w==0 || h==0 || cfg.w<.5){
        hit=float4(0,0,0,(w==0 || h==0)?-4:(cfg.w<0?-7:-5));
    }else if(!found){
        hit.w=-max(1.0,total.w);
    }else if(total.z>=8 && total.z>3*total.x && total.z>4*total.y){
        hit=float4(0,0,0,-8);
    }else{
        marker=float4((pick.zw+.5)/size*float2(2,-2)+float2(-1,1),sqrt(pick.x),1);
    }
    Result[0]=hit;
    Result[1]=marker;
}
