// Capture the visible skin's projection during a real draw. Merged palettes
// are posed at Present, where the game's VS constants are no longer bound.
Texture1D<float4> Params : register(t120);
Buffer<float4> Lock : register(t46);
cbuffer View : register(b1) { float4 vp[71]; }
cbuffer ObjectTransform : register(b2) { float4 world[4]; }
RWBuffer<float4> Camera : register(u5);

[numthreads(1,1,1)]
void main() {
    float4 cfg=Params[240], hit=Lock[0];
    if(hit.x!=cfg.x || hit.w<.5 || cfg.x<1) return;
    // The main WuWa pass transforms skinned XYZ with cb2, adds pre-view
    // translation cb1[70], then projects with row vectors cb1[0..3].
    float3 x=float3(vp[0].x,vp[1].x,vp[2].x);
    float3 y=float3(vp[0].y,vp[1].y,vp[2].y);
    float3 w=float3(vp[0].w,vp[1].w,vp[2].w);
    float3x3 model=float3x3(world[0].xyz,world[1].xyz,world[2].xyz);
    float3 gx=mul(model,x), gy=mul(model,y), gw=mul(model,w);
    float det=dot(gx,cross(gy,gw));
    float depth=dot(world[3].xyz+vp[70].xyz,w)+vp[3].w;
    // Ignore orthographic shadow views and incomplete/degenerate buffers.
    if(!(dot(w,w)>.5 && dot(w,w)<2 && abs(det)>1.e-6 && abs(depth)<1.e6))return;
    // Invert the screen differentials with dw=0. This also handles a
    // mirrored, rotated or non-uniformly scaled model and projection jitter.
    float3 right=cross(gy,gw)/det, up=cross(gw,gx)/det;
    if(!(dot(right,right)<1.e4 && dot(up,up)<1.e4))return;
    Camera[0]=float4(right,cfg.x);
    Camera[1]=float4(up,cfg.y);
    Camera[2]=float4(gw,depth);
}
