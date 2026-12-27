// ChestMotion 0.7 | WWMI 1.2.2 | Direct3D 11
// Skinning rows map bind-space points into the current pose.
cbuffer InputPose : register(b8) { float4 Pose[768]; }
Buffer<float4> Snapshot : register(t38);
RWBuffer<float4> OutputPose : register(u6);
RWBuffer<float4> Meter : register(u7);
Texture1D<float4> IniParams : register(t120);

float4 rowAt(uint i, bool merged)
{
    return merged ? Snapshot[i] : Pose[min(i,767u)];
}

bool validRow(float4 r)
{
    float l2 = dot(r.xyz, r.xyz);
    return l2 > 0.25 && l2 < 2.25 && abs(r.w) < 1.e7;
}

[numthreads(64,1,1)]
void main(uint3 tid : SV_DispatchThreadID)
{
    uint id = tid.x;
    float4 config = IniParams[2];
    uint profile = (uint)config.x;
    float gain = clamp(config.y, 0.0, 3.0);
    bool merged = config.z > 0.5;
    float limit = clamp(config.w, 0.0, 5.0);
    uint base = id * 3;

    // Local buffers are separate copies. Merged buffers already contain
    // the original rows and are modified only for the four selected bones.
    if (!merged) {
        if (id >= 256) return;
        OutputPose[base] = Pose[base];
        OutputPose[base+1] = Pose[base+1];
        OutputPose[base+2] = Pose[base+2];
    }
    bool sampleNow = IniParams[236].x > 0.5;
    if (!sampleNow && (gain == 1.0 || limit == 0.0)) return;

    uint4 targets = 0;
    uint torso = 0;
    float3 anchor = 0;
    // Shorekeeper
    if (profile == 1u) {
        targets = uint4(96, 97, 137, 140);
        torso = 95u;
        anchor = float3(6.8, 8, 118);
        if (!merged) { targets -= 92u; torso -= 92u; }
    }
    // Iuno
    else if (profile == 2u) {
        targets = uint4(4, 5, 19, 20);
        torso = 0u;
        anchor = float3(5, 7, 118);
    }
    // Hiyuki
    else if (profile == 3u) {
        targets = uint4(3, 54, 33, 34);
        torso = 0u;
        anchor = float3(6.5, 8, 123);
    }
    // Mornye
    else if (profile == 4u) {
        targets = uint4(164, 231, 159, 158);
        torso = 157u;
        anchor = float3(5, 6, 106);
        if (!merged) { targets -= 157u; torso -= 157u; }
    }
    // Qingxiao
    else if (profile == 5u) {
        targets = uint4(186, 187, 99, 101);
        torso = 100u;
        anchor = float3(6, 9, 122);
        if (!merged) { targets -= 99u; torso -= 99u; }
    }
    // Anna
    else if (profile == 6u && merged) {
        targets = uint4(156, 157, 130, 131);
        torso = 40u;
        anchor = float3(7, 9, 122);
    }
    // YangyangXuanling
    else if (profile == 7u && merged) {
        targets = uint4(176, 178, 175, 177);
        torso = 68u;
        anchor = float3(5.5, 8, 118);
    }
    // Lucielle NPC. Torso in component 1, paired groups in component 3.
    else if (profile == 8u && merged) {
        targets = uint4(118, 119, 121, 122);
        torso = 58u;
        anchor = float3(5, 6.7, 106);
    }
    // Denia OW1 uses merged component 2. Ultimate uses its local palette.
    else if (profile == 9u) {
        targets = uint4(102, 103, 105, 134);
        torso = 90u;
        if (!merged) {targets -= 72u; torso -= 72u;}
        bool inner = (id == targets.y || id == targets.w);
        if (merged) anchor = inner ? float3(4.92,5.84,107.37) : float3(6.79,5.16,106.36);
        else anchor = inner ? float3(5.85,4.24,108.04) : float3(3.8,6.08,106.38);
    }
    // Denia menu, before the skin remaps component 3.
    else if (profile == 10u && merged) {
        targets = uint4(123, 124, 126, 155);
        torso = 111u;
        anchor = (id == targets.y || id == targets.w) ? float3(3.56,6.69,106.61) : float3(5.69,6.26,104.54);
    }
    // The manager derives these IDs and the symmetric anchor from the current skin.
    else if (profile>=11u && profile<=74u) {
        targets=(uint4)IniParams[234];
        float4 refData=IniParams[235];
        torso=(uint)refData.x;
        anchor=refData.yzw;
        uint capacity=merged?1024u:256u;
        if(any(targets>=capacity) || torso>=capacity || any(targets==torso) ||
           !(anchor.x>0 && anchor.y>0 && anchor.z>0)) return;
    }
    else return;
    if (all(id != targets)) return;
    if (any(id == targets.xy)) anchor.x = -anchor.x;
    uint refRow = torso * 3;
    if (merged) {
        uint size;
        Snapshot.GetDimensions(size);
        if (max(base,refRow) + 2 >= size) return;
    }
    float4 a = rowAt(base,merged), b = rowAt(base+1,merged), c = rowAt(base+2,merged);
    float4 r = rowAt(refRow,merged), s = rowAt(refRow+1,merged), t = rowAt(refRow+2,merged);
    if (!validRow(a) || !validRow(b) || !validRow(c) ||
        !validRow(r) || !validRow(s) || !validRow(t)) return;

    // Compare the same point in both poses. This cancels rigid body motion.
    // Apply translation only, keeping skinning axes and normals intact.
    float4 pointBind = float4(anchor, 1);
    float3 delta = float3(dot(a-r,pointBind), dot(b-s,pointBind), dot(c-t,pointBind));
    float d2 = dot(delta, delta);
    if (!(d2 >= 0.0 && d2 < 144.0)) return;
    float factor = gain - 1.0;
    float bound = limit * rsqrt(max(d2,1.e-10));
    float3 shift = d2 > 1.e-10 ? delta * clamp(factor, -bound, bound) : 0;
    if (sampleNow) {
        uint lane = id == targets.x ? 0u : (id == targets.y ? 1u : (id == targets.z ? 2u : 3u));
        // Estimate the direction in torso space for motion detection; keep true amplitudes.
        float3 localDelta = delta.x*r.xyz + delta.y*s.xyz + delta.z*t.xyz;
        localDelta *= sqrt(d2) * rsqrt(max(dot(localDelta,localDelta),1.e-16));
        uint offset = (profile-1)*8 + (merged ? 0 : 4) + lane;
        float actual = length(delta + shift);
        // Zero marks a missing measurement. A negative marker means clamped.
        Meter[offset] = float4(localDelta,(1+actual)*(abs(factor)>bound ? -1 : 1));
    }
    if (gain == 1.0 || limit == 0.0 || d2 <= 1.e-10) return;
    a.w += shift.x;
    b.w += shift.y;
    c.w += shift.z;
    OutputPose[base] = a;
    OutputPose[base+1] = b;
    OutputPose[base+2] = c;
}
