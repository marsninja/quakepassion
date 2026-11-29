import struct;

glob TRAVEL_INVALID: int = 1,
     TRAVEL_WALK: int = 2,
     TRAVEL_CROUCH: int = 3,
     TRAVEL_BARRIERJUMP: int = 4,
     TRAVEL_JUMP: int = 5,
     TRAVEL_LADDER: int = 6,
     TRAVEL_WALKOFFLEDGE: int = 7,
     TRAVEL_SWIM: int = 8,
     TRAVEL_WATERJUMP: int = 9,
     TRAVEL_TELEPORT: int = 10,
     TRAVEL_ELEVATOR: int = 11,
     TRAVEL_ROCKETJUMP: int = 12,
     TRAVEL_BFGJUMP: int = 13,
     TRAVEL_GRAPPLEHOOK: int = 14,
     TRAVEL_DOUBLEJUMP: int = 15,
     TRAVEL_RAMPJUMP: int = 16,
     TRAVEL_STRAFEJUMP: int = 17,
     TRAVEL_JUMPPAD: int = 18,
     TRAVEL_FUNCBOB: int = 19;

glob TFL_INVALID: int = 1,
     TFL_WALK: int = 2,
     TFL_CROUCH: int = 4,
     TFL_BARRIERJUMP: int = 8,
     TFL_JUMP: int = 16,
     TFL_LADDER: int = 32,
     TFL_WALKOFFLEDGE: int = 128,
     TFL_SWIM: int = 256,
     TFL_WATERJUMP: int = 512,
     TFL_TELEPORT: int = 1024,
     TFL_ELEVATOR: int = 2048,
     TFL_ROCKETJUMP: int = 4096,
     TFL_BFGJUMP: int = 8192,
     TFL_GRAPPLEHOOK: int = 16384,
     TFL_DOUBLEJUMP: int = 32768,
     TFL_RAMPJUMP: int = 65536,
     TFL_STRAFEJUMP: int = 131072,
     TFL_JUMPPAD: int = 262144,
     TFL_AIR: int = 524288,
     TFL_WATER: int = 1048576,
     TFL_SLIME: int = 2097152,
     TFL_LAVA: int = 4194304,
     TFL_DONOTENTER: int = 8388608,
     TFL_FUNCBOB: int = 16777216;

glob TFL_DEFAULT: int = TFL_WALK
    | TFL_CROUCH
    | TFL_BARRIERJUMP
    | TFL_JUMP
    | TFL_LADDER
    | TFL_WALKOFFLEDGE
    | TFL_SWIM
    | TFL_WATERJUMP
    | TFL_TELEPORT
    | TFL_ELEVATOR
    | TFL_AIR
    | TFL_WATER
    | TFL_JUMPPAD
    | TFL_FUNCBOB;

glob AREACONTENTS_WATER: int = 1,
     AREACONTENTS_LAVA: int = 2,
     AREACONTENTS_SLIME: int = 4,
     AREACONTENTS_DONOTENTER: int = 256,
     AREACONTENTS_MOVER: int = 1024,
     AREACONTENTS_MODELNUMSHIFT: int = 24,
     AREACONTENTS_MAXMODELNUM: int = 255;

glob PRESENCE_NORMAL: int = 2,
     PRESENCE_CROUCH: int = 4;

glob AREA_GROUNDED: int = 1,
     AREA_LADDER: int = 2,
     AREA_LIQUID: int = 4,
     AREA_DISABLED: int = 8;
def travel_flag_for_type(kind: int) -> int;
def area_contents_travel_flags(contents: int) -> int;
def area_mover_model(contents: int) -> int;

obj AasArea {
    has center: Vec3,
        mins: Vec3,
        maxs: Vec3,
        flags: int = 0,
        contents: int = 0,
        presence: int = 6,
        first_reach: int = 0,
        reach_count: int = 0;
}

obj AasReach {
    has area: int,
        start: Vec3,
        finish: Vec3,
        kind: int,
        time: int,
        face_num: int = 0,
        edge_num: int = 0;
}

obj Aas {
    has checksum: int = 0,
        normals: list[Vec3] = [],
        dists: list[float] = [],
        node_planes: list[int] = [],
        front: list[int] = [],
        back: list[int] = [],
        areas: list[AasArea] = [],
        reaches: list[AasReach] = [];
    def area_at(point: Vec3) -> int;
    def trace_areas(start: Vec3, finish: Vec3, limit: int = 10) -> list[tuple[int, Vec3]];
    def box_areas(mins: Vec3, maxs: Vec3, limit: int = 64) -> list[int];
}

def header_i32(data: bytes, p: int, hidden: bool = True) -> int;

def lump(data: bytes, index: int, hidden: bool = True) -> tuple[int, int];

def parse_aas(data: bytes) -> Aas;
def aas_bytes(aas: Aas) -> bytes;
