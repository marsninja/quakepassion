import os;

glob FLOOR: int = 0,
     WALL_SLOT: int = 1,
     CEILING: int = 2,
     TRIM: int = 3,
     ACCENT: int = 4,
     SLOTS: int = 5,
     DISTRICTS: int = 6;

glob MAT_WATER: int = 30,
     MAT_SLIME: int = 31,
     MAT_LAVA: int = 32,
     MAT_TELEPORT: int = 33,
     MAT_BUTTON: int = 34,
     MAT_SHOOT: int = 35,
     MAT_KEYDOOR: int = 36,
     MAT_SIGN: int = 37,
     MAT_LAMP: int = 38,
     LAMP_COLORS: int = 16;

glob DISTRICT_NAMES: list[str] = [
    "Stone Keep",
    "Slipgate Base",
    "Strogg Outpost",
    "Deep Mines",
    "Gothic Ruin",
    "Arena Works",
];

glob DISTRICT_TEXTURES: list[list[list[str]]] = [
    [
        ["q1", "e1m2", "stone1_3"],
        ["q1", "e1m2", "wbrick1_5"],
        ["q1", "e1m2", "wizmet1_2"],
        ["q1", "e1m2", "wizmet1_7"],
        ["q1", "e1m2", "wizwood1_5"],
    ],
    [
        ["q1", "e1m1", "sfloor4_2"],
        ["q1", "e1m1", "tech04_1"],
        ["q1", "e1m1", "tech01_1"],
        ["q1", "e1m1", "tech08_1"],
        ["q1", "e1m1", "crate0_side"],
    ],
    [
        ["q2", "", "e1u1/floor3_1"],
        ["q2", "", "e1u1/metal3_2"],
        ["q2", "", "e1u1/ceil1_1"],
        ["q2", "", "e1u1/box1_3"],
        ["q2", "", "e1u1/box3_1"],
    ],
    [
        ["q2", "", "e2u1/florr1_1"],
        ["q2", "", "e2u1/mine02_1"],
        ["q2", "", "e2u1/metal3_1"],
        ["q2", "", "e2u1/metal37_1"],
        ["q2", "", "e2u1/crys1_1"],
    ],
    [
        ["q3", "", "textures/gothic_floor/metalbridge06"],
        ["q3", "", "textures/gothic_block/blocks15"],
        ["q3", "", "textures/gothic_block/blocks18c"],
        ["q3", "", "textures/gothic_trim/baseboard09_c"],
        ["q3", "", "textures/gothic_wall/iron01_e"],
    ],
    [
        ["q3", "", "textures/base_floor/diamond2c"],
        ["q3", "", "textures/base_wall/concrete"],
        ["q3", "", "textures/base_wall/basewall01"],
        ["q3", "", "textures/base_trim/pewter"],
        ["q3", "", "textures/base_wall/bluemetal2"],
    ],
];

glob SLOT_NAMES: list[str] = ["floor", "wall", "ceiling", "trim", "accent"];

obj DistrictTable {
    has names: list[str] = [],
        slots: list[list[list[str]]] = [];
}

def district_table -> DistrictTable;
def material_word(spec: list[str]) -> str;
def material_spec(word: str) -> list[str] | None;
def table_text(table: DistrictTable) -> str;
def table_from(text: str, base: DistrictTable | None = None) -> DistrictTable;
def districts_path -> str;
def kept_table -> DistrictTable;
def district_names -> list[str];

glob SPECIAL_TEXTURES: list[list[str]] = [
    ["q1", "e1m1", "*water0"],
    ["q1", "e1m1", "*slime0"],
    ["q1", "e3m2", "*lava1"],
    ["q1", "e1m1", "*teleport"],
    ["q1", "e1m1", "+0basebtn"],
    ["q1", "e1m2", "+0shoot"],
    ["q1", "e1m2", "wkey02_2"],
    ["q1", "e1m2", "exit02_2"],
];

glob LAMP_RGB: list[list[float]] = [
    [1.0, 0.77, 0.5],
    [0.68, 0.86, 1.0],
    [0.95, 0.94, 0.86],
    [1.0, 0.62, 0.36],
    [1.0, 0.68, 0.78],
    [0.58, 0.72, 1.0],
    [0.9, 0.9, 0.9],
    [0.9, 0.9, 0.9],
    [0.9, 0.9, 0.9],
    [0.9, 0.9, 0.9],
    [1.0, 0.84, 0.32],
    [0.72, 0.9, 1.0],
    [0.45, 1.0, 0.52],
    [1.0, 0.36, 0.3],
    [1.0, 1.0, 1.0],
    [0.9, 0.9, 0.9],
];

def material(zone: int, slot: int) -> int;

def expand(texture: Texture, palette: bytes, source: str) -> Texture;

def lamp_textures -> list[Texture];

obj Loader {
    has catalog: AssetCatalog,
        q1_maps: dict[str, list[Texture]] = {},
        q1_palette: bytes = b"",
        q2_palette: bytes = b"";

    def q1(map_name: str, name: str) -> Texture;

    def q2(name: str) -> Texture;

    def q3(name: str) -> Texture;

    def load(spec: list[str]) -> Texture;
}

def editor_material_names(table: DistrictTable | None = None) -> dict[str, str];

def load_materials(directory: str, table: DistrictTable | None = None) -> list[Texture];
