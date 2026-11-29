import math;
import os;
import struct;

import from vendor.raylib {
    def rlSetBlendFactors(src: i32, dst: i32, equation: i32) -> None;
    def rlActiveTextureSlot(slot: i32) -> None;
    def rlEnableTexture(id: u32) -> None;
    def rlDisableTexture -> None;
    def rlEnableShader(id: u32) -> None;
    def rlSetCullFace(mode: i32) -> None;
    def rlSetTexture(id: u32) -> None;
    def rlBegin(mode: i32) -> None;
    def rlEnd -> None;
    def rlTexCoord2f(x: f32, y: f32) -> None;
    def rlVertex3f(x: f32, y: f32, z: f32) -> None;
    def rlColor4ub(r: u8, g: u8, b: u8, a: u8) -> None;
}

glob MODEL_FRAME_ROW: int = 4096;

glob MODEL_NORMAL_STEPS: int = 4095;

glob MODEL_VERTEX_SHADER: str = "#version 330\nin vec4 corner; in vec4 quad;\n"
         + "uniform mat4 mvp; uniform sampler2D frames; uniform vec4 u_draw[8]; uniform vec4 "
             "u_stage; uniform vec4 u_gen; uniform vec4 u_color; uniform vec4 u_tcv[2]; uniform "
             "vec4 u_tcS[4]; uniform vec4 u_tcT[4]; uniform vec4 u_turb[4]; uniform vec4 "
             "u_fog[4];\n"
         + WORLD_WAVE_GLSL
         + SHADER_DEFORM_GLSL
         + "out vec2 uv; out vec4 tint;\n"
         + "vec4 keyframe(float texel){ int t=int(texel+0.5); return texelFetch(frames, "
             "ivec2(t&4095, t>>12), 0); }\n"
         + "vec3 posed(float texel){ return "
             "mix(keyframe(texel+u_draw[3].x*corner.y).xyz,keyframe(texel+u_draw[3].y*corner.y).xyz,u_draw[3].z); "
             "}\n"
         + "vec3 unpackNormal(float code){ float hi=floor(code/4096.0); vec2 p=vec2(hi, "
             "code-hi*4096.0)*(2.0/4095.0)-1.0; vec3 n=vec3(p, 1.0-abs(p.x)-abs(p.y)); float "
             "t=max(-n.z,0.0); n.x+=n.x>=0.0?-t:t; n.y+=n.y>=0.0?-t:t; return normalize(n); }\n"
         + "void main(){\n"
         + " vec4 a=keyframe(corner.x+u_draw[3].x*corner.y); vec4 "
             "b=keyframe(corner.x+u_draw[3].y*corner.y); float f=u_draw[3].z;\n"
         + " vec3 local=mix(a.xyz,b.xyz,f); bool shaded=a.w>=0.0&&b.w>=0.0; vec3 "
             "n=vec3(0.0,0.0,1.0);\n"
         + " if(shaded){ n=normalize(mix(unpackNormal(a.w),unpackNormal(b.w),f)); }\n"
         + " mat3 axes=mat3(u_draw[0].xyz,u_draw[1].xyz,u_draw[2].xyz); vec2 st=corner.zw;\n"
         + " if(deformCount>0){ vec3 right; vec3 up; vec3 fw; viewAxes(mvp,right,up,fw); "
             "right=right*axes; up=up*axes; fw=fw*axes;\n"
         + "  vec4 q=vec4(0.0); vec4 e=vec4(0.0); int c=-1; int code=-1;\n"
         + "  if(quad.w>0.5){ c=int(quad.x+0.5); float first=corner.x-quad.x; vec3 v[4]; for(int "
             "k=0;k<4;k++){ v[k]=posed(first+float(k)); }\n"
         + "   vec3 mid=(v[0]+v[1]+v[2]+v[3])*0.25; q=vec4(mid,length(v[0]-mid)*0.707); int "
             "partner=int(quad.y+0.5); e=vec4((v[c]+v[partner])*0.5,length(v[c]-v[partner])*0.5); "
             "code=int(quad.z+0.5)-1; }\n"
         + "  deformVertex(local,n,st,u_draw[7].w,q,e,c,code,right,up,fw); }\n"
         + " vec3 world=vec3(u_draw[0].w,u_draw[1].w,u_draw[2].w)+axes*local;\n"
         + " gl_Position=mvp*vec4(world,1.0);\n"
         + " uv=st; vec3 viewer=normalize(u_draw[7].xyz-local);\n"
         + " if(u_stage.x>1.5){ uv=vec2(dot(local,u_tcv[0].xyz),dot(local,u_tcv[1].xyz)); }\n"
         + " else if(u_stage.x>0.5){ vec3 r=n*(2.0*dot(n,viewer))-viewer; "
             "uv=vec2(0.5+r.y*0.5,0.5-r.z*0.5); }\n"
         + " int steps=int(u_stage.w+0.5);\n"
         + " for(int i=0;i<4;i++){ if(i>=steps) break; "
             "uv=vec2(dot(u_tcS[i].xyz,vec3(uv,1.0)),dot(u_tcT[i].xyz,vec3(uv,1.0)));\n"
         + "  if(u_turb[i].x>0.5){ "
             "uv.x+=sin(((local.x+local.z)/128.0*0.125+u_turb[i].z)*6.283185307)*u_turb[i].y; "
             "uv.y+=sin((local.y/128.0*0.125+u_turb[i].z)*6.283185307)*u_turb[i].y; } }\n"
         + " tint=vec4(u_color.rgb,u_color.a*u_draw[5].w);\n"
         + " if(u_stage.y>1.5){ float t=31.0/32.0; if(u_fog[2].y>0.5){ float "
             "depth=dot(u_fog[1].xyz,world)+u_fog[1].w; float eyeT=u_fog[2].x;\n"
         + "   if(eyeT<0.0){ t=depth<1.0?1.0/32.0:1.0/32.0+30.0/32.0*depth/(depth-eyeT); } else { "
             "t=depth<0.0?1.0/32.0:31.0/32.0; } }\n"
         + "   uv=vec2(dot(u_fog[0].xyz,world)+u_fog[0].w,t); tint=u_fog[3]; }\n"
         + " else { if(u_stage.y>0.5){ float d=shaded?dot(axes*n,u_draw[6].xyz):0.5; if(d<0.0) "
             "d*=u_draw[6].w; vec3 amb=u_draw[4].xyz; vec3 dir=u_draw[5].xyz;\n"
         + "   if(u_draw[4].w>0.5){ amb=max(amb*0.8,amb+0.2*sin(u_draw[7].w*7.0)); dir=amb; }\n"
         + "   tint.rgb=clamp(amb+dir*d,0.0,1.0); }\n"
         + "  if(u_gen.x>0.5){ vec3 toward=normalize(vec3(-960.0,1980.0,96.0)-local); vec3 "
             "r=n*(2.0*dot(n,toward))-toward; float l=max(0.0,dot(r,viewer)); "
             "tint.a=min(1.0,l*l*l*l)*u_draw[5].w; } }\n"
         + "}\n",
     MODEL_FRAGMENT_SHADER: str = "#version 330\n"
         "in vec2 uv; in vec4 tint; uniform sampler2D skin; uniform vec4 u_stage; uniform vec4 "
         "u_gen; out vec4 finalColor;\n"
         + "void main(){ vec4 t=texture(skin,uv); vec4 "
             "c=u_stage.z>0.5?vec4(mix(t.rgb,t.rgb*tint.rgb,t.a),tint.a):t*tint;\n"
         + " int test=int(u_gen.y+0.5); "
             "if((test==1&&c.a<=0.0)||(test==2&&c.a<0.5)||(test==3&&c.a>=0.5)) discard; "
             "finalColor=c; }\n";

glob MODEL_PLAIN_STEPS: list[bytes] = [
    b"\x00\x00\x80?\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00",
    b"\x00\x00\x00\x00\x00\x00\x80?\x00\x00\x00\x00\x00\x00\x00\x00",
    b"\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00",
];

obj ModelGpu {
    has program: GpuProgram = GpuProgram(),
        corner: int = -1,
        quad: int = -1,
        loaded: bool = False,
        checked: bool = False,
        legacy: bool = False,
        active: bool = False,
        blend: int = -1,
        cull: int = 0,
        params: bytearray = bytearray(128),
        stage: bytearray = bytearray(16),
        fog: bytearray = bytearray(64);
}

glob MODEL_GPU: ModelGpu = ModelGpu();
def models_legacy -> bool;

def model_program -> ModelGpu;
def begin_model_pass;
def open_model_pass -> bool;
def end_model_pass;
def model_blend(gpu: ModelGpu, source: int, destination: int, mesh: GpuMesh);
def model_cull(gpu: ModelGpu, cull: int);
def model_normal_code(n: Vec3) -> float;
def model_normal_decode(code: float) -> Vec3;

obj ModelKeyframes {
    has texels: bytes = b"",
        width: int = 0,
        height: int = 0,
        bases: list[int] = [],
        vertices: list[int] = [],
        frames: int = 0;
}

def pack_model_keyframes(model: AnimatedModel) -> ModelKeyframes;

glob MODEL_CORNER_STRIDE: int = 20;

obj ModelCorners {
    has records: bytes = b"",
        firsts: list[int] = [],
        counts: list[int] = [];
}

def surface_sprite(surface: AnimatedSurface) -> str;

def pack_model_corners(model: AnimatedModel, keyframes: ModelKeyframes) -> ModelCorners;

obj UploadedStage {
    has texture: int,
        surface: int,
        environment: bool,
        blend: str,
        source: ModelStage = ModelStage(),
        cull: int = 0,
        fullbright: bool = False,
        frames: list[int] = [],
        frequency: float = 0.0,
        blended: bool = False,
        gl_source: int = 1,
        gl_destination: int = 0,
        depth_write: bool = True,
        lit: bool = False,
        entity_tint: bool = False,
        tc_gen: float = 0.0,
        vectors: bytes = b"",
        gen: bytes = b"",
        fixed_tint: bytes = b"",
        deform_values: list[bytes] = [];
    def plan;
    def tint(seconds: float, entity: list[float]) -> bytes;
}

glob MODEL_NO_GEN: bytes = b"\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00";

glob MODEL_ENTITY_COLOR: list[float] = [0.0, 0.0, 0.0, 0.0];
def steady_push(deforms: list[Deform]) -> float;
def upload_skin(skin: Texture) -> int;

obj ModelRenderer {
    has model: AnimatedModel = AnimatedModel(),
        textures: list[int] = [],
        stages: list[UploadedStage] = [],
        radius: float = 0.0,
        mesh: GpuMesh = GpuMesh(),
        keyframes: int = 0,
        frame_count: int = 0,
        firsts: list[int] = [],
        counts: list[int] = [],
        opaque: list[bool] = [];

    def upload(model: AnimatedModel, skins: list[Texture]);
    def upload_frames(model: AnimatedModel);
    def draw(
        origin: Vec3,
        yaw: float,
        first: int = 0,
        second: int = 0,
        blend: float = 0.0,
        eye: Vec3 = Vec3(),
        seconds: float = 0.0,
        batched: bool = False,
        illumination: Illumination = Illumination(),
        basis: Basis | None = None,
        fog: FogVolume | None = None,
        fog_image: int = 0,
        forward: Vec3 = Vec3(x=1.0),
        alpha: float = 1.0,
        overlay: ModelRenderer | None = None,
        entity_color: list[float] = MODEL_ENTITY_COLOR,
    );
    def set_fog(gpu: ModelGpu, fog: FogVolume, eye: Vec3, forward: Vec3);
    def draw_immediate(
        origin: Vec3,
        yaw: float,
        first: int = 0,
        second: int = 0,
        blend: float = 0.0,
        eye: Vec3 = Vec3(),
        seconds: float = 0.0,
        batched: bool = False,
        illumination: Illumination = Illumination(),
        basis: Basis | None = None,
        fog: FogVolume | None = None,
        fog_image: int = 0,
        forward: Vec3 = Vec3(x=1.0),
        alpha: float = 1.0,
        overlay: ModelRenderer | None = None,
        entity_color: list[float] = MODEL_ENTITY_COLOR,
    );

    def close;
}

def model_fog(fogs: list[FogVolume], origin: Vec3, radius: float) -> FogVolume | None;

obj ModelScene {
    has resources: dict[str, ModelRenderer] = {};

    def upload(world: World);

    def draw(
        world: World,
        eye: Vec3 = Vec3(),
        seconds: float = 0.0,
        culling: bool = False,
        yaw: float = 0.0,
        pitch: float = 0.0,
        fov: float = 72.0,
        aspect: float = 1.7777777778,
        lighting: Lighting = Lighting(),
        fogs: list[FogVolume] = [],
        fog_image: int = 0,
        blend: TickBlend = TickBlend(),
    );

    def draw_models(
        draws: list[ModelDraw],
        eye: Vec3,
        seconds: float,
        culling: bool,
        yaw: float,
        pitch: float,
        fov: float,
        aspect: float,
        lighting: Lighting,
        fogs: list[FogVolume],
        fog_image: int,
        forward: Vec3,
    );

    def close;
}

def sphere_in_view(
    delta: Vec3, radius: float, yaw: float, pitch: float, fov: float, aspect: float
) -> bool;
