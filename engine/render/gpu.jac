import struct;

import from vendor.raylib {
    obj Matrix {
        has m0: f32,
            m4: f32,
            m8: f32,
            m12: f32,
            m1: f32,
            m5: f32,
            m9: f32,
            m13: f32,
            m2: f32,
            m6: f32,
            m10: f32,
            m14: f32,
            m3: f32,
            m7: f32,
            m11: f32,
            m15: f32;
    }

    def rlLoadVertexArray -> u32;
    def rlEnableVertexArray(vaoId: u32) -> bool;
    def rlDisableVertexArray -> None;
    def rlLoadVertexBuffer(buffer: bytes, size: i32, dynamic: bool) -> u32;
    def rlLoadVertexBufferElement(buffer: bytes, size: i32, dynamic: bool) -> u32;
    def rlUpdateVertexBuffer(bufferId: u32, data: bytes, dataSize: i32, offset: i32) -> None;
    def rlUpdateVertexBufferElements(id: u32, data: bytes, dataSize: i32, offset: i32) -> None;
    def rlEnableVertexBuffer(id: u32) -> None;
    def rlDisableVertexBuffer -> None;
    def rlSetVertexAttribute(
        index: u32, compSize: i32, kind: i32, normalized: bool, stride: i32, offset: i32
    ) -> None;
    def rlEnableVertexAttribute(index: u32) -> None;
    def rlSetVertexAttributeDivisor(index: u32, divisor: i32) -> None;
    def rlDrawVertexArray(offset: i32, count: i32) -> None;
    def rlDrawVertexArrayElements(offset: i32, count: i32, buffer: ptr) -> None;
    def rlDrawVertexArrayInstanced(offset: i32, count: i32, instances: i32) -> None;
    def rlDrawVertexArrayElementsInstanced(
        offset: i32, count: i32, buffer: ptr, instances: i32
    ) -> None;
    def rlUnloadVertexArray(vaoId: u32) -> None;
    def rlUnloadVertexBuffer(vboId: u32) -> None;
    def rlLoadShaderProgram(vsCode: str, fsCode: str) -> u32;
    def rlGetVersion -> i32;
    def rlUnloadShaderProgram(id: u32) -> None;
    def rlGetLocationUniform(shaderId: u32, uniformName: str) -> i32;
    def rlGetLocationAttrib(shaderId: u32, attribName: str) -> i32;
    def rlEnableShader(id: u32) -> None;
    def rlDisableShader -> None;
    def rlSetUniform(locIndex: i32, value: bytes, uniformType: i32, count: i32) -> None;
    def rlSetUniformMatrix(locIndex: i32, mat: Matrix) -> None;
    def rlGetMatrixModelview -> Matrix;
    def rlGetMatrixProjection -> Matrix;
    def MatrixMultiply(left: Matrix, right: Matrix) -> Matrix;
    def rlDrawRenderBatchActive -> None;
    def rlActiveTextureSlot(slot: i32) -> None;
    def rlEnableTexture(id: u32) -> None;
    def rlDisableTexture -> None;
    def rlLoadTexture(data: bytes, width: i32, height: i32, format: i32, mipmapCount: i32) -> u32;
    def rlUpdateTexture(
        id: u32, offsetX: i32, offsetY: i32, width: i32, height: i32, format: i32, data: bytes
    ) -> None;
    def rlUnloadTexture(id: u32) -> None;
    def rlTextureParameters(id: u32, param: i32, value: i32) -> None;
    def qpDepthFunc(func: i32) -> None;
    def qpReadDepth(x: f32, y: f32) -> f32;
}

glob GL_FLOAT: int = 5126,
     GL_UNSIGNED_BYTE: int = 5121,
     GL_UNSIGNED_SHORT: int = 5123;

glob GL_LEQUAL: int = 515,
     GL_EQUAL: int = 514;

glob UNIFORM_FLOAT: int = 0,
     UNIFORM_VEC2: int = 1,
     UNIFORM_VEC3: int = 2,
     UNIFORM_VEC4: int = 3,
     UNIFORM_INT: int = 4,
     UNIFORM_SAMPLER2D: int = 8;

glob PIXEL_RGBA32F: int = 10,
     PIXEL_RGBA8: int = 7;

glob MESH_VERTEX_LIMIT: int = 65535;

glob RL_OPENGL_ES_30: int = 6;

obj VertexAttribute {
    has location: int,
        components: int,
        kind: int,
        normalized: bool = False,
        offset: int = 0,
        divisor: int = 0;
}

obj GpuMesh {
    has vao: int = 0,
        vbo: int = 0,
        ibo: int = 0,
        instances: int = 0,
        stride: int = 0,
        vertex_count: int = 0,
        index_capacity: int = 0,
        instance_capacity: int = 0;
    def upload(
        vertices: bytes,
        stride: int,
        attributes: list[VertexAttribute],
        indices: bytes = b"",
        index_capacity: int = 0,
        dynamic: bool = False,
    );
    def upload_instances(capacity: int, stride: int, attributes: list[VertexAttribute]);
    def set_indices(indices: bytes);
    def set_vertices(data: bytes, offset: int = 0);
    def set_instances(data: bytes, offset: int = 0);

    def bind;

    def unbind;
    def draw_indices(first: int, count: int);
    def draw_vertices(first: int, count: int);
    def draw_instances(first: int, count: int, instances: int);

    def close;
}

obj GpuProgram {
    has id: int = 0,
        locations: dict[str, int] = {},
        sent: dict[int, bytes] = {};
    def load(vertex: str, fragment: str);

    def uniform(name: str) -> int;

    def attribute(name: str) -> int;
    def begin;

    def end;

    def set_matrix(name: str, value: Matrix);
    def send(name: str, packed: bytes, kind: int, count: int);

    def set_float(name: str, value: float);

    def set_int(name: str, value: int);

    def set_vec2(name: str, x: float, y: float);

    def set_vec3(name: str, value: Vec3);
    def set_vec4s(name: str, packed: bytes);
    def set_floats(name: str, packed: bytes);
    def set_texture(name: str, slot: int, texture: int);

    def close;
}

def shader_text(source: str) -> str;
def depth_equal(on: bool);
def read_depth(x: float, y: float) -> float;
def view_matrix -> Matrix;

def projection_matrix -> Matrix;
def view_projection -> Matrix;
def upload_float_texture(texels: bytes, width: int, height: int) -> int;
def pack_floats(values: list[float]) -> bytes;
def pack_indices(values: list[int]) -> bytes;
