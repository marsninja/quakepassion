def add_model(collision: CollisionMap, bsp: Bsp, model: int, offset: Vec3, volume: bool = False);
def add_patch_facets(collision: CollisionMap, bsp: Bsp, model: int, offset: Vec3, mask: int);

def build_brush_collision(bsp: Bsp, triggers: bool = False) -> CollisionMap;
def refresh_world_hulls(collision: CollisionMap, bsp: Bsp, changed: list[int]) -> bool;
