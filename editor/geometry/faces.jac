def brush_bounded(sides: list[Side]) -> bool;
def sides_dropped(sides: list[Side], gone: list[int]) -> list[Side];
def side_flipped(sides: list[Side], index: int) -> list[Side];
def outline_width(outline: list[Vec3]) -> float;

def:priv outline_middle(outline: list[Vec3]) -> Vec3;
def cone_on(outline: list[Vec3], face: Side, height: float) -> list[Side];
def prism_on(outline: list[Vec3], face: Side, depth: float) -> list[Side];
def walls_on(outline: list[Vec3], face: Side, depth: float, thickness: float) -> list[list[Side]];
