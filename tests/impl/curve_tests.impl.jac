impl quarter_pipe(radius: float) -> list[Vertex] {
    controls: list[Vertex] = [];
    for row in range(3) {
        for corner in [Vec3(x=radius), Vec3(x=radius, y=radius), Vec3(y=radius)] {
            controls.append(
                Vertex(
                    pos=corner.add(Vec3(z=float(row) * 32.0)),
                    s=float(len(controls) % 3) / 2.0,
                    t=float(row) / 2.0,
                    colors=[200.0, 100.0, 50.0, 255.0],
                ),
            );
        }
    }
    return controls;
}

impl plain_grid(points: list[Vec3], width: int) -> CurveGrid {
    rows: list[list[Vertex]] = [];
    for start in range(0, len(points), width) {
        rows.append([
            Vertex(pos=p, colors=[0.0, 0.0, 0.0, 0.0])
            for p in points[start:start + width]
        ]);
    }
    return CurveGrid(
        width=width,
        height=len(rows),
        rows=rows,
        width_errors=[0.0] * width,
        height_errors=[0.0] * len(rows),
    );
}

impl neighbours -> list[CurveGrid] {
    fine = plain_grid(
        [
            Vec3(),
            Vec3(x=32.0, z=3.0),
            Vec3(x=64.0),
            Vec3(y=64.0),
            Vec3(x=32.0, y=64.0),
            Vec3(x=64.0, y=64.0),
        ],
        3,
    );
    coarse = plain_grid([Vec3(y=-64.0), Vec3(x=64.0, y=-64.0), Vec3(), Vec3(x=64.0)], 2);
    return [fine, coarse];
}
