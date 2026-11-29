import math;

glob SKY_SIDES: list[str] = ["rt", "lf", "bk", "ft", "up", "dn"],
     SKY_AXES: list[list[int]] = [
         [3, -1, 2],
         [-3, 1, 2],
         [1, 3, 2],
         [-1, -3, 2],
         [-2, -1, 3],
         [2, -1, -3],
     ];
def side_direction(side: int, u: float, v: float) -> tuple[float, float, float];
def side_of(name: str) -> int;

glob SKY_MOODS: list[str] = [
    "4b2b1b,0b0713,c39b7b,7b4b33",
    "3b4b5b,07131f,bbc7d3,6b7b8b",
    "5b1b0b,130303,d38b4b,8b3b1b",
    "1b2b1b,030b07,8bab7b,3b5b3b",
    "2b1b3b,07030f,9b7bbb,4b2b5b",
    "6b6b73,1f2b3b,e3e3eb,9b9ba3",
];
def sky_side(stem: str, side: int, size: int) -> Picture;
