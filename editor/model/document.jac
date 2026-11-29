import math;

edge HasPart: ModelDoc --> Part {
    has index: int = 0;
}

edge HasPose: Part --> Pose {
    has index: int = 0;
}

edge HasTag: ModelDoc --> Tag {}

edge HasBone: ModelDoc --> Bone {}

edge Jointed: Bone --> Bone {}

edge Holds: Bone --> Grip {}

edge GripOf: Grip --> Part {}

node Bone {
    has name: str,
        heads: list[Vec3] = [],
        tails: list[Vec3] = [],
        tint: int = 0xffc94d;
}

node Grip {
    has points: list[int] = [],
        weights: list[float] = [];
}

node Pose {
    has name: str = "",
        points: list[Vec3] = [];
}

node Part {
    has name: str = "part",
        corners: list[int] = [],
        uvs: list[float] = [],
        skins: list[str] = [],
        tints: list[int] = [],
        picked_points: list[int] = [],
        picked_faces: list[int] = [];
}

node Tag {
    has name: str,
        origins: list[Vec3] = [],
        axes: list[list[Vec3]] = [];
}

obj PartState {
    has corners: list[int] = [],
        uvs: list[float] = [],
        tints: list[int] = [],
        poses: list[list[Vec3]] = [],
        picked_points: list[int] = [],
        picked_faces: list[int] = [];
}

obj BoneState {
    has bone: Bone,
        heads: list[Vec3] = [],
        tails: list[Vec3] = [];
}

obj ModelStep {
    has label: str,
        part: Part,
        before: PartState,
        after: PartState,
        rest: list[ModelStep] = [],
        bones_before: list[BoneState] = [],
        bones_after: list[BoneState] = [];
}

walker Swing {
    has frame: int,
        pivot: Vec3 = Vec3(),
        axis: Vec3 = Vec3(z=1.0),
        degrees: float = 0.0,
        delta: Vec3 = Vec3(),
        turning: bool = True,
        first: bool = True,
        carried: list[Part] = [],
        shares: list[list[float]] = [];

    can start with Bone entry;

    can gather with Grip entry;
}

walker Reshape {
    has kind: str,
        faces: list[int] = [],
        picks: list[int] = [],
        vector: Vec3 = Vec3(),
        pivot: Vec3 = Vec3(),
        axis: int = 2,
        amount: float = 0.0,
        count: int = 0,
        bulk: bool = False,
        only: int = -1,
        guide: Mesh | None = None,
        corners: list[int] = [],
        uvs: list[float] = [],
        made_corners: list[int] = [],
        made_uvs: list[float] = [],
        touched: int = 0;

    can start with Part entry;

    can shape with Pose entry;
}

node ModelDoc {
    has name: str = "model",
        frame: int = 0,
        part_now: int = 0,
        dirty: bool = False,
        revision: int = 0,
        done: list[ModelStep] = [],
        undone: list[ModelStep] = [],
        limit: int = 24;

    def parts -> list[Part];

    def tags -> list[Tag];

    def poses(part: Part) -> list[Pose];
    def frames -> int;
    def part -> Part | None;
    def mesh(part: Part, frame: int = -1) -> Mesh;
    def add_part(name: str, mesh: Mesh, skins: list[str] = []) -> Part;
    def state(part: Part) -> PartState;

    def restore(part: Part, kept: PartState);
    def reshape(tool: Reshape, label: str) -> bool;
    def tint_points(picks: list[int], tint: int, label: str) -> bool;
    def reskin(uvs: list[float], label: str) -> bool;
    def undo -> str;

    def redo -> str;
    def pick_points(picks: list[int], add: bool = False) -> int;
    def pick_faces(faces: list[int], add: bool = False) -> int;
    def pick_facing(sight: Vec3, front: bool = True) -> int;
    def picked_middle -> Vec3;
    def bounds(frame: int = -1) -> list[Vec3];
    def faults -> list[str];
    def match_frames -> int;
    def copy_frame(frame: int, name: str = "") -> int;
    def drop_frame(frame: int) -> bool;
    def move_frame(frame: int, to: int) -> bool;

    def tag(name: str) -> Tag | None;
    def add_tag(name: str, at: Vec3) -> Tag | None;

    def drop_tag(name: str) -> bool;
    def move_tag(name: str, at: Vec3, every: bool = False) -> bool;
    def turn_tag(name: str, axis: int, degrees: float, every: bool = False) -> bool;

    def name_frame(frame: int, name: str) -> bool;

    def frame_name(frame: int) -> str;

    def bones -> list[Bone];

    def bone(name: str) -> Bone | None;
    def bone_parent(bone: Bone) -> Bone | None;
    def bone_children(bone: Bone) -> list[Bone];
    def add_bone(name: str, head: Vec3, tail: Vec3, parent: str = "") -> Bone | None;
    def continue_bone(parent: str, name: str, tail: Vec3) -> Bone | None;
    def drop_bone(name: str) -> bool;
    def set_bone_end(name: str, tail: bool, at: Vec3, every: bool = False) -> bool;
    def tint_bone(name: str, tint: int) -> bool;
    def grip(bone: Bone, part: Part, make: bool = False) -> Grip | None;
    def hold_points(name: str, points: list[int], weight: float = 1.0) -> int;
    def release_points(points: list[int], name: str = "") -> int;
    def hold_nearest -> int;
    def point_shares(point: int) -> list[tuple[str, float]];
    def point_tints(part: Part, plain: int = 0x9a9a9a) -> list[int];
    def rig_states -> list[BoneState];
    def swing_bone(name: str, axis: Vec3, degrees: float) -> bool;
    def shift_bone(name: str, delta: Vec3) -> bool;
    def spread_frames(first: int, last: int) -> bool;
    def keep_pose(label: str, parts_before: list[PartState], bones_before: list[BoneState]) -> bool;
    def rig_text -> str;
    def read_rig(text: str) -> int;
}
