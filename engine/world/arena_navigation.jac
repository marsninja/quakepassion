import math;

def contact_bounds(start: Vec3, finish: Vec3, bounds: AABB) -> bool;

glob ARENA_ITEM_KINDS: list[str] = [
    "health",
    "armor",
    "powerup",
    "holdable_medkit",
    "holdable_teleporter",
    "weapon_shotgun",
    "weapon_grenadelauncher",
    "weapon_rocketlauncher",
    "weapon_lightning",
    "weapon_railgun",
    "weapon_plasmagun",
    "weapon_bfg",
    "weapon_machinegun",
    "bullets",
    "shells",
    "grenades",
    "rockets",
    "lightning",
    "slugs",
    "cells",
    "bfg",
];

obj ArenaContactIndex {
    has world: World | None = None,
        pickups: list[Pickup] = [],
        portals: list[Traversal] = [],
        items: dict[str, list[Pickup]] = {},
        travels: dict[str, list[Traversal]] = {},
        serial: int = -1;

    def cells(lo: Vec3, hi: Vec3) -> list[str];
    def prepare(world: World);
    def swept_cells(start: Vec3, finish: Vec3) -> list[str];
    def near_items(start: Vec3, finish: Vec3) -> list[Pickup];
    def near_portals(start: Vec3, finish: Vec3) -> list[Traversal];
}

def prepare_arena_links(world: World, collision: CollisionMap);

walker ArenaNavigationTick {
    has collision: CollisionMap,
        dt: float,
        contacts: bool = False,
        index: ArenaContactIndex = ArenaContactIndex(),
        world: World | None = None,
        pickups: list[Pickup] = [],
        traversals: list[Traversal] = [],
        mesh: NavMesh | None = None,
        bystander: Player | None = None,
        bystander_height: float = 22.0;

    can begin with World entry;

    can navigate with Opponent entry;
}
