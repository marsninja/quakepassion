import struct;

import from raylib {
    Matrix,
    MatrixMultiply,
    rlActiveTextureSlot,
    rlDisableShader,
    rlDisableTexture,
    rlDisableVertexArray,
    rlDisableVertexBuffer,
    rlDrawRenderBatchActive,
    rlDrawVertexArray,
    rlDrawVertexArrayElements,
    rlDrawVertexArrayElementsInstanced,
    rlDrawVertexArrayInstanced,
    rlEnableShader,
    rlEnableTexture,
    rlEnableVertexArray,
    rlEnableVertexAttribute,
    rlEnableVertexBuffer,
    rlGetLocationAttrib,
    rlGetLocationUniform,
    rlGetMatrixModelview,
    rlGetMatrixProjection,
    rlGetVersion,
    rlLoadShaderProgram,
    rlLoadTexture,
    rlLoadVertexArray,
    rlLoadVertexBuffer,
    rlLoadVertexBufferElement,
    rlSetUniform,
    rlSetUniformMatrix,
    rlSetVertexAttribute,
    rlSetVertexAttributeDivisor,
    rlTextureParameters,
    rlUnloadShaderProgram,
    rlUnloadTexture,
    rlUnloadVertexArray,
    rlUnloadVertexBuffer,
    rlUpdateTexture,
    rlUpdateVertexBuffer,
    rlUpdateVertexBufferElements,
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
