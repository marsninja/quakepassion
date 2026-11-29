def standing -> Placement;
def placed_points(model: AnimatedModel, frame: int, place: Placement) -> list[list[Vec3]];
def clip_frames(clip: AnimationClip) -> list[int];
def rule_frames(rule: ViewWeaponRule, count: int) -> list[int];
def:priv begun(parts: list[tuple[str, AnimatedModel]]) -> AnimatedModel;
def body_model(
    lower: AnimatedModel,
    upper: AnimatedModel,
    head: AnimatedModel | None,
    weapon: AnimatedModel | None,
    legs: list[int],
    torso: list[int],
) -> AnimatedModel;
def held_model(
    gun: AnimatedModel,
    hand: AnimatedModel | None,
    frames: list[int],
    barrel: AnimatedModel | None = None,
) -> AnimatedModel;
