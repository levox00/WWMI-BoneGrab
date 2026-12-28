// A fresh copy of the input skeleton on each pass. No feedback into the game.
Texture1D<float4> Params:register(t120);
cbuffer LocalPose:register(b8) {float4 localRows[768];}
Buffer<float4> Merged:register(t45);
Buffer<float4> Camera:register(t48);
Buffer<float4> Lock:register(t46);
RWBuffer<float4> OutPose:register(u6);
// Each bit denotes one joint of one merged or local palette. Only isolated hair
// influences and identified soft pairs may overshoot. Default to critical damping.
float flexibility(uint model, uint bone) {
    float response = 0.0;
    uint flag = 1u << (bone & 31u);
    uint word = bone >> 5u;
    if (model == 2578830u) {
        if (word == 0u && (flag & 0x80003000u) != 0u) response = 1.00;
        if (word == 1u && (flag & 0x64742fau) != 0u) response = 1.00;
        if (word == 2u && (flag & 0x80420d82u) != 0u) response = 1.00;
        if (word == 3u && (flag & 0x19618470u) != 0u) response = 1.00;
        if (word == 4u && (flag & 0x1806u) != 0u) response = 1.00;
    }
    if (model == 12565752u) {
        if (word == 0u && (flag & 0xfc0fa03eu) != 0u) response = 0.80;
        if (word == 1u && (flag & 0x398u) != 0u) response = 0.80;
        if (word == 1u && (flag & 0xfffd8000u) != 0u) response = 1.00;
        if (word == 2u && (flag & 0xffu) != 0u) response = 1.00;
        if (word == 3u && (flag & 0x58000000u) != 0u) response = 0.55;
        if (word == 4u && (flag & 0x8000000u) != 0u) response = 0.55;
    }
    if (model == 9001153u) {
        if (word == 0u && (flag & 0xfc0fa03eu) != 0u) response = 0.80;
        if (word == 1u && (flag & 0x398u) != 0u) response = 0.80;
        if (word == 1u && (flag & 0xfffd8000u) != 0u) response = 1.00;
        if (word == 2u && (flag & 0xffu) != 0u) response = 1.00;
        if (word == 3u && (flag & 0x2c0u) != 0u) response = 0.55;
        if (word == 4u && (flag & 0x40u) != 0u) response = 0.55;
    }
    if (model == 14650576u) {
        if (word == 0u && (flag & 0xfe1fbc3eu) != 0u) response = 0.80;
        if (word == 1u && (flag & 0x3ffu) != 0u) response = 0.80;
    }
    if (model == 2664119u) {
        if (word == 0u && (flag & 0x3fffff7eu) != 0u) response = 1.00;
    }
    if (model == 9727890u) {
        if (word == 1u && (flag & 0x3fu) != 0u) response = 0.80;
        if (word == 0u && (flag & 0x1fffffefu) != 0u) response = 0.80;
    }
    if (model == 1282163u) {
        if (word == 0u && (flag & 0x3fff8u) != 0u) response = 1.00;
    }
    if (model == 3001320u) {
        if (word == 0u && (flag & 0xfffffba0u) != 0u) response = 0.80;
        if (word == 1u && (flag & 0x3fffffffu) != 0u) response = 0.80;
    }
    if (model == 2427863u) {
        if (word == 0u && (flag & 0x1f3au) != 0u) response = 1.00;
    }
    if (model == 7183581u) {
        if (word == 0u && (flag & 0xfc41ffb2u) != 0u) response = 0.80;
        if (word == 1u && (flag & 0x1fffu) != 0u) response = 0.80;
    }
    if (model == 6710874u) {
        if (word == 0u && (flag & 0xfffffff8u) != 0u) response = 1.00;
        if (word == 1u && (flag & 0xffffffffu) != 0u) response = 1.00;
        if (word == 2u && (flag & 0x3u) != 0u) response = 1.00;
    }
    if (model == 14105042u) {
        if (word == 0u && (flag & 0xfffdfffeu) != 0u) response = 0.80;
        if (word == 1u && (flag & 0x3u) != 0u) response = 0.80;
    }
    if (model == 60074u) {
        if (word == 0u && (flag & 0xfffff7ffu) != 0u) response = 1.00;
        if (word == 1u && (flag & 0x1ffu) != 0u) response = 1.00;
    }
    if (model == 9073659u) {
        if (word == 0u && (flag & 0x3fff3feu) != 0u) response = 0.80;
        if (word == 0u && (flag & 0xdc000000u) != 0u) response = 1.00;
        if (word == 1u && (flag & 0xf7bfu) != 0u) response = 1.00;
        if (word == 5u && (flag & 0x3c000u) != 0u) response = 0.55;
    }
    if (model == 8942786u) {
        if (word == 0u && (flag & 0xfdfff07cu) != 0u) response = 0.80;
        if (word == 1u && (flag & 0x7f8u) != 0u) response = 0.80;
        if (word == 1u && (flag & 0xecf800u) != 0u) response = 1.00;
        if (word == 2u && (flag & 0x5f4f4u) != 0u) response = 1.00;
        if (word == 3u && (flag & 0x6c00000u) != 0u) response = 0.55;
    }
    if (model == 9558509u) {
        if (word == 0u && (flag & 0xffffc6u) != 0u) response = 0.80;
        if (word == 3u && (flag & 0x3u) != 0u) response = 0.55;
        if (word == 4u && (flag & 0x1200u) != 0u) response = 0.55;
    }
    if (model == 7217254u) {
        if (word == 0u && (flag & 0xf82fff0fu) != 0u) response = 0.80;
        if (word == 1u && (flag & 0x1du) != 0u) response = 0.80;
        if (word == 1u && (flag & 0xff00u) != 0u) response = 1.00;
        if (word == 5u && (flag & 0xf000u) != 0u) response = 0.55;
    }
    if (model == 11990843u) {
        if (word == 0u && (flag & 0xfe796u) != 0u) response = 0.80;
        if (word == 1u && (flag & 0xffffffe2u) != 0u) response = 1.00;
        if (word == 0u && (flag & 0x6fe00000u) != 0u) response = 1.00;
        if (word == 2u && (flag & 0xdedu) != 0u) response = 1.00;
        if (word == 5u && (flag & 0x78000u) != 0u) response = 0.55;
    }
    if (model == 694784u) {
        if (word == 0u && (flag & 0x8u) != 0u) response = 0.55;
        if (word == 1u && (flag & 0x400006u) != 0u) response = 0.55;
    }
    if (model == 6807917u) {
        if (word == 0u && (flag & 0x180030u) != 0u) response = 0.55;
    }
    if (model == 10590224u) {
        if (word == 0u && (flag & 0xc0000000u) != 0u) response = 0.55;
        if (word == 1u && (flag & 0x40000002u) != 0u) response = 0.55;
    }
    return response;
}

// Elapsed time, duration under tension, and filtered radial release speed.
// No game state is written. Each draw uses the unmodified source skeleton.
float returnFactor(float softness, float distance, float3 state) {
    float t = state.x;
    if (t <= 0.0) return 1.0;
    if (t >= 1.4) return 0.0;
    float stretch = saturate(distance / 15.6);
    float held = saturate(state.y / 1.25);
    float rate = clamp(state.z, -9.0, 5.0);
    // Critical damping for structural bones. No overshoot, even after a flick.
    float k = 34.0 - 11.0 * stretch + 3.0 * held;
    float rigid = (1.0 + k*t) * exp(-k*t);
    if (softness <= 0.0) return rigid;
    // A longer hold dissipates the initial impulse. A longer excursion
    // produces a larger, slower rebound. Small displacements stay quiet.
    float damping = 14.0 - 7.5 * stretch + 3.5 * held + 3.0 * (1.0 - softness);
    float frequency = 23.0 - 8.0 * stretch + 2.0 * held;
    float impulse = rate * (1.0 - 0.65 * held);
    float swing = exp(-damping*t) * (cos(frequency*t) +
                   (damping+impulse) * sin(frequency*t) / frequency);
    float blend = softness * (0.35 + 0.65 * smoothstep(0.0,0.65,stretch));
    return lerp(rigid,swing,blend);
}

// Five words per joint: parent, root and region, DFS interval, rest centre.
Buffer<uint> Hierarchy : register(t47);
uint findPage(uint model) {
    uint count; Hierarchy.GetDimensions(count);
    if(count<13320u) return 0;
    [loop] for(uint j=0;j<64;j++){
        uint i=((model+j)&4095u)*2u;
        uint key=Hierarchy[i];
        if(!key)break;
        if(key==model){
            uint p=Hierarchy[i+1];
            if(p>=8192u && p<=count-5128u)return p;
            break;
        }
    }
    return 0;
}
uint info(uint p,uint k){return Hierarchy[p+5*k];}
bool containsJoint(uint p,uint i,uint j){
    uint a=Hierarchy[p+5*i+1], b=Hierarchy[p+5*j+1]&1023u;
    return (a&1023u)<=b && b<=((a>>10u)&1023u);
}
float3 centre(uint p,uint i,bool merged){
    uint o=p+5*i+2, b=3*i;
    float4 v=float4(asfloat(uint3(Hierarchy[o],Hierarchy[o+1],Hierarchy[o+2])),1);
    float3 result=0;
    if(merged){
        result=float3(dot(v,Merged[b]),dot(v,Merged[b+1]),dot(v,Merged[b+2]));
    }else if(i<256u){
        result=float3(dot(v,localRows[b]),dot(v,localRows[b+1]),dot(v,localRows[b+2]));
    }
    return result;
}
float3 turn(float3 v,float3 axis,float angle){
    float s,c; sincos(angle,s,c);
    return v*c+cross(axis,v)*s+axis*(dot(axis,v)*(1-c));
}
// Rotate all rows about a joint without scaling the weighted mesh.
float3 perpendicular(float3 v) {
    return normalize(cross(v,abs(v.z)<.85?float3(0,0,1):float3(1,0,0)));
}
float4 arcRotation(float3 from,float3 to) {
    float3 axis=cross(from,to);
    float s=length(axis), c=dot(from,to);
    if(s<1.e-6) return float4(perpendicular(from),c<0?3.14159265:0);
    return float4(axis/s,atan2(s,c));
}
float3 rotated(float3 v,float4 r) {return turn(v,r.xyz,r.w);}
void transformJoint(float3 oldPivot,float3 newPivot,float4 r,
                    inout float4 a,inout float4 b,inout float4 c) {
    float3 t=rotated(float3(a.w,b.w,c.w)-oldPivot,r)+newPivot;
    float3 x=rotated(float3(a.x,b.x,c.x),r);
    float3 y=rotated(float3(a.y,b.y,c.y),r);
    float3 z=rotated(float3(a.z,b.z,c.z),r);
    a=float4(x.x,y.x,z.x,t.x);
    b=float4(x.y,y.y,z.y,t.y);
    c=float4(x.z,y.z,z.z,t.z);
}

// Two rigid spans about the animated elbow/knee. Keep twist and accessory
// joints on their original span. Only the picked side can reach this path.
void solveLimb(uint p,uint k,uint id,uint root,uint region,bool merged,uint bones,
               float3 drag,float3 startPos,float3 endPos,
               inout float4 a,inout float4 b,inout float4 c) {
    float3 chord=endPos-startPos;
    float span=length(chord);
    float3 aim=chord+drag;
    float reach=length(aim);
    float3 dir=reach>.0001?aim/reach:chord/span;
    float best=1.e10;
    uint joint=root,j=k;
    float3 mid=startPos;
    // Aim near the anatomical hinge, not an arbitrary twist bone halfway
    // down a short upper-arm grab. Centres are estimated from skin weights.
    float3 restRoot=asfloat(uint3(Hierarchy[p+5*root+2],Hierarchy[p+5*root+3],Hierarchy[p+5*root+4]));
    float hinge=(region>=3u?.43:.27)*abs(restRoot.z);
    [loop] for(uint h=0;h<48 && j!=root;h++){
        uint up=info(p,j)&2047u;
        if(!up || up>bones)return;
        j=up-1;
        if(j==root)break;
        uint o=p+5*j+2;
        float3 rest=asfloat(uint3(Hierarchy[o],Hierarchy[o+1],Hierarchy[o+2]));
        float dist=length(rest-restRoot);
        float3 candidate=centre(p,j,merged);
        float l=length(candidate-startPos), r=length(endPos-candidate);
        float score=abs(dist-hinge);
        if(l>.05 && r>.05 && l+r<240 && score<best){
            best=score; joint=j; mid=candidate;
        }
    }
    if(j!=root)return;
    if(joint==root){
        transformJoint(startPos,startPos,arcRotation(chord/span,dir),a,b,c);
        return;
    }
    // Give the final finger/toe link its own rotation. The base of this
    // link must lie in the two-span reach shell around the hip/shoulder.
    uint tipBase=(info(p,k)&2047u)-1u;
    float3 basePos=centre(p,tipBase,merged), tip=endPos-basePos;
    float t=length(tip), outer=length(mid-startPos)+length(basePos-mid);
    float inner=abs(length(mid-startPos)-length(basePos-mid));
    bool terminal=tipBase!=joint && t>.05 && t<.16*abs(restRoot.z) &&
                  length(basePos-mid)>.05 && length(basePos-startPos)>.1;
    float3 tipNew=tip;
    if(terminal){
        float3 v0=tip/t;
        float3 wanted=tip+drag;
        float4 localRot=arcRotation(v0,length(wanted)>.001?normalize(wanted):v0);
        localRot.w*=.45;
        float3 facing=rotated(v0,localRot);
        float radius=clamp(reach,max(.001,max(inner-t,t-outer)),outer+t);
        float divisor=2.*radius*t;
        float lo=clamp((radius*radius+t*t-outer*outer)/divisor,-1.,1.);
        float hi=clamp((radius*radius+t*t-inner*inner)/divisor,lo,1.);
        float cosine=reach>=outer+t?1.:clamp(dot(facing,dir),lo,hi);
        float3 tangent=facing-dir*dot(facing,dir);
        if(dot(tangent,tangent)<1.e-8)tangent=perpendicular(dir);
        tipNew=t*(cosine*dir+sqrt(max(0.,1.-cosine*cosine))*normalize(tangent));
        aim=dir*radius-tipNew;
        reach=length(aim);
        endPos=basePos;
        chord=endPos-startPos;
        span=length(chord);
        dir=reach>.0001?aim/reach:chord/span;
    }
    float3 upper=mid-startPos, lower=endPos-mid;
    float u=length(upper), v=length(lower);
    float d=clamp(reach,max(.0001,abs(u-v)),u+v);
    float along=clamp((d*d+(u-v)*(u+v))/(2*d),-u,u);
    float height=sqrt(max(0.,(u-along)*(u+along)));
    if(reach>=u+v){along=u;height=0;}
    float3 initial=chord/span;
    float3 pole=upper-initial*dot(initial,upper);
    // Keep the animated bend plane as the target moves. Give a perfectly
    // straight chain a stable knee/elbow side when it first contracts.
    if(dot(pole,pole)<1.e-6){
        float3 pref=float3(0,region>=3u?1.:-1.,0);
        pole=pref-initial*dot(pref,initial);
        if(dot(pole,pole)<1.e-6)pole=perpendicular(initial);
    }
    pole=rotated(normalize(pole),arcRotation(initial,dir));
    float3 upperNew=dir*along+pole*height;
    float3 lowerNew=dir*d-upperNew;
    if(terminal && containsJoint(p,k,id)){
        transformJoint(basePos,startPos+dir*d,arcRotation(tip/t,tipNew/t),a,b,c);
    }else if(id!=joint && containsJoint(p,joint,id)){
        transformJoint(mid,startPos+upperNew,arcRotation(lower/v,normalize(lowerNew)),a,b,c);
    }else{
        transformJoint(startPos,startPos,arcRotation(upper/u,normalize(upperNew)),a,b,c);
    }
}

// Start at the selected point and accumulate rotated segments towards the fixed anchor.
// Adjacent centres retain their distance, including when the rest pose is already bent.
void bend(uint page,uint k,uint id,uint flags,bool merged,uint bones,float3 drag,
          inout float4 a,inout float4 b,inout float4 c){

    uint p=(flags&12u)?page:0;
    uint source=p?info(p,k):0;
    uint region=source>>21u;
    if(region==7u && (flags&12u)==12u && (Hierarchy[p+5*k+1]&0x100000u)!=0u){
        k=(source>>11u)&1023u;
        source=info(p,k);
    }
    bool self=k==id;
    if(!source || region==6u){
        if(self){a.w+=drag.x;b.w+=drag.y;c.w+=drag.z;}
        return;
    }
    if((info(p,id)>>11u)!=(source>>11u))return;
    bool child=!self && containsJoint(p,k,id);
    bool parents=(flags&8u)!=0, kids=(flags&4u)!=0;
    if(child && !kids && !(parents && region<=4u))return;
    if(!self && !child && !parents)return;
    // Keep the other branches of a shared scalp anchor still.
    if(region==7u && !self && !child && !containsJoint(p,id,k))return;
    uint root=(source>>11u)&1023u;
    if(!parents && (source&2047u)>0)root=(source&2047u)-1u;
    if(k==root){
        if(self || (kids && child)){a.w+=drag.x;b.w+=drag.y;c.w+=drag.z;}
        return;
    }
    if(root>=bones || k>=bones || id==root)return;
    float3 endPos=centre(p,k,merged), startPos=centre(p,root,merged);
    float3 chord=endPos-startPos;
    float span=length(chord);
    if(!(span>.05 && span<230))return;
    if(parents && region>=1u && region<=4u){
        solveLimb(p,k,id,root,region,merged,bones,drag,startPos,endPos,a,b,c);
        return;
    }
    // Hair may double back. Walk along the animated strand instead of
    // projecting its intermediate joints onto a straight line.
    float arc=0, walked=0;
    if(region==7u){
        uint v=k;
        float3 prev=endPos;
        [loop] for(uint h=0;h<48 && v!=root;h++){
            uint up=info(p,v)&2047u;
            if(!up || up>bones)return;
            v=up-1;
            float3 samplePos=centre(p,v,merged);
            arc+=length(samplePos-prev);
            prev=samplePos;
        }
        if(v!=root || !(arc>.05 && arc<500))return;
    }
    float3 along=chord/span;
    float axial=dot(drag,along);
    float3 across=drag-axial*along;
    float side=length(across);
    float3 normal=cross(along,abs(along.y)<.9?float3(0,1,0):float3(1,0,0));
    // Shorten a straight limb by flexing its middle instead of moving the torso.
    float compress=saturate(-axial/span);
    float3 axis=normalize(side>.0001?cross(along,across):normal);
    float curve=clamp(2.0*atan2(side,max(.25*span,span+axial)),0,1.95);
    float fold=min(1.40,2.1*compress);
    float3 shift=0, pos=endPos, pivot=endPos;
    float angle=0;
    bool active=false;
    uint j=k;
    [loop] for(uint stepIndex=0;stepIndex<48;stepIndex++){
        if(j==root)break;
        uint parent=info(p,j)&2047u;
        if(!parent || parent>bones)return;
        parent--;
        float3 next=centre(p,parent,merged);
        float3 seg=pos-next;
        if(!(dot(seg,seg)<6400.0))return;
        bool firstLink=!active && containsJoint(p,j,id);
        if(firstLink){active=true;pivot=pos;}
        if(active){
            float u=saturate(dot(.5*(pos+next)-startPos,along)/span);
            if(region==7u)u=saturate(1.-(walked+.5*length(seg))/max(arc,.05));
            float theta=curve*(.12+.88*u)+fold*(1.-2.*u);
            if(firstLink)angle=theta;
            shift+=turn(seg,axis,theta)*(1.+min(.08,max(0.,axial/span)*.35))-seg;
        }
        if(region==7u)walked+=length(seg);
        pos=next;
        j=parent;
    }
    if(!active || j!=root)return;
    // Rotate each animated affine basis about the local attachment point.
    float3 offset=turn(float3(a.w,b.w,c.w)-pivot,axis,angle)+pivot+shift;
    float3 x=turn(float3(a.x,b.x,c.x),axis,angle);
    float3 y=turn(float3(a.y,b.y,c.y),axis,angle);
    float3 z=turn(float3(a.z,b.z,c.z),axis,angle);
    a=float4(x.x,y.x,z.x,offset.x);
    b=float4(x.y,y.y,z.y,offset.y);
    c=float4(x.z,y.z,z.z,offset.z);
}
[numthreads(64,1,1)]
void main(uint3 tid:SV_DispatchThreadID){
    float4 ctl=Params[242];
    uint id=tid.x, base=id*3u;
    uint size;
    OutPose.GetDimensions(size);
    if(base+2>=size) return;
    float4 a,b,c;
    if(ctl.w>.5){
        uint len; Merged.GetDimensions(len);
        if(base+2>=len) return;
        a=Merged[base];b=Merged[base+1];c=Merged[base+2];
    }else{
        if(base>=768) return;
        a=localRows[base];b=localRows[base+1];c=localRows[base+2];
    }
    float4 hit=Lock[0];
    uint flags=(uint)Params[243].x;
    uint picked=(uint)max(0.0,hit.y-1.0);
    if(hit.x==ctl.x && hit.w>.5 && hit.y>=1 && hit.y<=1024 && (id==picked || (flags&12u)!=0u)){
        float3 lens=float3(dot(a.xyz,a.xyz),dot(b.xyz,b.xyz),dot(c.xyz,c.xyz));
        if(all(lens>.04) && all(lens<9)){
            uint model=(uint)ctl.x;
            bool merged=ctl.w>.5;
            uint bones=min(size/3u,merged?1024u:256u);
            uint p=(flags&28u)?findPage(model):0;
            uint source=p && picked<bones?info(p,picked):0;
            uint region=source>>21u;
            bool limb=region>=1u && region<=4u && (flags&8u)!=0 && (source&2047u)!=0;
            float2 d=ctl.yz;
            uint axis=flags&3u;
            float3 drag=float3(axis==0?d.x:axis==2?-d.x:0.,axis==1?d.x:axis==3?-d.x:0.,d.y);
            if((flags&16u)!=0){
                float4 right=Camera[0], up=Camera[1], depthRow=Camera[2];
                float2 view=Params[244].xy;
                float age=view.y-up.w;
                if(age<0)age+=65536.;
                float depth=depthRow.w;
                if(source)depth+=dot(centre(p,picked,merged),depthRow.xyz);
                // Only consume the selected model's current or preceding draw.
                if(right.w==ctl.x && age<=1. && depth>.01 && depth<1.e6 && view.x>.01)
                    drag=(right.xyz*(d.x/view.x)+up.xyz*d.y)*(depth/52.);
                else drag=0;
            }
            // Unconstrained single joints have no anatomical stop. Retain the
            // original guard for them and for hair. IK uses actual reach.
            if(!limb)drag*=min(1.0,18.0*rsqrt(max(dot(drag,drag),1.e-8)));
            float3 state=Params[243].yzw;
            if(state.x>0)drag*=returnFactor(flexibility(model,picked),length(drag),state);
            if(!limb)drag*=min(1.0,18.0*rsqrt(max(dot(drag,drag),1.e-8)));
            if(picked<bones && dot(drag,drag)>1.e-12)
                bend(p,picked,id,flags,merged,bones,drag,a,b,c);
        }
    }
    OutPose[base]=a;OutPose[base+1]=b;OutPose[base+2]=c;
}
