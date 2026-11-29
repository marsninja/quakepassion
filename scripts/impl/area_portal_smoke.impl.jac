impl drawn(level: Level, world: World, eye: Vec3) -> tuple[int, int] {
    limit = level.bsp.models[0].face_count;
    faces = len([face for face in level.visible(world, eye, True) if face < limit]);
    return (faces, len((world spawn GatherModels()).draws));
}

impl set_doors(world: World, doors: list[Door], open: bool) {
    for door in doors {
        door.state = "open" if open else "closed";
    }
    world spawn AreaPortalTick();
}

impl set_portals(world: World, portals: list[AreaPortal], doors: list[Door], open: bool) {
    for portal in portals {
        portal.toggled = open;
    }
    set_doors(world, doors, open);
}
