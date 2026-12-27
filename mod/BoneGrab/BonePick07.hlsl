// Replay an actual indexed skin draw with its original vertex shader.
// Each triangle votes for the most influential group across its three corners.
Texture1D<float4> Params : register(t120);
Buffer<uint> Indices : register(t90);
Buffer<uint> Blend : register(t91);
Buffer<uint> Groups : register(t92);
// Direct lookup for the indexed palettes already on this machine.
// Other palettes use the live skin buffers below.
Buffer<uint> BoneMap : register(t93);
float4 main(uint tri: SV_PrimitiveID) : SV_Target {
    float4 cfg=Params[240];
    uint n=(uint)cfg.z;
    uint start=(uint)cfg.y+3u*tri;
    if((n!=4 && n!=8)||cfg.x<1) return float4(0,0,0,-3);
    uint len;BoneMap.GetDimensions(len);
    if(len>=1024u && start%3u==0u) {
        uint bucket=((uint)cfg.x)&255u;
        [loop] for(uint it=0u;it<32u;it++){
            uint ix=((bucket+it)&255u)*4u;
            uint key=BoneMap[ix];
            if(key==0u) break;
            if(key!=(uint)cfg.x) continue;
            uint baseId=BoneMap[ix+1u], off=start/3u;
            if(BoneMap[ix+3u]!=(n+(cfg.w>.5?16u:0u))||off>=BoneMap[ix+2u]||baseId>=len||off>=len-baseId)break;
            uint packed=BoneMap[baseId+off];
            uint joint=packed&2047u, score=packed>>11;
            if(joint>0u && joint<=1024u && score>0u && score<=765u)
                return float4(cfg.x,(float)joint,(float)score/765.,1);
            break;
        }
    }
    uint ni,nw,ng;Indices.GetDimensions(ni);Blend.GetDimensions(nw);Groups.GetDimensions(ng);
    if(start+2u>=ni||nw==0u||(cfg.w>.5&&ng==0u)) return float4(0,0,0,-2);
    uint ids[24], scores[24];
    [unroll] for(uint z=0;z<24;z++){ids[z]=0xffffffffu;scores[z]=0;}
    uint count=0, best=0, bone=0;
    [loop] for(uint j=0;j<3;j++){
        uint vi=Indices[start+j];
        [loop] for(uint k=0;k<n;k++){
            uint base=vi*2*n;
            uint weight=Blend[base+n+k];
            if(weight==0) continue;
            uint id=cfg.w>.5 ? Groups[vi*n+k] : Blend[base+k];
            if(id>=1024) continue;
            uint slot=count;
            [unroll] for(uint t=0;t<24;t++) if(t<count && ids[t]==id) slot=t;
            if(slot==count){ids[slot]=id; scores[slot]=0;count++;}
            scores[slot]+=weight;
            if(scores[slot]>best){best=scores[slot];bone=id;}
        }
    }
    if(!best) return float4(0,0,0,-2);
    return float4(cfg.x,bone+1,best/765.,1);
}
