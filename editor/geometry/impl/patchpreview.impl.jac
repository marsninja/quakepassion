impl lattice_edges(rows: list[list[Vec3]]) -> list[list[Vec3]] {
    edges: list[list[Vec3]] = [];
    for (row_index, row) in enumerate(rows) {
        for (index, point) in enumerate(row) {
            if index + 1 < len(row) {
                edges.append([point, row[index + 1]]);
            }
            if row_index + 1 < len(rows) and index < len(rows[row_index + 1]) {
                edges.append([point, rows[row_index + 1][index]]);
            }
        }
    }
    return edges;
}

impl patch_takes(width: int, height: int, points: list[Vec3]) -> bool {
    return width >= 3
        and height >= 3
        and width % 2 == 1
        and height % 2 == 1
        and len(points) == width * height
        and width <= 129
        and height <= 129;
}

impl render_rows(
    width: int, height: int, points: list[Vec3], subdivisions: float = CURVE_SUBDIVISIONS
) -> list[list[Vec3]] {
    if not patch_takes(width, height, points) {
        return [];
    }
    grid = subdivide_patch(
        width, height, [Vertex(pos=point) for point in points], max(1.0, subdivisions)
    );
    return [[vertex.pos for vertex in row] for row in grid.rows];
}

impl collide_rows(width: int, height: int, points: list[Vec3]) -> list[list[Vec3]] {
    if not patch_takes(width, height, points) {
        return [];
    }
    grid = PatchGrid();
    for i in range(width) {
        grid.points.append([points[j * width + i] for j in range(height)]);
    }
    grid.set_wrap_width();
    grid.subdivide_columns();
    grid.remove_degenerate_columns();
    grid.transpose();
    grid.set_wrap_width();
    grid.subdivide_columns();
    grid.remove_degenerate_columns();
    return [list(column) for column in grid.points];
}
