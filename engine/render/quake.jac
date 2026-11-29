import math;
import struct;

import from vendor.raylib {
    def rlActiveTextureSlot(slot: i32) -> None;
    def rlEnableTexture(id: u32) -> None;
    def rlDisableTexture -> None;
    def rlEnableShader(id: u32) -> None;

    obj Image {
        has data: ptr,
            width: i32,
            height: i32,
            mipmaps: i32,
            format: i32;
    }

    obj Texture2D {
        has id: u32,
            width: i32,
            height: i32,
            mipmaps: i32,
            format: i32;
    }

    def rlDisableDepthMask -> None;
    def rlEnableDepthMask -> None;
    def rlColorMask(r: bool, g: bool, b: bool, a: bool) -> None;
    def rlDisableBackfaceCulling -> None;
    def rlEnableBackfaceCulling -> None;
    def LoadImageFromMemory(fileType: str, fileData: bytes, dataSize: i32) -> Image;
    def LoadTextureFromImage(image: Image) -> Texture2D;
    def UnloadImage(image: Image) -> None;
    def rlLoadTexture(data: bytes, width: i32, height: i32, format: i32, mipmapCount: i32) -> u32;
    def rlUpdateTexture(
        id: u32, offsetX: i32, offsetY: i32, width: i32, height: i32, format: i32, data: bytes
    ) -> None;
    def rlUnloadTexture(id: u32) -> None;
    def rlTextureParameters(id: u32, param: i32, value: i32) -> None;
    def rlDrawRenderBatchActive -> None;
    def BeginBlendMode(mode: i32) -> None;
    def EndBlendMode -> None;
    def rlSetBlendFactors(src: i32, dst: i32, equation: i32) -> None;
    def rlDrawVertexArrayElements(offset: i32, count: i32, buffer: ptr) -> None;
    def rlDisableVertexArray -> None;
}

obj LightRect {
    has x: int = 0,
        y: int = 0,
        layer: float = 0.0;
}

glob WHITE_TINT: bytes = b"\x00\x00\x80?\x00\x00\x80?\x00\x00\x80?\x00\x00\x80?";

obj StagePlan {
    has texture: int = 0,
        batch: SurfaceBatch = SurfaceBatch(),
        stage: ModelStage = ModelStage(),
        deforms: list[Deform] = [],
        key: str = "",
        blended: bool = False,
        source: int = 1,
        destination: int = 0,
        depth_write: bool = True,
        depth_equal: bool = False,
        two_sided: bool = False,
        images: list[int] = [],
        light: bool = False,
        rgb_mode: int = 0,
        alpha_mode: int = 0,
        tc_gen: int = 0,
        fog_mode: int = 0,
        tint: bytes = b"",
        tcmods: list[bytes] = [],
        tc_steps: int = 0,
        deform_values: list[bytes] = [],
        deform_count: int = 0;
}

obj QuakeRenderer {
    has lighting: Lighting = Lighting(),
        overbright: bool = False,
        textures: list[int] = [],
        sky: list[int] = [],
        single_pass: bool = False,
        atlas: int = 0,
        atlas_size: int = 2048,
        atlas_unit: int = 1,
        rects: list[LightRect] = [],
        stage_images: dict[int, list[list[int]]] = {},
        sky_layers: dict[int, list[int]] = {},
        open_sky_layers: list[int] = [],
        anim_frames: dict[int, list[int]] = {},
        anim_alternates: dict[int, list[int]] = {},
        world_faces: int = 0,
        cloud_images: list[list[int]] = [],
        white: int = 0,
        time: float = 0.0,
        fog_image: int = 0,
        view_forward: Vec3 = Vec3(x=1.0),
        blend: TickBlend = TickBlend(),
        cloud_offsets: list[Vec3] = [],
        cloud_points: list[Vec3] = [],
        cloud_coords: list[float] = [],
        cloud_height_cached: float = -1.0,
        stage_state: str = "",
        stage_blended: bool = False,
        stage_equal: bool = False,
        portal_image: int = 0,
        portal_normal: Vec3 = Vec3(),
        portal_dist: float = 0.0,
        portal_width: float = 1.0,
        portal_height: float = 1.0,
        box_program: GpuProgram = GpuProgram(),
        box_mesh: GpuMesh = GpuMesh(),
        backdrop_program: GpuProgram = GpuProgram(),
        backdrop_mesh: GpuMesh = GpuMesh(),
        chunks: list[GpuMesh] = [],
        face_chunks: list[int] = [],
        face_bases: list[int] = [],
        face_sizes: list[int] = [],
        face_batches: list[list[int]] = [],
        face_runs: list[bytes] = [],
        brush_face: list[bool] = [],
        batches: list[SurfaceBatch] = [],
        batch_ids: dict[int, int] = {},
        pass_batches: dict[int, list[SurfaceBatch]] = {},
        views: list[VisibleIndices] = [],
        view_clock: int = 0,
        brush_models: list[BrushModel] = [],
        brush_groups: list[BrushGroup] = [],
        brush_matrices: list[Matrix] = [],
        brush_lists: IndexLists = IndexLists(),
        brush_buffers: ChunkIndices = ChunkIndices(),
        brush_signature: list[int] = [],
        brush_batches: dict[int, bool] = {},
        brush_count: int = 0,
        cloud_mesh: GpuMesh = GpuMesh(),
        cloud_vertices: int = 0,
        curve_bases: dict[int, int] = {},
        curve_steps: dict[int, list[float]] = {},
        curve_runs: dict[int, dict[int, bytes]] = {},
        lod_curve_error: float = CURVE_LOD_ERROR,
        flare_faces: dict[int, bool] = {},
        shown_flares: dict[int, bool] = {},
        lit_program: GpuProgram = GpuProgram(),
        warp_program: GpuProgram = GpuProgram(),
        sky_program: GpuProgram = GpuProgram(),
        base_program: GpuProgram = GpuProgram(),
        stage_program: GpuProgram = GpuProgram(),
        fog_program: GpuProgram = GpuProgram(),
        style_values: list[float] = [],
        styles_dirty: bool = True,
        bound_chunk: int = -1,
        bound_buffer: int = -1,
        placed_group: int = -2,
        uniform_values: dict[int, dict[str, bytes]] = {},
        uniform_ints: dict[int, dict[str, int]] = {},
        stage_plans: dict[int, list[StagePlan]] = {},
        opaque_plans: list[list[StagePlan]] = [],
        translucent_shaders: list[int] = [],
        portal_shaders: list[int] = [];

    def upload_image(texture: Texture) -> int;
    def draw_sky(eye: Vec3, angle: float = 0.0, axis: Vec3 = Vec3());

    def upload(level: Level);
    def upload_lightmaps(level: Level);
    def load_programs(level: Level);
    def face_passes(level: Level, index: int) -> list[int];
    def build_world(level: Level);
    def pack_face(level: Level, f: int, out: bytearray, offset: int);
    def refresh_faces(level: Level, changed: list[int]) -> bool;
    def visible_indices(level: Level, faces: list[int], eye: Vec3) -> VisibleIndices;
    def gather_curves(level: Level, view: VisibleIndices, eye: Vec3);
    def update_brushes(level: Level);
    def hold_placements(level: Level, tick: int);

    def group_brushes(level: Level);
    def build_animations(level: Level);
    def shown_texture(level: Level, t: int, index: int) -> int;
    def frame_texture(level: Level, t: int, frame: int, world: bool) -> int;
    def draw_clouds(level: Level, eye: Vec3);
    def build_cloud_dome(height: float);
    def upload_sky_layers(level: Level);
    def upload_layer_pair(back: bytearray, front: bytearray, size: int) -> list[int];
    def upload_open_sky(level: Level);
    def upload_stages(level: Level);
    def animate_styles(level: Level, values: dict[int, float]);
    def bind_chunk(c: int, buffers: ChunkIndices);
    def begin_batches(program: GpuProgram);
    def resume(program: GpuProgram);

    def end_batches(program: GpuProgram);
    def place(program: GpuProgram, group: int, tinted: bool);
    def draw_spans(spans: list[IndexSpan], buffers: ChunkIndices);
    def batch_texture(level: Level, batch: SurfaceBatch, group: int) -> int;
    def draw_batch(
        program: GpuProgram,
        level: Level,
        batch: SurfaceBatch,
        view: VisibleIndices,
        textured: bool,
        tinted: bool = False,
    );
    def draw_opaque_pass(program: GpuProgram, level: Level, kind: int, view: VisibleIndices);
    def batches_by_pass(spans: dict[int, list[IndexSpan]]) -> dict[int, list[int]];
    def put_vec4s(program: GpuProgram, name: str, packed: bytes);

    def put_int(program: GpuProgram, name: str, value: int);

    def put_float(program: GpuProgram, name: str, value: float);
    def batch_shown(batch: SurfaceBatch, view: VisibleIndices) -> bool;
    def set_dynamic_lights(program: GpuProgram, level: Level);

    def draw(level: Level, faces: list[int], eye: Vec3) -> int;
    def draw_lightmapped(level: Level, view: VisibleIndices);
    def draw_q1_sky(level: Level, view: VisibleIndices, eye: Vec3);
    def draw_open_sky(level: Level, view: VisibleIndices, eye: Vec3);
    def draw_liquids(level: Level, view: VisibleIndices);
    def draw_single_pass(level: Level, view: VisibleIndices, eye: Vec3);
    def set_view_uniforms(program: GpuProgram, level: Level, eye: Vec3);
    def plan_stages(level: Level);

    def plan_stage(
        level: Level,
        t: int,
        k: int,
        batch: SurfaceBatch,
        stages: list[ModelStage],
        deforms: list[Deform],
    ) -> StagePlan;
    def draw_layered(level: Level, view: VisibleIndices, eye: Vec3);

    def begin_stages(program: GpuProgram, level: Level, eye: Vec3);

    def stage_count(level: Level, t: int) -> int;
    def stage_key(level: Level, t: int, k: int) -> str;
    def use_stage_state(
        key: str,
        blended: bool,
        source: int,
        destination: int,
        depth_write: bool,
        two_sided: bool,
        equal: bool = False,
    ) -> bool;
    def set_tcmods(program: GpuProgram, stage: ModelStage);
    def set_deforms(program: GpuProgram, values: list[bytes]);
    def draw_stage(program: GpuProgram, level: Level, plan: StagePlan, view: VisibleIndices);
    def draw_portal_backdrop(level: Level, faces: list[int], deforms: list[Deform], eye: Vec3);
    def draw_fog(level: Level, view: VisibleIndices, eye: Vec3);
    def fog_receiver(level: Level, face: Face) -> bool;

    def close;
}

def sky_turn(point: Vec3, axis: Vec3, degrees: float) -> Vec3;
def sky_matrix(eye: Vec3, axis: Vec3, degrees: float) -> Matrix;
def world_attributes -> list[VertexAttribute];
def same_placement(face: Face, lead: Face) -> bool;
def moved_face(face: Face) -> bool;
def placed_matrix(p: Vec3, motion: Vec3, turn: Basis | None) -> Matrix;
def placement_matrix_at(offset: Vec3) -> Matrix;
def stage_color(stage: ModelStage, seconds: float) -> list[float];
def stage_tint(stage: ModelStage, seconds: float) -> bytes;
def packed_tcmods(stage: ModelStage, seconds: float) -> list[bytes];
def packed_deforms(deforms: list[Deform], seconds: float) -> list[bytes];
def fog_density(s: float, t: float) -> float;
def stage_writes_depth(stage: ModelStage) -> bool;
def stage_blend(stage: ModelStage, k: int) -> list[int];
def tcmod_affine(mod: TexMod, seconds: float) -> list[float];
def compose_affine(o: list[float], m: list[float]) -> list[float];
def stage_affine(stage: ModelStage, seconds: float) -> list[float];
def tcmod_steps(stage: ModelStage, seconds: float) -> list[list[float]];
def fog_adjustment(first: ModelStage, stage: ModelStage) -> int;
def fog_coords(fog: FogVolume, point: Vec3, eye: Vec3, forward: Vec3) -> list[float];

def upload_fog_image -> int;
def gl_factor(name: str) -> int;

obj DeformedShape {
    has points: list[Vec3] = [],
        coords: list[float] = [];
}

def deform_face(face: Face, deforms: list[Deform], eye: Vec3, seconds: float) -> DeformedShape;
def apply_tcmods(stage: ModelStage, s: float, t: float, point: Vec3, seconds: float) -> list[float];
