impl floor_aas -> Aas {
    ground = AasArea(
        center=Vec3(z=25.0),
        mins=Vec3(x=-64.0, y=-64.0, z=24.0),
        maxs=Vec3(x=64.0, y=64.0, z=26.0),
        flags=AREA_GROUNDED,
        first_reach=0,
        reach_count=1,
    );
    air = AasArea(
        center=Vec3(z=60.0), mins=Vec3(x=-64.0, y=-64.0, z=26.0), maxs=Vec3(x=64.0, y=64.0, z=96.0)
    );
    return Aas(
        normals=[Vec3(z=1.0), Vec3(z=1.0)],
        dists=[24.0, 26.0],
        node_planes=[0, 0, 1],
        front=[0, 2, -2],
        back=[0, 0, -1],
        areas=[AasArea(center=Vec3(), mins=Vec3(), maxs=Vec3()), ground, air],
        reaches=[AasReach(area=1, start=Vec3(), finish=Vec3(), kind=2, time=0)],
    );
}
