import math;

node Bone {
    has name: str,
        offset: Vec3 = Vec3(),
        length: float = 0.3,
        radius: float = 0.08,
        tip_radius: float = 0.06,
        material: str = "flesh",
        pitch: float = 0.0,
        roll: float = 0.0,
        yaw: float = 0.0,
        world: Frame = Frame();
}

edge Child: Bone --> Bone {}

edge Wears: Bone --> Prim {}

def turned(v: Vec3, roll: float, pitch: float, yaw: float) -> Vec3;

walker PoseWalk {
    has root_at: Vec3 = Vec3(),
        whole_pitch: float = 0.0,
        whole_roll: float = 0.0;

    can place with Bone entry;
}

def carried(parent: Frame, offset: Vec3, roll: float, pitch: float, yaw: float) -> Frame;

walker Gather {
    has bones: list[Bone] = [];

    can take with Bone entry;
}

obj Body {
    has hips: Bone,
        plan: str,
        stance: float = 1.0,
        size: float = 0.5;

    def bones -> list[Bone];

    def named(name: str) -> Bone | None;
}

def:priv bone(
    name: str, offset: Vec3, length: float, radius: float, tip: float, material: str
) -> Bone;
def body_plan(path: str) -> tuple[str, float];
def build_body(path: str, seed: int) -> Body;
def actions_of(names: list[str]) -> list[tuple[str, float]];
def action_kind(stem: str) -> str;
def pose_bones(body: Body, kind: str, t: float, seed: int) -> tuple[float, float, float];

glob ARM_SPREAD: float = 14.0,
     HUNCH: float = -12.0;

obj Traits {
    has armoured: bool = False,
        helmet: bool = False,
        horns: bool = False,
        spikes: bool = False,
        claws: bool = False,
        lumpy: bool = False,
        pack: bool = False,
        blade: bool = False;
}

def:priv says_any(lower: str, words: list[str]) -> bool;

def traits_of(path: str) -> Traits;
def:priv on_bone(b: Bone, f: float, ahead: float = 0.0, side: float = 0.0) -> Vec3;
def:priv limb(
    b: Bone, r1: float, r2: float, material: str, blend: float, f0: float = 0.0, f1: float = 1.0
) -> Prim;
def:priv lump(
    b: Bone,
    f: float,
    ahead: float,
    side: float,
    rx: float,
    ry: float,
    rz: float,
    material: str,
    blend: float,
) -> Prim;
def:priv slab(
    b: Bone,
    f: float,
    ahead: float,
    side: float,
    hx: float,
    hy: float,
    hz: float,
    round: float,
    material: str,
    blend: float,
) -> Prim;
def:priv point_from(start: Vec3, end: Vec3, r: float, material: str) -> Prim;
def dress(body: Body, path: str, seed: int, armed: bool);

obj Skin {
    has shaper: Shaper,
        holders: list[Bone] = [],
        firsts: list[int] = [],
        seconds: list[int] = [],
        shares: list[float] = [],
        first_places: list[Vec3] = [],
        second_places: list[Vec3] = [];
    def posed -> list[Vec3];
}

def skin_of(body: Body, names: list[str], budget: int, seed: int) -> Skin;
def point_budget(kind: str) -> int;
def armed_kind(path: str) -> bool;
def fit_to(
    points: list[Vec3], rest_low: Vec3, rest_high: Vec3, low: Vec3, high: Vec3
) -> list[Vec3];

def:priv bounds_of(points: list[Vec3]) -> tuple[Vec3, Vec3];
def character_doc(path: str, facts: ModelFacts, first_low: Vec3, first_high: Vec3) -> ModelDoc
    | None;

glob Q3_ANIMATIONS: list[str] = [
    "BOTH_DEATH1",
    "BOTH_DEAD1",
    "BOTH_DEATH2",
    "BOTH_DEAD2",
    "BOTH_DEATH3",
    "BOTH_DEAD3",
    "TORSO_GESTURE",
    "TORSO_ATTACK",
    "TORSO_ATTACK2",
    "TORSO_DROP",
    "TORSO_RAISE",
    "TORSO_STAND",
    "TORSO_STAND2",
    "LEGS_WALKCR",
    "LEGS_WALK",
    "LEGS_RUN",
    "LEGS_BACK",
    "LEGS_SWIM",
    "LEGS_JUMP",
    "LEGS_LAND",
    "LEGS_JUMPB",
    "LEGS_LANDB",
    "LEGS_IDLE",
    "LEGS_IDLECR",
    "LEGS_TURN",
];
def animation_ranges(text: str) -> list[tuple[int, int]];
def q3_action(ranges: list[tuple[int, int]], part: str, frame: int) -> tuple[str, float];
def in_frame(points: list[Vec3], frame: Frame) -> list[Vec3];

glob LEGS_BONES: list[str] = ["thigh_l", "thigh_r", "shin_l", "shin_r"],
     TORSO_BONES: list[str] = ["torso", "arm_l", "arm_r", "fore_l", "fore_r"],
     HEAD_BONES: list[str] = ["head"];
def player_part_doc(
    path: str,
    part_name: str,
    facts: ModelFacts,
    ranges: list[tuple[int, int]],
    legs_low: Vec3,
    legs_high: Vec3,
) -> ModelDoc;
