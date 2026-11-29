impl curve_triangles(level: Level, drawing: QuakeRenderer) -> int {
    total = 0;
    for view in drawing.views {
        if view.used != drawing.view_clock {
            continue;
        }
        for k in range(len(view.curves)) {
            face = level.bsp.faces[view.curves[k]];
            steps = drawing.curve_steps[view.curves[k]];
            allowed = steps[view.levels[k] - 1] if view.levels[k] > 0 else 0.0;
            total += (len(grid_lines(face.width_errors, allowed)) - 1)
                * (len(grid_lines(face.height_errors, allowed)) - 1)
                * 2;
        }
    }
    return total;
}
