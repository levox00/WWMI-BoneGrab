// 4 s at 40 Hz, newest first. 0..6 contain live state, 7..167 plot points.
Texture1D<float4> Params : register(t120);
Buffer<float4> Samples : register(t42);
Buffer<float4> Previous : register(t43);
RWBuffer<float4> History : register(u5);

[numthreads(1,1,1)]
void main(uint3 tid:SV_DispatchThreadID)
{
    float now = Params[236].x;
    bool reset = Params[236].y > 0.5;
    float gain = Params[236].z;
    float4 last = reset ? 0 : Previous[1];
    float dt = now - last.y;
    reset = reset || !(dt >= 0 && dt < 0.25);
    uint key = 0;
    // Require a valid point on each side, preferring the merged pose. Stick to the same profile until it disappears.
    uint count;
    Samples.GetDimensions(count);
    [loop] for (uint i=0; i<count/4u; i++) {
        uint off=i*4;
        if ((Samples[off].w==0 && Samples[off+1].w==0) ||
            (Samples[off+2].w==0 && Samples[off+3].w==0)) continue;
        if (key==0 || (i/2)==((uint)max(last.x-1,0)/2)) key=i+1;
        if ((i/2)==((uint)max(last.x-1,0)/2)) break;
    }
    reset = reset || key!=uint(last.x) || key==0;
    float2 peak=0;
    float speed=0;
    float cap=0;
    [unroll] for(uint j=0;j<4;j++) {
        float4 m=key==0 ? 0 : Samples[(max(key,1u)-1)*4+j];
        peak=max(peak,float2(length(m.xyz),abs(m.w)-1));
        if (m.w<0) cap=1;
        if (!reset && dt>0 && m.w!=0 && Previous[3+j].w!=0) speed=max(speed,length(m.xyz-Previous[3+j].xyz)/max(dt,.002));
        History[3+j]=m;
    }
    float hold=reset ? 0 : max(last.w-dt,0);
    if(speed>0.35) hold=0.18;
    float status=key==0 ? 0 : (hold>0 ? 2 : 1);
    float elapsed=reset ? 0 : last.z+dt*40;
    uint steps=(uint)floor(elapsed);
    float4 pointNow=float4(peak,cap,key!=0?1:0);
    History[0]=float4(peak,cap,status);
    History[1]=float4(key,now,frac(elapsed),hold);
    float peakMax=max(peak.x,peak.y);
    [loop] for(uint k=0;k<=160;k++) {
        float4 q = 0;
        if (k==0) q=pointNow;
        else if (!reset) {
            if(k<steps) q=lerp(pointNow,Previous[7],(float)k/max(steps,1u));
            else q=Previous[7+k-steps];
        }
        History[k+7]=q;
        peakMax=max(peakMax,max(q.x,q.y));
    }
    // One scale for both curves. A high excursion stays visible for four seconds.
    History[2]=float4(max(1,ceil(peakMax*2.0)*0.5),gain,0,0);
}
