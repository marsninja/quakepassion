import os;
import struct;

glob CUBE_VERTEX_SHADER: str = "#version 330\n"
         "in vec3 corner; in vec4 place; in vec4 shade; uniform mat4 mvp; out vec4 tint;\n"
         + "void main(){ tint=shade; gl_Position=mvp*vec4(place.xyz+corner*place.w,1.0); }\n",
     CUBE_FRAGMENT_SHADER: str = "#version 330\n"
         "in vec4 tint; out vec4 finalColor;\n"
         "void main(){ finalColor=tint; }\n";

glob CUBE_BATCH_CAPACITY: int = 1024,
     CUBE_RECORD_BYTES: int = 20;
def unit_cube_corners -> list[float];

obj CubeBatch {
    has program: GpuProgram = GpuProgram(),
        mesh: GpuMesh = GpuMesh(),
        records: bytearray = bytearray(0),
        count: int = 0,
        ready: bool = False,
        legacy: bool = False,
        checked: bool = False;
    def immediate -> bool;

    def prepare;
    def add(x: float, y: float, z: float, size: float, red: int, green: int, blue: int, alpha: int);
    def draw;

    def close;
}
