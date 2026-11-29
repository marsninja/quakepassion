def crooked -> Scene;

test "a map off the grid is counted, forced on to it, and what would fall flat is left" {
    scene = crooked();
    assert scene.off_grid(8.0) == 4 and scene.off_grid(1.0) == 2;
    assert scene.snap_selection(8.0) == 0 and scene.off_grid(8.0) == 4;
    assert scene.snap_selection(8.0, True) == 3;
    solids = scene.solids();
    box = solids[1].bounds();
    assert box is not None
        and box[0].x == 0.0
        and box[0].y == 8.0
        and box[1].x == 64.0
        and box[1].y == 64.0
        and box[1].z == 32.0;
    door_box = solids[3].bounds();
    assert door_box is not None and door_box[0].x == -104.0 and door_box[1].x == -88.0;
    start = scene.items()[2].origin();
    assert start is not None and start.x == -64.0 and start.y == -64.0 and start.z == 24.0;
    sliver = solids[2].bounds();
    assert sliver is not None and sliver[1].x == 82.0 and scene.off_grid(8.0) == 1;
    assert scene.undo() == "Snap to grid" and scene.off_grid(8.0) == 4;
    assert scene.snap_selection(1.0, True) == 2 and scene.off_grid(1.0) == 0;
}
