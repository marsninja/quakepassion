import math;

def:priv settled(value: float) -> float;

def:priv settled_vector(vector: Vec3) -> Vec3;
def:priv unit(axis: int) -> Vec3;
def along_axis(vector: Vec3, axis: int) -> float;

obj Linear {
    has x: Vec3 = Vec3(x=1.0),
        y: Vec3 = Vec3(y=1.0),
        z: Vec3 = Vec3(z=1.0);
    def carry(vector: Vec3) -> Vec3;
    def volume -> float;
    def followed(later: Linear) -> Linear;
    def slopes -> Linear | None;
    def back -> Linear | None;
    def idle -> bool;
}

def linear_turn(first: int, second: int, degrees: float) -> Linear;
def linear_size(factors: Vec3) -> Linear;
def linear_shear(along: int, across: int, amount: float) -> Linear;
def linear_text(change: Linear) -> str;
def linear_from(words: list[str]) -> Linear | None;
def point_remapped(point: Vec3, pivot: Vec3, change: Linear) -> Vec3;
def side_remapped(side: Side, pivot: Vec3, change: Linear) -> Side | None;
def sides_remapped(sides: list[Side], pivot: Vec3, change: Linear) -> list[Side];

obj BoxDrag {
    has change: Linear = Linear(),
        pivot: Vec3 = Vec3(),
        move: Vec3 = Vec3(),
        label: str = "Move";

    def idle -> bool;
}

def box_part(low: Vec3, high: Vec3, across: int, up: int, part: int) -> Vec3;
def:priv sound_factor(wanted: float) -> float;
def box_drag(
    low: Vec3,
    high: Vec3,
    across: int,
    up: int,
    part: int,
    toward: Vec3,
    how: str = "",
    turn_step: float = 0.0,
) -> BoxDrag;
