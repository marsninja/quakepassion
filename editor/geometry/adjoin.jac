def:priv shared_run(a0: Vec3, a1: Vec3, b0: Vec3, b1: Vec3, slack: float) -> float;
def:priv inside_outline(point: Vec3, outline: list[Vec3], slack: float) -> bool;
def outlines_adjoin(first: list[Vec3], second: list[Vec3], slack: float = 0.05) -> bool;
def faces_beside(outlines: list[list[Vec3]], side: int, slack: float = 0.05) -> list[int];
def sides_used(outlines: list[list[Vec3]]) -> list[int];
