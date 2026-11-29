impl row_aas -> Aas {
    areas: list[AasArea] = [AasArea(center=Vec3(), mins=Vec3(), maxs=Vec3())];
    reaches: list[AasReach] = [];
    for i in range(1, 9) {
        center = Vec3(x=float(i) * 64.0);
        links: list[AasReach] = [];
        if i > 1 {
            links.append(
                AasReach(
                    area=i - 1,
                    start=center,
                    finish=Vec3(x=float(i - 1) * 64.0),
                    kind=TRAVEL_WALK,
                    time=20,
                ),
            );
        }
        if i < 8 {
            links.append(
                AasReach(
                    area=i + 1,
                    start=center,
                    finish=Vec3(x=float(i + 1) * 64.0),
                    kind=TRAVEL_WALK,
                    time=20,
                ),
            );
        }
        if i == 1 {
            links.append(
                AasReach(area=5, start=center, finish=Vec3(x=320.0), kind=TRAVEL_JUMP, time=10)
            );
        }
        areas.append(
            AasArea(
                center=center,
                mins=center.sub(Vec3(x=32.0, y=32.0, z=32.0)),
                maxs=center.add(Vec3(x=32.0, y=32.0, z=32.0)),
                first_reach=len(reaches),
                reach_count=len(links),
            ),
        );
        reaches.extend(links);
    }
    return Aas(areas=areas, reaches=reaches);
}
