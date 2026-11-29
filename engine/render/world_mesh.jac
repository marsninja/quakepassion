import math;
import struct;

import from vendor.raylib {
    def rlEnableVertexBufferElement(id: u32) -> None;
    def rlLoadVertexBufferElement(buffer: bytes, size: i32, dynamic: bool) -> u32;
    def rlUpdateVertexBufferElements(id: u32, data: bytes, dataSize: i32, offset: i32) -> None;
    def rlUnloadVertexBuffer(vboId: u32) -> None;
    def rlDisableVertexArray -> None;
    def rlSetUniform(locIndex: i32, value: bytes, uniformType: i32, count: i32) -> None;
}

glob WORLD_VERTEX_STRIDE: int = 84,
     WORLD_VERTEX_FORMAT: str = "<fffffffBBBBfffBBBBBBBBffffffff";

glob SURFACE_LIGHTMAP: int = 1,
     SURFACE_ALPHA_SHIFT: int = 1,
     SURFACE_EMISSION: int = 8,
     SURFACE_VERTEX_COLOR: int = 16,
     SURFACE_QUAD: int = 32,
     SURFACE_STYLED: int = 64;

glob PASS_LIT: int = 1,
     PASS_SKY: int = 2,
     PASS_LIQUID: int = 3,
     PASS_TRANSLUCENT: int = 4,
     PASS_BASE: int = 5,
     PASS_ADDITIVE: int = 6,
     PASS_LAYERED: int = 7,
     PASS_FOG: int = 8,
     PASS_FOG_TWO_SIDED: int = 9;

glob WORLD_FOG_LIMIT: int = 31;

glob LIGHT_ATLAS_SIZES: list[int] = [256, 512, 1024, 2048, 4096, 8192, 16384];

obj AtlasLayout {
    has size: int = 0,
        unit: int = 1,
        fits: bool = False,
        xs: list[int] = [],
        ys: list[int] = [];
}

def pack_light_blocks(
    widths: list[int], heights: list[int], layers: list[int], size: int
) -> AtlasLayout;
def fit_light_atlas(widths: list[int], heights: list[int], layers: list[int]) -> AtlasLayout;

obj IndexSpan {
    has chunk: int = 0,
        first: int = 0,
        count: int = 0;
}

obj SurfaceBatch {
    has id: int = 0,
        kind: int = 0,
        texture: int = 0,
        sub: int = 0,
        two_sided: bool = False;
}

obj IndexLists {
    has chunks: list[bytearray] = [],
        spans: dict[int, list[IndexSpan]] = {},
        faces: int = 0;
}

def batch_key(kind: int, texture: int, sub: int) -> int;
def assign_chunks(
    counts: list[int], order: list[int], limit: int = MESH_VERTEX_LIMIT
) -> tuple[list[int], list[int]];
def face_triangles(face: Face) -> list[int];

glob CURVE_LOD_ERROR: float = 250.0;
def lod_error_for_volume(
    origin: Vec3, radius: float, eye: Vec3, forward: Vec3, allowance: float = CURVE_LOD_ERROR
) -> float;
def grid_lines(errors: list[float], allowed: float) -> list[int];
def grid_steps(width_errors: list[float], height_errors: list[float]) -> list[float];
def grid_level(steps: list[float], allowed: float) -> int;
def grid_index_bytes(width: int, columns: list[int], rows: list[int], base: int) -> bytes;
def triangle_points(points: list[Vec3], corners: list[int]) -> bytes;

glob SKY_BOX_AXES: list[list[int]] = [
    [3, -1, 2],
    [-3, 1, 2],
    [1, 3, 2],
    [-1, -3, 2],
    [-2, -1, 3],
    [2, -1, -3],
];

glob SKY_BOX_STRIDE: int = 20;

glob SKY_BOX_REACH: float = 512.0;
def sky_box_vertices -> bytes;
def face_index_bytes(face: Face, base: int, stamp: list[int] = []) -> bytes;
def gather_indices(
    lists: IndexLists,
    faces: list[int],
    face_chunks: list[int],
    face_batches: list[list[int]],
    face_runs: list[bytes],
) -> dict[int, list[IndexSpan]];

glob QUAD_EDGES: list[list[int]] = [[0, 1], [0, 2], [0, 3], [1, 2], [1, 3], [2, 3]];

glob SPRITE_STAMP_CORNERS: list[int] = [0, 3, 1, 3, 2, 1];

obj SpriteQuad {
    has partners: list[int] = [0, 1, 2, 3],
        codes: list[int] = [-1, -1, -1, -1];
}

def sprite_quad(points: list[Vec3], order: list[int]) -> SpriteQuad;
def file_winding(corners: list[int]) -> list[int];
def pack_world_face(
    out: bytearray,
    offset: int,
    face: Face,
    light_x: int,
    light_y: int,
    atlas_size: int,
    layer: float,
    flags: int,
    fog: int,
    overbright: bool,
    sprites: bool = False,
    alpha: int = 255,
    unit: int = 1,
);

obj ChunkIndices {
    has ids: list[int] = [],
        capacities: list[int] = [];

    def fill(lists: IndexLists);
    def bind(c: int);

    def close;
}

obj VisibleIndices {
    has faces: list[int] = [],
        lists: IndexLists = IndexLists(),
        buffers: ChunkIndices = ChunkIndices(),
        portal_faces: dict[int, list[int]] = {},
        flares: dict[int, bool] = {},
        shown: dict[int, list[int]] = {},
        used: int = 0,
        curves: list[int] = [],
        levels: list[int] = [],
        curve_lists: IndexLists = IndexLists(),
        curve_buffers: ChunkIndices = ChunkIndices(),
        curve_shown: dict[int, list[int]] = {};
}

obj BrushGroup {
    has lead: int = 0,
        faces: list[int] = [],
        spans: dict[int, list[IndexSpan]] = {},
        shown: dict[int, list[int]] = {},
        lamp: bool = False,
        tint: list[float] = [1.0, 1.0, 1.0, 1.0],
        tint_packed: bytes = b"",
        was: TickPose = TickPose(),
        was_turn: Basis | None = None;
    def hold(lead: Face, tick: int);
    def placed(lead: Face, blend: TickBlend) -> BrushPlacement;
}

obj BrushPlacement {
    has motion: Vec3,
        turn: Basis | None = None;
}

obj BrushModel {
    has faces: list[int] = [];
}

glob WORLD_INPUTS: str = "#version 330\n"
    "layout(location=0) in vec3 inPosition; layout(location=1) in vec2 inTexCoord; "
    "layout(location=2) in vec2 inLightCoord; layout(location=3) in vec4 inColor; "
    "layout(location=4) in vec3 inNormal; layout(location=5) in vec4 inInfo; layout(location=6) in "
    "vec4 inStyles; layout(location=7) in vec4 inAuxA; layout(location=8) in vec4 inAuxB;\n"
    "uniform mat4 viewProjection; uniform mat4 model;\n";

glob LIT_VS: str = WORLD_INPUTS
         + "uniform vec4 lightStyles[64]; out vec2 uv; out vec2 luv; out vec3 worldPosition; out "
             "vec2 lux; flat out vec4 styleScale; flat out float layerStride; flat out float lit;\n"
         + "uniform sampler2D lightMap; uniform float lightBlockUnit; flat out vec3 plane; flat "
             "out vec3 axisS; flat out vec3 axisT; flat out vec2 lastSample;\n"
         + "float styleValue(float s){ int i=int(s+0.5); return lightStyles[i>>2][i&3]; }\n"
         + "void main(){ vec4 w=model*vec4(inPosition,1.0); worldPosition=w.xyz; uv=inTexCoord; "
             "luv=inLightCoord; "
             "styleScale=vec4(styleValue(inStyles.x),styleValue(inStyles.y),styleValue(inStyles.z),styleValue(inStyles.w)); "
             "layerStride=inAuxA.x; lit=mod(floor(inInfo.x+0.5),2.0);\n"
         + " mat3 turn=mat3(model); plane=normalize(turn*inNormal); axisS=turn*inAuxA.yzw; "
             "axisT=turn*inAuxB.xyz; lastSample=inInfo.yw;\n"
         + " float block=floor(inAuxB.w+0.5); "
             "lux=inLightCoord*vec2(textureSize(lightMap,0))-vec2(floor(block/4096.0),mod(block,4096.0))*lightBlockUnit-0.5; "
             "gl_Position=viewProjection*w; }\n",
     LIT_FS: str = "#version 330\n"
         "in vec2 uv; in vec2 luv; in vec3 worldPosition; in vec2 lux; flat in vec4 styleScale; "
         "flat in float layerStride; flat in float lit;\n"
         + "flat in vec3 plane; flat in vec3 axisS; flat in vec3 axisT; flat in vec2 lastSample; "
             "out vec4 finalColor;\n"
         + "uniform sampler2D colorMap; uniform sampler2D lightMap; uniform vec4 flashPosition[8]; "
             "uniform vec4 flashColor[8];\n"
         + "float flashAt(vec2 impact, vec2 sample, float rad, float reach){ float "
             "sd=floor(abs(impact.x-sample.x*16.0)); float td=floor(abs(impact.y-sample.y*16.0));"
         + " float d=sd>td?sd+floor(td*0.5):td+floor(sd*0.5); return d<reach?rad-d:0.0; }\n"
         + "void main(){ vec4 base=texture(colorMap,uv); vec3 c=base.rgb; if(lit>0.5){ vec3 "
             "light=texture(lightMap,luv).rgb*styleScale.x;"
         + " if(styleScale.y>0.0) "
             "light+=texture(lightMap,luv+vec2(layerStride,0.0)).rgb*styleScale.y;"
         + " if(styleScale.z>0.0) "
             "light+=texture(lightMap,luv+vec2(layerStride*2.0,0.0)).rgb*styleScale.z;"
         + " if(styleScale.w>0.0) "
             "light+=texture(lightMap,luv+vec2(layerStride*3.0,0.0)).rgb*styleScale.w;"
         + " vec2 here=lux; vec2 cell=floor(here); vec2 f=here-cell;"
         + " vec2 s0=clamp(cell,vec2(0.0),lastSample); vec2 "
             "s1=clamp(cell+1.0,vec2(0.0),lastSample);"
         + " for(int i=0;i<8;i++){ if(flashPosition[i].w<=0.0) continue; float "
             "dist=dot(flashPosition[i].xyz-worldPosition,plane); float "
             "rad=flashPosition[i].w-abs(dist); float cut=flashColor[i].w;"
         + " if(rad<cut) continue; vec3 meet=flashPosition[i].xyz-plane*dist; vec2 "
             "impact=(here+vec2(dot(meet-worldPosition,axisS),dot(meet-worldPosition,axisT)))*16.0; "
             "float reach=rad-cut;"
         + " float "
             "a=mix(flashAt(impact,vec2(s0.x,s0.y),rad,reach),flashAt(impact,vec2(s1.x,s0.y),rad,reach),f.x); "
             "float "
             "b=mix(flashAt(impact,vec2(s0.x,s1.y),rad,reach),flashAt(impact,vec2(s1.x,s1.y),rad,reach),f.x);"
         + " light+=flashColor[i].rgb*(mix(a,b,f.y)/255.0); }"
         + " c=base.rgb*min(light*2.0,vec3(1.0)); } c=mix(c,base.rgb,1.0-base.a); "
             "finalColor=vec4(c,1.0); }\n";

glob WARP_VS: str = WORLD_INPUTS
         + "out vec2 uv; out vec4 color;\n"
         + "void main(){ uv=inTexCoord; color=inColor; "
             "gl_Position=viewProjection*(model*vec4(inPosition,1.0)); }\n",
     WARP_FS: str = "#version 330\n"
         "in vec2 uv; in vec4 color; out vec4 finalColor; uniform sampler2D colorMap; uniform "
         "float warpTime; uniform vec2 warpSize; uniform float warpScroll; uniform float "
         "warpAmount;\n"
         + "void main(){ vec2 st=uv*warpSize; vec2 "
             "w=warpAmount>0.5?vec2(st.x+8.0*sin(st.y*0.125+warpTime)+warpScroll, "
             "st.y+8.0*sin(st.x*0.125+warpTime))/warpSize:uv; "
             "finalColor=texture(colorMap,w)*color; }\n";

glob SKY_VS: str = WORLD_INPUTS
         + "uniform vec3 eye; uniform float skyTime; out vec2 backUV; out vec2 frontUV;\n"
         + "void main(){ vec4 w=model*vec4(inPosition,1.0); vec3 d=w.xyz-eye; d.z*=3.0; float "
             "scale=6.0*63.0/max(0.001,length(d)); backUV=(vec2(skyTime*8.0)+d.xy*scale)/128.0; "
             "frontUV=(vec2(skyTime*16.0)+d.xy*scale)/128.0; gl_Position=viewProjection*w; }\n",
     SKY_FS: str = "#version 330\n"
         "in vec2 backUV; in vec2 frontUV; out vec4 finalColor; uniform sampler2D skyBack; uniform "
         "sampler2D skyFront;\n"
         + "void main(){ vec4 back=texture(skyBack,backUV); vec4 front=texture(skyFront,frontUV); "
             "finalColor=vec4(mix(back.rgb,front.rgb,front.a),1.0); }\n";

glob OPEN_SKY_VS: str = WORLD_INPUTS
         + "uniform vec3 eye; out vec3 toSky;\n"
         + "void main(){ vec4 w=model*vec4(inPosition,1.0); toSky=w.xyz-eye; "
             "gl_Position=viewProjection*w; }\n",
     OPEN_SKY_FS: str = "#version 330\n"
         "in vec3 toSky; out vec4 finalColor; uniform float skyTime; uniform sampler2D skyBack; "
         "uniform sampler2D skyFront;\n"
         + "void main(){ vec3 d=toSky; d.z*=3.0; vec2 at=d.xy*6.0*63.0/max(0.001,length(d)); vec4 "
             "back=texture(skyBack,(vec2(skyTime*8.0)+at)/128.0); vec4 "
             "front=texture(skyFront,(vec2(skyTime*16.0)+at)/128.0); "
             "finalColor=vec4(mix(back.rgb,front.rgb,front.a),1.0); }\n";

glob SKY_BOX_VS: str = WORLD_INPUTS
         + "out vec2 boxUV;\n"
         + "void main(){ boxUV=inTexCoord; gl_Position=viewProjection*model*vec4(inPosition,1.0); "
             "}\n",
     SKY_BOX_FS: str = "#version 330\n"
         "in vec2 boxUV; out vec4 finalColor; uniform sampler2D skyBox;\n"
         + "void main(){ finalColor=texture(skyBox,boxUV); }\n";

glob BACKDROP_VS: str = WORLD_INPUTS
         + "void main(){ gl_Position=viewProjection*vec4(inPosition,1.0); }\n",
     BACKDROP_FS: str = "#version 330\n"
         "out vec4 finalColor; uniform sampler2D portalView; uniform vec2 screenSize; uniform "
         "float live;\n"
         + "void main(){ finalColor=vec4(texture(portalView, gl_FragCoord.xy/screenSize).rgb*live, "
             "1.0); }\n";

glob BACKDROP_VERTICES: int = 768;

glob BASE_VS: str = WORLD_INPUTS
         + "uniform vec4 tint; uniform vec4 lightStyles[64]; out vec2 uv; out vec2 luv; out vec4 "
             "color; out vec3 worldPosition; flat out float flags; flat out vec4 styleScale; flat "
             "out float layerStride;\n"
         + "float styleValue(float s){ int i=int(s+0.5); return lightStyles[i>>2][i&3]; }\n"
         + "void main(){ int f=int(inInfo.x+0.5); vec4 w=model*vec4(inPosition,1.0); "
             "worldPosition=w.xyz; uv=inTexCoord; luv=inLightCoord; flags=inInfo.x; "
             "color=(f&16)!=0?vec4(inColor.rgb,1.0):tint;"
         + " "
             "styleScale=(f&64)!=0?vec4(styleValue(inStyles.x),styleValue(inStyles.y),styleValue(inStyles.z),styleValue(inStyles.w)):vec4(1.0,0.0,0.0,0.0); "
             "layerStride=(f&64)!=0?inAuxA.x:0.0; gl_Position=viewProjection*w; }\n",
     BASE_FS: str = "#version 330\n"
         "in vec2 uv; in vec2 luv; in vec4 color; in vec3 worldPosition; flat in float flags; flat "
         "in vec4 styleScale; flat in float layerStride; out vec4 finalColor;\n"
         + "uniform sampler2D colorMap; uniform sampler2D lightMap; uniform vec4 flashPosition[8]; "
             "uniform vec4 flashColor[8];\n"
         + "vec3 styledLight(){ vec3 light=texture(lightMap,luv).rgb*styleScale.x;"
         + " if(styleScale.y>0.0) "
             "light+=texture(lightMap,luv+vec2(layerStride,0.0)).rgb*styleScale.y;"
         + " if(styleScale.z>0.0) "
             "light+=texture(lightMap,luv+vec2(layerStride*2.0,0.0)).rgb*styleScale.z;"
         + " if(styleScale.w>0.0) "
             "light+=texture(lightMap,luv+vec2(layerStride*3.0,0.0)).rgb*styleScale.w;"
         + " return min(light*2.0,vec3(1.0)); }\n"
         + "void main(){ int f=int(flags+0.5); vec4 base=texture(colorMap,uv); int mode=(f>>1)&3; "
             "if((mode==1&&base.a<=0.0)||(mode==2&&base.a<0.5)||(mode==3&&base.a>=0.5)) discard;"
         + " vec3 "
             "lighting=((f&1)!=0?((f&64)!=0?styledLight():texture(lightMap,luv).rgb):vec3(1.0))*color.rgb;"
         + " if((f&8)==0){ vec3 n=normalize(cross(dFdx(worldPosition),dFdy(worldPosition))); "
             "for(int i=0;i<8;i++){ if(flashPosition[i].w<=0.0) continue; vec3 "
             "delta=flashPosition[i].xyz-worldPosition; float distance=length(delta); float "
             "a=max(0.0,1.0-distance/flashPosition[i].w); "
             "lighting+=flashColor[i].rgb*a*a*max(0.0,dot(n,delta/max(distance,0.001))); }}"
         + " finalColor=vec4(base.rgb*lighting,color.a); }\n";

glob WORLD_WAVE_GLSL: str = "float waveAt(float func, float base, float amplitude, float x){ float "
         "f=fract(x); float v=0.0;"
         + " if(func<0.5) v=sin(f*6.283185307); else if(func<1.5) "
             "v=f<0.25?4.0*f:(f<0.75?2.0-4.0*f:4.0*f-4.0); else if(func<2.5) v=f<0.5?1.0:-1.0;"
         + " else if(func<3.5) v=f; else if(func<4.5) v=1.0-f; else "
             "v=sin(x*12.9898)*0.5+sin(x*78.233)*0.5; return base+v*amplitude; }\n",
     WORLD_FOG_GLSL: str = "uniform vec3 eye; uniform vec3 viewForward; uniform vec4 fogPlane["
         + str(WORLD_FOG_LIMIT)
         + "]; uniform vec4 fogColor["
         + str(WORLD_FOG_LIMIT)
         + "];\n"
         + "vec2 fogCoords(int i, vec3 p){ float "
             "s=(dot(viewForward,p)-dot(viewForward,eye))/(fogColor[i].w*8.0)+1.0/512.0; "
             "if(fogPlane[i].w>=1.0e8) return vec2(s,31.0/32.0);"
         + " float eyeT=dot(fogPlane[i].xyz,eye)+fogPlane[i].w; float "
             "t=dot(fogPlane[i].xyz,p)+fogPlane[i].w;"
         + " if(eyeT<0.0) t=t<1.0?1.0/32.0:1.0/32.0+30.0/32.0*t/(t-eyeT); else "
             "t=t<0.0?1.0/32.0:31.0/32.0; return vec2(s,t); }\n"
         + "float fogDensity(vec2 st){ float s=st.x-1.0/512.0; float t=st.y; if(s<0.0||t<1.0/32.0) "
             "return 0.0; if(t<31.0/32.0) s*=(t-1.0/32.0)/(30.0/32.0); s=min(1.0,s*8.0); return "
             "sqrt(floor(s*255.0)/255.0); }\n";

glob SHADER_DEFORM_GLSL: str = "uniform int deformCount; uniform vec4 deformInfo[4]; uniform vec4 "
    "deformWave[4]; uniform vec4 deformVector[4];\n"
    + "void viewAxes(mat4 m, out vec3 right, out vec3 up, out vec3 forward){ vec3 "
        "r0=vec3(m[0][0],m[1][0],m[2][0]); vec3 r1=vec3(m[0][1],m[1][1],m[2][1]); vec3 "
        "r3=vec3(m[0][3],m[1][3],m[2][3]);"
    + " right=normalize(r0); forward=normalize(r3); "
        "up=cross(right,forward)*(dot(cross(r0,r1),r3)<0.0?1.0:-1.0); }\n"
    + "float latticeValue(ivec4 c){ uint "
        "h=uint(c.x)*374761393u+uint(c.y)*668265263u+uint(c.z)*2246822519u+uint(c.w)*3266489917u; "
        "h=(h^(h>>15))*2246822519u; h=(h^(h>>13))*3266489917u; h^=h>>16; return "
        "float(h&65535u)/32767.5-1.0; }\n"
    + "float latticeNoise(vec4 v){ vec4 cell=floor(v); vec4 f=v-cell; ivec4 c=ivec4(cell); float "
        "value[2];\n"
    + " for(int i=0;i<2;i++){ ivec4 o=c+ivec4(0,0,0,i);\n"
    + "  float "
        "front=mix(mix(latticeValue(o),latticeValue(o+ivec4(1,0,0,0)),f.x),mix(latticeValue(o+ivec4(0,1,0,0)),latticeValue(o+ivec4(1,1,0,0)),f.x),f.y);\n"
    + "  float "
        "back=mix(mix(latticeValue(o+ivec4(0,0,1,0)),latticeValue(o+ivec4(1,0,1,0)),f.x),mix(latticeValue(o+ivec4(0,1,1,0)),latticeValue(o+ivec4(1,1,1,0)),f.x),f.y);\n"
    + "  value[i]=mix(front,back,f.z); }\n"
    + " return mix(value[0],value[1],f.w); }\n"
    + "void deformVertex(inout vec3 p, inout vec3 n, inout vec2 st, float now, vec4 quad, vec4 "
        "edge, int corner, int code, vec3 right, vec3 up, vec3 forward){\n"
    + " for(int i=0;i<4;i++){ if(i>=deformCount) break; float kind=deformInfo[i].x;\n"
    + "  if(kind<1.5){ float off=deformWave[i].w==0.0?0.0:(p.x+p.y+p.z)*deformInfo[i].z; "
        "p+=n*waveAt(deformInfo[i].y,deformWave[i].x,deformWave[i].y,deformWave[i].z+off+now*deformWave[i].w); "
        "}\n"
    + "  else if(kind<2.5){ p+=deformVector[i].xyz; }\n"
    + "  else if(kind<3.5){ "
        "p+=n*(sin(st.x*deformVector[i].x+now*deformVector[i].z)*deformVector[i].y); }\n"
    + "  else if(kind<4.5){ if(corner>=0){ vec3 left=right*-quad.w; vec3 rise=up*quad.w;\n"
    + "    if(corner==0){ p=quad.xyz+left+rise; st=vec2(0.0,0.0); } else if(corner==1){ "
        "p=quad.xyz-left+rise; st=vec2(1.0,0.0); } else if(corner==2){ p=quad.xyz-left-rise; "
        "st=vec2(1.0,1.0); } else { p=quad.xyz+left-rise; st=vec2(0.0,1.0); }\n"
    + "    n=-forward; } }\n"
    + "  else if(kind<5.5){ if(code>=0){ vec3 other=quad.xyz*2.0-edge.xyz; vec3 "
        "major=code<2?other-edge.xyz:edge.xyz-other; vec3 minor=normalize(cross(major,forward)); "
        "p=edge.xyz+minor*((code&1)==0?edge.w:-edge.w); } }\n"
    + "  else { float t=now*deformWave[i].w; vec3 at=p*0.98; "
        "n.x+=deformWave[i].y*latticeNoise(vec4(at,t)); "
        "n.y+=deformWave[i].y*latticeNoise(vec4(100.0+at.x,at.yz,t)); "
        "n.z+=deformWave[i].y*latticeNoise(vec4(200.0+at.x,at.yz,t)); n=normalize(n); }\n"
    + " } }\n";

glob STAGE_VS: str = WORLD_INPUTS
         + "uniform float time;\n"
         + "uniform int tcGen; uniform vec3 tcVectorS; uniform vec3 tcVectorT; uniform int "
             "tcSteps; uniform vec4 tcRowS[4]; uniform vec4 tcRowT[4]; uniform vec4 tcTurb[4]; "
             "uniform int turbFromNormal;\n"
         + "uniform vec4 tint; uniform int rgbMode; uniform int alphaMode; uniform float "
             "portalRange; uniform int fogMode; uniform int lightmapStage;\n"
         + WORLD_FOG_GLSL
         + WORLD_WAVE_GLSL
         + SHADER_DEFORM_GLSL
         + "out vec2 st; out vec4 shade;\n"
         + "void main(){ int f=int(inInfo.x+0.5); vec3 p=(model*vec4(inPosition,1.0)).xyz; vec2 "
             "base=inTexCoord; vec3 n=inNormal; bool quad=(f&32)!=0;\n"
         + " if(deformCount>0){ vec3 right; vec3 up; vec3 fw; "
             "viewAxes(viewProjection,right,up,fw);\n"
         + "  "
             "deformVertex(p,n,base,time,vec4((model*vec4(inAuxA.xyz,1.0)).xyz,inAuxA.w),vec4((model*vec4(inAuxB.xyz,1.0)).xyz,inAuxB.w),quad?int(inInfo.y+0.5):-1,quad?int(inInfo.w+0.5)-4:-1,right,up,fw); "
             "}\n"
         + " vec2 c2=base; if(tcGen==1) c2=inLightCoord; else if(tcGen==2){ vec3 "
             "viewer=normalize(eye-p); vec3 r=n*(2.0*dot(n,viewer))-viewer; "
             "c2=vec2(0.5+r.y*0.5,0.5-r.z*0.5); } else if(tcGen==3) "
             "c2=vec2(dot(p,tcVectorS),dot(p,tcVectorT));\n"
         + " vec3 tp=turbFromNormal==1?inNormal:p;\n"
         + " for(int i=0;i<4;i++){ if(i>=tcSteps) break; "
             "c2=vec2(dot(tcRowS[i].xyz,vec3(c2,1.0)),dot(tcRowT[i].xyz,vec3(c2,1.0)));"
         + " if(tcTurb[i].x>0.5){ "
             "c2.x+=sin(((tp.x+tp.z)/128.0*0.125+tcTurb[i].z)*6.283185307)*tcTurb[i].y; "
             "c2.y+=sin((tp.y/128.0*0.125+tcTurb[i].z)*6.283185307)*tcTurb[i].y; } }\n"
         + " vec4 c=tint; if(rgbMode==1) c.rgb=inColor.rgb; if(alphaMode==1) c.a=inColor.a; else "
             "if(alphaMode==2) c.a=clamp(length(p-eye)/portalRange,0.0,1.0);"
         + " else if(alphaMode==3){ vec3 toward=normalize(vec3(-960.0,1980.0,96.0)-p); vec3 "
             "r=n*(2.0*dot(n,toward))-toward; float shine=max(0.0,dot(r,normalize(eye-p))); "
             "c.a=min(1.0,shine*shine*shine*shine); }\n"
         + " int fi=int(inInfo.z+0.5)-1; if(fogMode>0&&fi>=0&&fi<"
         + str(WORLD_FOG_LIMIT)
         + "){ float clear=1.0-fogDensity(fogCoords(fi,p)); if(fogMode!=2) c.rgb*=clear; "
             "if(fogMode!=1) c.a*=clear; }\n"
         + " st=c2; shade=c; gl_Position=viewProjection*vec4(p,1.0); "
             "if(lightmapStage==1&&(f&1)==0) gl_Position=vec4(0.0,0.0,-2.0,1.0); }\n",
     STAGE_FS: str = "#version 330\n"
         "in vec2 st; in vec4 shade; out vec4 finalColor; uniform sampler2D stageMap; uniform int "
         "alphaTest;\n"
         + "void main(){ vec4 c=texture(stageMap,st)*shade; "
             "if((alphaTest==1&&c.a<=0.0)||(alphaTest==2&&c.a<0.5)||(alphaTest==3&&c.a>=0.5)) "
             "discard; finalColor=c; }\n";

glob FOG_VS: str = WORLD_INPUTS
         + WORLD_FOG_GLSL
         + "out vec2 st; out vec4 shade;\n"
         + "void main(){ vec3 p=(model*vec4(inPosition,1.0)).xyz; int fi=int(inInfo.z+0.5)-1; "
             "if(fi<0||fi>="
         + str(WORLD_FOG_LIMIT)
         + "){ st=vec2(0.0); shade=vec4(0.0); gl_Position=vec4(0.0,0.0,-2.0,1.0); return; }"
         + " st=fogCoords(fi,p); shade=vec4(fogColor[fi].rgb,1.0); "
             "gl_Position=viewProjection*vec4(p,1.0); }\n",
     FOG_FS: str = "#version 330\n"
         "in vec2 st; in vec4 shade; out vec4 finalColor; uniform sampler2D fogMap;\n"
         "void main(){ finalColor=texture(fogMap,st)*shade; }\n";
def wave_code(func: str) -> float;
