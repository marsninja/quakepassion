def terraced -> list[float];

test "a place on a terrain is the corner nearest it and the cell it is in" {
    origin = Vec3(x=-128.0, y=-96.0, z=0.0);
    assert corner_near(origin, 4, 3, 64.0, -128.0, -96.0) == [0, 0]
        and corner_near(origin, 4, 3, 64.0, -30.0, 40.0) == [2, 2];
    assert corner_near(origin, 4, 3, 64.0, 900.0, -900.0) == [4, 0];
    assert cell_at(origin, 4, 3, 64.0, -100.0, -90.0) == [0, 0]
        and cell_at(origin, 4, 3, 64.0, 100.0, 90.0) == [3, 2];
    assert cell_at(origin, 4, 3, 64.0, 128.0, 0.0) == [-1, -1]
        and cell_at(origin, 4, 3, 64.0, 0.0, -97.0) == [-1, -1];
}

test "corners go together when they are joined along the grid within a variance of height" {
    heights = terraced();
    low = kin_corners(heights, 4, 3, 0, 0);
    assert len(low) == 12 and low[0] == 0;
    assert len(kin_corners(heights, 4, 3, 3, 0)) == 7
        and len(kin_corners(heights, 4, 3, 3, 0, 8.0)) == 8;
    assert kin_corners(heights, 4, 3, 4, 1) == [1 * 5 + 4];
    assert len(kin_corners(heights, 4, 3, 0, 0, 40.0)) == 20;
    assert kin_corners(heights, 4, 3, 9, 0) == [] and kin_corners([0.0, 1.0], 4, 3, 0, 0) == [];
    lifted = corners_lifted(heights, low, 16.0);
    assert lifted[0] == 16.0 and lifted[3] == 32.0 and heights[0] == 0.0;
    assert corners_lifted(heights, low, -50.0)[0] == 0.0;
}

test "cells go together by the mean height of their corners, and have corners and a border" {
    heights = terraced();
    assert cell_level(heights, 4, 0, 0) == 0.0
        and cell_level(heights, 4, 2, 0) == 16.0
        and cell_level(heights, 4, 3, 2) == 32.0;
    flat = kin_cells(heights, 4, 3, 0, 0);
    assert len(flat) == 6 and flat[0] == 0 and 2 not in flat;
    assert len(kin_cells(heights, 4, 3, 0, 0, 16.0)) == 9;
    assert kin_cells(heights, 4, 3, 4, 0) == [];
    assert len(cells_corners(4, 3, flat)) == 12 and cells_corners(4, 3, [99]) == [];
    one = cells_corners(4, 3, [0]);
    assert one == [0, 1, 5, 6];
    origin = Vec3(x=-128.0, y=-96.0, z=0.0);
    border = cells_outline(heights, 4, 3, flat, origin, 64.0, 16.0);
    assert len(border) == 10;
    for line in border {
        assert line[0].z == 17.0 and line[1].z == 17.0;
    }
    square = cells_outline(heights, 4, 3, [1 * 4 + 3], origin, 64.0, 16.0);
    assert len(square) == 4;
    tallest = 0.0;
    for line in square {
        tallest = max(tallest, max(line[0].z, line[1].z));
    }
    assert tallest == 16.0 + 40.0 + 1.0;
    assert cells_outline(heights, 4, 3, [], origin, 64.0) == []
        and cells_outline([0.0], 4, 3, [0], origin, 64.0) == [];
}

def ground -> Scene;
def land_of(scene: Scene) -> Item;

def reach(scene: Scene, item: Item) -> list[float];
def spans(scene: Scene, item: Item, low: float, high: float) -> bool;

test "a corner of a terrain is moved with the corners that go with it" {
    scene = ground();
    land = land_of(scene);
    assert scene.touch_terrain(land, 200.0, 0.0, 8.0) == 7;
    now = heights_from(land.fields["_heights"], 4, 3);
    assert now is not None and now[3] == 40.0 and now[1 * 5 + 4] == 40.0 and now[0] == 0.0;
    assert scene.touch_terrain(land, 200.0, 0.0, -8.0) == 8;
    assert scene.undo() == "Touch up" and scene.undo() == "Touch up";
    back = heights_from(land.fields["_heights"], 4, 3);
    assert back is not None and back[3] == 32.0 and back[1 * 5 + 4] == 40.0;
    assert scene.touch_terrain(land, 0.0, 0.0, 4.0, 40.0) == 20;
    assert scene.touch_terrain(land, 0.0, 0.0, 0.0) == 0;
}

test "cells of a terrain are lifted, and its top and its bottom moved apart" {
    scene = ground();
    land = land_of(scene);
    assert spans(scene, land, 0.0, 16.0 + 40.0);
    assert scene.lift_cells(land, [0], 8.0) and not scene.lift_cells(land, [], 8.0);
    now = heights_from(land.fields["_heights"], 4, 3);
    assert now is not None
        and now[0] == 8.0
        and now[1] == 8.0
        and now[5] == 8.0
        and now[6] == 8.0
        and now[2] == 0.0;
    assert scene.undo() == "Lift cells";
    assert scene.move_terrain(land, "top", 16.0) and spans(scene, land, 0.0, 16.0 + 56.0);
    assert scene.undo() == "Move top";
    assert scene.move_terrain(land, "bottom", -16.0);
    assert spans(scene, land, -16.0, 56.0) and land.fields["_terrain"] == "4 3 64 32";
    kept = heights_from(land.fields["_heights"], 4, 3);
    assert kept is not None and kept[3] == 32.0;
    assert scene.touch_terrain(land, 0.0, 0.0, 8.0) == 12
        and abs(reach(scene, land)[0] + 16.0) < 0.01;
    scene.undo();
    assert scene.undo() == "Move bottom"
        and spans(scene, land, 0.0, 56.0)
        and land.fields["_terrain"] == "4 3 64 16";
    assert not scene.move_terrain(land, "bottom", 16.0)
        and not scene.move_terrain(land, "side", 8.0);
}
