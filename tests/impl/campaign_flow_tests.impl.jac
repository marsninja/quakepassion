impl flow_box(center: Vec3 = Vec3()) -> CollisionMap {
    volume = CollisionMap();
    volume.add_brush(
        [Vec3(x=1.0), Vec3(x=-1.0), Vec3(y=1.0), Vec3(y=-1.0), Vec3(z=1.0), Vec3(z=-1.0)],
        [8.0, 8.0, 8.0, 8.0, 8.0, 8.0],
        Vec3(),
        Vec3(),
        center,
    );
    volume.reindex();
    return volume;
}

impl signal_of(world: World, index: int) -> Signal {
    for signal in [world ->:HasSignal:->][?:Signal] {
        if index in signal.entities {
            return signal;
        }
    }
    raise ValueError("no signal for entity " + str(index));
}
