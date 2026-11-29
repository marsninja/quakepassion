import math;
def copy_graph(atlas: LevelGraph) -> LevelGraph;
def turned(point: Vec3, mirror: bool, turns: int) -> Vec3;
def turned_box(box: AABB, mirror: bool, turns: int) -> AABB;
def turned_yaw(yaw: float, mirror: bool, turns: int) -> float;
def turn_graph(atlas: LevelGraph, mirror: bool, turns: int);
def move_tokens(atlas: LevelGraph, dice: Stream, most: int = 3) -> int;
def transform_essence(
    atlas: LevelGraph, dice: Stream, turn: bool = True, move: bool = True
) -> LevelGraph;
