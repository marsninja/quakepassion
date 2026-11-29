obj Materials {
    def texture(name: str) -> Texture abst;
    def archives -> AssetCatalog | None;
}

obj SwatchMaterials(Materials) {
    def texture(name: str) -> Texture;
}

def swatch_texture(name: str) -> Texture;
def material_hidden(name: str) -> bool;

glob LIQUID_BITS: int = 56;
def brush_contents(sides: list[Side]) -> int;
def switch_styles(items: list[Item]) -> dict[str, int];

obj LiveLevel {
    has bsp: Bsp,
        faces_of: dict[int, list[int]] = {},
        brushes: int = 0,
        warnings: list[str] = [],
        shapes: list[list[list[Vec3]]] = [],
        light_notes: str = "",
        portals: list[list[Vec3]] = [],
        portal_ends: list[int] = [];
}

obj LiveCompiler {
    has materials: Materials,
        result: LiveLevel = LiveLevel(bsp=Bsp(game="passion")),
        texture_index: dict[str, int] = {},
        low: Vec3 = Vec3(x=-256.0, y=-256.0, z=-256.0),
        high: Vec3 = Vec3(x=256.0, y=256.0, z=256.0),
        cutter: FaceCutter | None = None,
        cut_index: dict[int, int] = {};

    def texture(name: str) -> int;
    def add(solid: Solid, model: int, volume: bool = False);
    def add_steps(solid: Solid, model: int, volume: bool = False) -> Iterator[str];

    def begin_model -> int;
    def end_model(model: int);
}

def compile_scene(scene: Scene, materials: Materials, cut: bool = False) -> LiveLevel;

obj Compiling {
    has compiler: LiveCompiler | None = None,
        done: int = 0,
        total: int = 0;
}

glob COMPILE_SLICE: int = 12;
def compile_steps(scene: Scene, materials: Materials, cut: bool, into: Compiling) -> Iterator[str];

obj LiveChanges {
    has faces: list[int] = [],
        brushes: list[int] = [];
}

def:priv same_point(first: Vec3, second: Vec3) -> bool;
def:priv liquid_material(name: str) -> bool;
def level_changes(old: Bsp, new: Bsp) -> LiveChanges | None;
def take_changes(old: Bsp, new: Bsp, changes: LiveChanges);
