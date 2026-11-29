import math;

glob OPEN_HIGH: int = 6,
     TRIM_DEPTH: float = 6.0,
     TRIM_HIGH: float = 16.0,
     RAIL_HIGH: float = 32.0,
     RAIL_DEPTH: float = 8.0,
     PILASTER_WIDE: float = 24.0,
     PILASTER_DEEP: float = 12.0,
     GLOW_VALUE: int = 300,
     WAINSCOT_HIGH: float = 64.0;

glob DARK_FLOOR_SHINE: float = 90.0;

obj Lamp3 {
    has x: float,
        y: float,
        z: float,
        level: int = 200,
        color: str = "255 255 255";
}

obj Dressing {
    has brushes: list[list[Side]] = [],
        lamps: list[Lamp3] = [],
        lit: dict[int, int] = {};

    def add_lamp(space: Space, lamp: Lamp3);
}

def box_brush(
    low: Vec3, high: Vec3, materials: list[str], scale: float, glowing: list[int] = []
) -> list[Side];
def plain_box(low: Vec3, high: Vec3, material: str, scale: float) -> list[Side];
def direction_step(direction: int) -> list[int];
def wall_strip(
    direction: int, line: int, start: int, finish: int, low: float, high: float, depth: float
) -> list[Vec3];
def run_cell(direction: int, line: int, along: int) -> list[int];
def dress(mass: Massing, spaces: list[Space], dice: Stream) -> Dressing;
def dress_steps(mass: Massing, spaces: list[Space], dice: Stream, made: Dressing) -> Iterator[str];

def:priv owner_space(by_id: dict[int, Space], owner: int) -> Space | None;
def wall_stands(mass: Massing, x: int, y: int, z: int, down: bool) -> bool;
def tall_room(by_id: dict[int, Space], owner: int) -> bool;
def in_room(by_id: dict[int, Space], owner: int) -> bool;
def edge_trims(mass: Massing, by_id: dict[int, Space], made: Dressing);

def edge_trim_steps(mass: Massing, by_id: dict[int, Space], made: Dressing) -> Iterator[str];
def pilasters(mass: Massing, by_id: dict[int, Space], made: Dressing, dice: Stream);
def pilaster_box(
    direction: int, line: int, start: float, finish: float, low: float, high: float, depth: float
) -> list[Vec3];
def facing_side(direction: int) -> int;
def add_wall_lamp(
    made: Dressing,
    kit: Kit,
    direction: int,
    line: int,
    middle: float,
    height: float,
    depth: float,
    space: Space,
);
def lamp_strength(kit: Kit, space: Space) -> int;
def ceiling_lamps(mass: Massing, by_id: dict[int, Space], made: Dressing, dice: Stream);
def dark_rooms(mass: Massing, by_id: dict[int, Space], made: Dressing);
def window_bars(by_id: dict[int, Space], made: Dressing);
def kept_cell(space: Space, x: int, y: int, z: int) -> bool;
def court_lamps(by_id: dict[int, Space], made: Dressing);
def dark_floor_lamps(
    mass: Massing,
    spaces: list[Space],
    made: Dressing,
    sources: list[list[float]],
    wet: dict[int, int],
);
def clear_line(mass: Massing, lamp: list[float], x: float, y: float, z: float) -> bool;
def hanging_lamps(mass: Massing, by_id: dict[int, Space], made: Dressing);
def glowing_pits(by_id: dict[int, Space], made: Dressing);
def railings(mass: Massing, by_id: dict[int, Space], made: Dressing);

def railing_steps(mass: Massing, by_id: dict[int, Space], made: Dressing) -> Iterator[str];
