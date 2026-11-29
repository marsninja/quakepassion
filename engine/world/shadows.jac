import math;

glob SHADOW_DISTANCE: float = 128.0,
     SHADOW_RADIUS: float = 24.0,
     SHADOW_MARK: str = "markShadow";
def shadow_caster(collision: CollisionMap) -> CollisionMap;
def shadow_strength(fraction: float) -> float;

obj ShadowCut {
    has pos: Vec3,
        normal: Vec3,
        yaw: float,
        fragments: list[list[Vec3]];

    def matches(pos: Vec3, normal: Vec3, yaw: float) -> bool;
}

obj ShadowSight {
    has eye: Vec3,
        forward: Vec3,
        sine: float,
        cosine: float;
    def misses(centre: Vec3, radius: float) -> bool;
}

walker CastShadows {
    has collision: CollisionMap,
        blend: TickBlend = TickBlend(),
        sight: ShadowSight | None = None,
        kept: list[ShadowCut] = [],
        cuts: list[ShadowCut] = [],
        player: Player | None = None,
        player_height: float = 26.0,
        world: World | None = None,
        movers: list[int] = [],
        marks: list[ImpactMark] = [];

    can begin with World entry;

    can shade with Opponent entry;

    can rest with Corpse entry;
    def legs_yaw(visual: Visual, yaw: float) -> float;
    def cast(body: Entity, height: float, yaw: float);
}
