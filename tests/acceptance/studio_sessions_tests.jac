import os;
import shutil;
import subprocess;
import tempfile;
import from pathlib { Path }
def studio_steps(text: str) -> dict[str, list[str]];
def check_capture(path: Path, colours: int = 65);

def selected(lines: list[str]) -> list[str];
def brush_box(line: str) -> list[list[int]];
def tally(lines: list[str]) -> str;

def brushes(lines: list[str]) -> list[str];
def scene_session(repo: Path, binary: Path, env: dict[str, str], output: Path);
def faces(lines: list[str]) -> list[str];
def tools_session(repo: Path, binary: Path, env: dict[str, str], output: Path);
def logic(lines: list[str]) -> str;
def logic_session(repo: Path, binary: Path, env: dict[str, str], output: Path);
def lit(lines: list[str]) -> int;
def build_session(repo: Path, binary: Path, env: dict[str, str], output: Path);
def convert_session(repo: Path, binary: Path, env: dict[str, str], output: Path);
def assets_session(repo: Path, binary: Path, env: dict[str, str], output: Path);
def setting(lines: list[str], key: str) -> int;
def handy_session(repo: Path, binary: Path, env: dict[str, str], output: Path);
def terrain(lines: list[str]) -> list[int];
def terrain_session(repo: Path, binary: Path, env: dict[str, str], output: Path);
def patches(lines: list[str]) -> list[str];
def patch_session(repo: Path, binary: Path, env: dict[str, str], output: Path);
def draw_session(repo: Path, binary: Path, env: dict[str, str], output: Path);
def bake_word(lines: list[str], key: str) -> int;
def bake_session(repo: Path, binary: Path, env: dict[str, str], output: Path);
def line_word(lines: list[str], prefix: str, key: str) -> str;
def steps_session(repo: Path, binary: Path, env: dict[str, str], output: Path);
def model_word(lines: list[str], key: str) -> str;
def model_session(repo: Path, binary: Path, env: dict[str, str], output: Path);
def lay_numbers(line: str) -> list[float];
def lay_handles(lines: list[str]) -> list[list[float]];
def bone_rows(lines: list[str]) -> dict[str, dict[str, str]];
def bone_end(row: dict[str, str], key: str) -> list[float];
def bones_session(repo: Path, binary: Path, env: dict[str, str], output: Path);
def float_rows(lines: list[str]) -> dict[int, dict[str, str]];
def float_session(repo: Path, binary: Path, env: dict[str, str], output: Path);
def nav_words(line: str) -> dict[str, int];
def nav_session(repo: Path, binary: Path, env: dict[str, str], output: Path);
def stuck_session(repo: Path, binary: Path, env: dict[str, str], output: Path);
def q3map_session(repo: Path, binary: Path, env: dict[str, str], output: Path);
def treedrop_session(repo: Path, binary: Path, env: dict[str, str], output: Path);
def needs_session(repo: Path, binary: Path, env: dict[str, str], output: Path);
def uses_session(repo: Path, binary: Path, env: dict[str, str], output: Path);
def layouts_session(repo: Path, binary: Path, env: dict[str, str], output: Path);
def skin_line(lines: list[str]) -> str;
def skin_session(repo: Path, binary: Path, env: dict[str, str], output: Path);
def tga_texel(data: bytes, x: int, y: int) -> list[int];
def material_sides(text: str) -> list[int];
def shader_word(lines: list[str], key: str) -> str;
def shader_session(repo: Path, binary: Path, env: dict[str, str], output: Path);
def heights_of(lines: list[str]) -> list[int];
def links_session(repo: Path, binary: Path, env: dict[str, str], output: Path);
def links_counted(lines: list[str]) -> int;
def drop_session(repo: Path, binary: Path, env: dict[str, str], output: Path);
def rig_session(repo: Path, binary: Path, env: dict[str, str], output: Path);
def live_session(repo: Path, binary: Path, env: dict[str, str], output: Path);
def off(lines: list[str]) -> list[str];
def project_session(repo: Path, binary: Path, env: dict[str, str], output: Path);
def settings_session(repo: Path, binary: Path, env: dict[str, str], output: Path);
def face_word(line: str, key: str) -> str;
def wrap_session(repo: Path, binary: Path, env: dict[str, str], output: Path);
def patch_shape(lines: list[str]) -> list[str];
def dups_session(repo: Path, binary: Path, env: dict[str, str], output: Path);
def docs_session(repo: Path, binary: Path, env: dict[str, str], output: Path);
def hidden(lines: list[str]) -> int;
def entities_session(repo: Path, binary: Path, env: dict[str, str], output: Path);
def played_word(lines: list[str], key: str) -> str;

def played_at(lines: list[str]) -> list[float];
def play_session(repo: Path, binary: Path, env: dict[str, str], output: Path);
def tree_rows(lines: list[str]) -> int;
def view_word(lines: list[str], key: str) -> str;
def camera_at(lines: list[str]) -> list[int];
def views_session(repo: Path, binary: Path, env: dict[str, str], output: Path);
def made(lines: list[str]) -> int;
def faces_session(repo: Path, binary: Path, env: dict[str, str], output: Path);
def kept_sets(lines: list[str]) -> str;
def select_session(repo: Path, binary: Path, env: dict[str, str], output: Path);
def handles(lines: list[str]) -> str;
def transform_session(repo: Path, binary: Path, env: dict[str, str], output: Path);
def checker_png(size: int = 4) -> bytes;
def shell_session(repo: Path, binary: Path, env: dict[str, str], output: Path);
def studio(name: str);

test "studio shell session" {
    studio("shell");
}

test "studio scene session" {
    studio("scene");
}

test "studio tools session" {
    studio("tools");
}

test "studio logic session" {
    studio("logic");
}

test "studio build session" {
    studio("build");
}

test "studio assets session, then the terrain session" {
    studio("assets");
    studio("terrain");
}

test "studio handy session" {
    studio("handy");
}

test "studio patch session" {
    studio("patch");
}

test "studio draw session" {
    studio("draw");
}

test "studio transform session" {
    studio("transform");
}

test "studio select session" {
    studio("select");
}

test "studio faces session" {
    studio("faces");
}

test "studio views session" {
    studio("views");
}

test "studio play session" {
    studio("play");
}

test "studio entities session" {
    studio("entities");
}

test "studio docs session" {
    studio("docs");
}

test "studio dups session" {
    studio("dups");
}

test "studio wrap session" {
    studio("wrap");
}

test "studio settings session" {
    studio("settings");
}

test "studio bake session" {
    studio("bake");
}

test "studio steps session" {
    studio("steps");
}

test "studio project session" {
    studio("project");
}

test "studio live session" {
    studio("live");
}

test "studio model session" {
    studio("model");
}

test "studio rig session" {
    studio("rig");
}

test "studio drop session" {
    studio("drop");
}

test "studio links session" {
    studio("links");
}

test "studio shader session" {
    studio("shader");
}

test "studio skin session" {
    studio("skin");
}

test "studio bones session" {
    studio("bones");
}

test "studio float session" {
    studio("float");
}

test "studio nav session" {
    studio("nav");
}

test "studio stuck session" {
    studio("stuck");
}

test "studio q3map session" {
    studio("q3map");
}

test "studio treedrop session" {
    studio("treedrop");
}

test "studio needs session" {
    studio("needs");
}

test "studio uses session" {
    studio("uses");
}

test "studio layouts session" {
    studio("layouts");
}

test "studio convert session" {
    studio("convert");
}
