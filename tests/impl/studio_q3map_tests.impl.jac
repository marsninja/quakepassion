impl about(a: float, b: float, slack: float = 0.01) -> bool {
    return abs(a - b) < slack;
}

impl crate -> list[Side] {
    sides = box_sides(
        Vec3(x=-32.0, y=-64.0, z=0.0), Vec3(x=96.0, y=64.0, z=48.0), "base_wall/concrete"
    );
    made: list[Side] = [];
    for (index, side) in enumerate(sides) {
        lay = Mapping(
            s_axis=side.mapping.s_axis.scale(0.8).add(side.mapping.t_axis.scale(0.6)),
            t_axis=side.mapping.t_axis.scale(0.8).sub(side.mapping.s_axis.scale(0.6)),
            s_shift=13.0 + float(index),
            t_shift=-7.5,
            s_scale=0.5,
            t_scale=2.0,
        );
        made.append(
            Side(
                plane=side.plane,
                material=side.material,
                mapping=lay,
                contents=1 << 27 if index == 2 else 0,
                flags=8 if index == 2 else 0,
            ),
        );
    }
    return made;
}
