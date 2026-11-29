def about(a: float, b: float, slack: float = 0.001) -> bool;

def near(a: Vec3, b: Vec3, slack: float = 0.001) -> bool;

test "a change is what it makes of the axes: turns, sizes and shears, one after another, and undone" {
    quarter = linear_turn(0, 1, 90.0);
    assert near(quarter.carry(Vec3(x=1.0)), Vec3(y=1.0))
        and near(quarter.carry(Vec3(y=1.0)), Vec3(x=-1.0));
    assert near(quarter.carry(Vec3(z=5.0)), Vec3(z=5.0)) and about(quarter.volume(), 1.0);
    assert near(linear_turn(0, 2, 90.0).carry(Vec3(x=2.0, y=3.0)), Vec3(y=3.0, z=2.0));
    sized = linear_size(Vec3(x=2.0, y=-1.0, z=0.5));
    assert near(sized.carry(Vec3(x=1.0, y=1.0, z=4.0)), Vec3(x=2.0, y=-1.0, z=2.0))
        and about(sized.volume(), -1.0);
    lean = linear_shear(0, 2, 0.5);
    assert near(lean.carry(Vec3(x=1.0, y=2.0, z=8.0)), Vec3(x=5.0, y=2.0, z=8.0))
        and about(lean.volume(), 1.0);
    assert linear_shear(1, 1, 3.0).idle() and Linear().idle() and not lean.idle();
    both = sized.followed(quarter);
    assert near(both.carry(Vec3(x=1.0)), Vec3(y=2.0))
        and near(both.carry(Vec3(y=1.0)), Vec3(x=1.0));
    undo = both.back();
    assert undo is not None and both.followed(undo).idle() and undo.followed(both).idle();
    back = lean.back();
    assert back is not None
        and near(back.carry(Vec3(x=5.0, y=2.0, z=8.0)), Vec3(x=1.0, y=2.0, z=8.0));
    flat = Linear(z=Vec3(x=1.0));
    assert flat.back() is None and flat.slopes() is None and about(flat.volume(), 0.0);
    assert linear_text(lean) == "1 0 0 0 1 0 0.5 0 1"
        and linear_text(quarter) == "0 1 0 -1 0 0 0 0 1";
    read = linear_from(linear_text(lean).split());
    assert read is not None and near(read.z, Vec3(x=0.5, z=1.0));
    assert linear_from(["1", "0"]) is None and linear_from("1 0 0 0 one 0 0 0 1".split()) is None;
}

test "a box sheared keeps its volume and leans, its material going with it" {
    sides = box_sides(Vec3(), Vec3(x=64.0, y=32.0, z=64.0), "tile");
    lean = linear_shear(0, 2, 0.5);
    leant = sides_remapped(sides, Vec3(), lean);
    assert len(leant) == 6 and about(brush_volume(leant), 64.0 * 32.0 * 64.0, 0.5);
    bounds = windings_bounds(brush_windings(leant));
    assert bounds is not None
        and near(bounds[0], Vec3())
        and near(bounds[1], Vec3(x=96.0, y=32.0, z=64.0));
    assert brush_holds(leant, Vec3(x=40.0, y=16.0, z=60.0))
        and not brush_holds(leant, Vec3(x=4.0, y=16.0, z=60.0));
    assert brush_holds(leant, Vec3(x=4.0, y=16.0, z=4.0))
        and not brush_holds(leant, Vec3(x=90.0, y=16.0, z=4.0));
    for (index, side) in enumerate(sides) {
        for corner in brush_windings(sides)[index] {
            before = mapping_place(side.mapping, corner);
            after = mapping_place(leant[index].mapping, point_remapped(corner, Vec3(), lean));
            assert about(before[0], after[0], 0.01) and about(before[1], after[1], 0.01);
        }
    }
    high = sides_remapped(sides, Vec3(z=64.0), lean);
    raised = windings_bounds(brush_windings(high));
    assert raised is not None
        and near(raised[0], Vec3(x=-32.0))
        and near(raised[1], Vec3(x=64.0, y=32.0, z=64.0));
    assert sides_remapped(sides, Vec3(), Linear(z=Vec3(x=1.0))) == [];
}

test "a turn and a stretch through a change are what the turn and the stretch already made" {
    sides = box_sides(Vec3(x=16.0, y=-8.0, z=0.0), Vec3(x=80.0, y=24.0, z=48.0), "tile");
    pivot = Vec3(x=32.0, y=8.0, z=16.0);
    turned = sides_remapped(sides, pivot, linear_turn(0, 1, 90.0));
    stretched = sides_remapped(sides, pivot, linear_size(Vec3(x=2.0, y=0.5, z=1.0)));
    for (index, side) in enumerate(sides) {
        spun = side_spun(side, pivot, 2, 1.5707963267948966);
        assert near(turned[index].plane.normal, spun.plane.normal)
            and about(turned[index].plane.dist, spun.plane.dist);
        wide = side_stretched(side, pivot, Vec3(x=2.0, y=0.5, z=1.0));
        assert near(stretched[index].plane.normal, wide.plane.normal)
            and about(stretched[index].plane.dist, wide.plane.dist);
        for probe in [pivot, Vec3(x=100.0, y=50.0, z=-20.0)] {
            ours = mapping_place(stretched[index].mapping, probe);
            theirs = mapping_place(wide.mapping, probe);
            assert about(ours[0], theirs[0], 0.01) and about(ours[1], theirs[1], 0.01);
            ours = mapping_place(turned[index].mapping, probe);
            theirs = mapping_place(spun.mapping, probe);
            assert about(ours[0], theirs[0], 0.01) and about(ours[1], theirs[1], 0.01);
        }
    }
    mirrored = sides_remapped(sides, pivot, linear_size(Vec3(x=-1.0, y=1.0, z=1.0)));
    assert about(brush_volume(mirrored), 64.0 * 32.0 * 48.0, 0.5);
    bounds = windings_bounds(brush_windings(mirrored));
    assert bounds is not None
        and near(bounds[0], Vec3(x=-16.0, y=-8.0, z=0.0))
        and near(bounds[1], Vec3(x=48.0, y=24.0, z=48.0));
}

test "a box handle's parts lie on the box as it is seen, and a drag of each asks one thing" {
    low = Vec3(x=0.0, y=0.0, z=0.0);
    high = Vec3(x=64.0, y=32.0, z=16.0);
    assert near(box_part(low, high, 0, 1, 4), Vec3(x=32.0, y=16.0, z=8.0));
    assert near(box_part(low, high, 0, 1, 0), Vec3(x=0.0, y=0.0, z=8.0))
        and near(box_part(low, high, 0, 1, 8), Vec3(x=64.0, y=32.0, z=8.0));
    assert near(box_part(low, high, 0, 1, 5), Vec3(x=64.0, y=16.0, z=8.0))
        and near(box_part(low, high, 0, 1, 7), Vec3(x=32.0, y=32.0, z=8.0));
    assert near(box_part(low, high, 0, 2, 2), Vec3(x=64.0, y=16.0, z=0.0));
    moved = box_drag(low, high, 0, 1, 4, Vec3(x=48.0, y=0.0, z=99.0));
    assert moved.label == "Move"
        and near(moved.move, Vec3(x=16.0, y=-16.0))
        and moved.change.idle()
        and not moved.idle();
    assert box_drag(low, high, 0, 1, 4, Vec3(x=32.0, y=16.0, z=8.0)).idle();
    slid = box_drag(low, high, 0, 1, 5, Vec3(x=64.0, y=32.0, z=8.0));
    assert slid.label == "Shear" and near(slid.pivot, Vec3(x=0.0, y=16.0, z=8.0));
    assert near(point_remapped(Vec3(x=64.0, y=0.0), slid.pivot, slid.change), Vec3(x=64.0, y=16.0));
    assert near(point_remapped(Vec3(x=0.0, y=32.0), slid.pivot, slid.change), Vec3(x=0.0, y=32.0));
    wider = box_drag(low, high, 0, 1, 5, Vec3(x=96.0, y=18.0, z=8.0));
    assert wider.label == "Stretch"
        and near(
            point_remapped(Vec3(x=64.0, y=32.0, z=16.0), wider.pivot, wider.change),
            Vec3(x=96.0, y=32.0, z=16.0),
        );
    assert near(point_remapped(low, wider.pivot, wider.change), low);
    assert box_drag(low, high, 0, 1, 5, Vec3(x=96.0, y=18.0, z=8.0), "shear").label == "Shear";
    assert box_drag(low, high, 0, 1, 5, Vec3(x=64.0, y=32.0, z=8.0), "size").idle();
    top = box_drag(low, high, 0, 1, 7, Vec3(x=48.0, y=32.0, z=8.0));
    assert top.label == "Shear"
        and near(point_remapped(Vec3(x=0.0, y=32.0), top.pivot, top.change), Vec3(x=16.0, y=32.0));
    corner = box_part(low, high, 0, 1, 8);
    round = box_drag(low, high, 0, 1, 8, Vec3(x=16.0, y=48.0, z=8.0));
    assert round.label == "Turn"
        and near(point_remapped(corner, round.pivot, round.change), Vec3(x=16.0, y=48.0, z=8.0));
    grown = box_drag(low, high, 0, 1, 8, Vec3(x=96.0, y=48.0, z=8.0));
    assert grown.label == "Stretch"
        and near(point_remapped(corner, grown.pivot, grown.change), Vec3(x=96.0, y=48.0, z=8.0));
    assert near(
        point_remapped(Vec3(x=32.0, y=16.0, z=16.0), grown.pivot, grown.change),
        Vec3(x=32.0, y=16.0, z=24.0),
    );
    stepped = box_drag(low, high, 0, 1, 8, Vec3(x=10.0, y=80.0, z=8.0), "turn", 45.0);
    assert stepped.label == "Turn" and about(stepped.change.volume(), 1.0);
    assert near(point_remapped(corner, stepped.pivot, stepped.change), Vec3(x=16.0, y=48.0, z=8.0));
    sized = box_drag(low, high, 0, 1, 8, Vec3(x=128.0, y=16.0, z=8.0), "size");
    assert sized.label == "Stretch"
        and near(point_remapped(corner, sized.pivot, sized.change), Vec3(x=128.0, y=16.0, z=8.0));
    assert near(point_remapped(low, sized.pivot, sized.change), low);
    assert box_drag(low, Vec3(x=64.0, y=0.0, z=16.0), 0, 1, 8, Vec3(x=128.0, y=16.0)).idle();
}

def room -> Scene;

test "a selection sheared leans as one: its brushes, its entities and the way they face" {
    scene = room();
    wall = scene.solids()[1];
    start = scene.items()[1];
    scene.select_solid(wall);
    scene.select(start, True);
    assert scene.remap_selection(linear_shear(0, 1, 0.5), Vec3());
    box = wall.bounds();
    assert box is not None and near(box[0], Vec3()) and near(box[1], Vec3(x=96.0, y=64.0, z=64.0));
    assert about(brush_volume(wall.sides), 64.0 * 64.0 * 64.0, 0.5);
    at = start.origin();
    assert at is not None and near(at, Vec3(x=0.0, y=-64.0, z=24.0));
    assert about(float(start.fields["angle"]), 63.435, 0.01);
    assert scene.undo() == "Shear";
    back = wall.bounds();
    assert back is not None
        and near(back[1], Vec3(x=64.0, y=64.0, z=64.0))
        and start.fields["angle"] == "90";
    assert start.fields["origin"] == "32 -64 24";
    assert not scene.remap_selection(Linear(), Vec3())
        and not scene.remap_selection(Linear(z=Vec3(x=1.0)), Vec3());
    assert scene.remap_selection(linear_turn(0, 1, 90.0), Vec3(), "Turn");
    turned = wall.bounds();
    assert turned is not None
        and near(turned[0], Vec3(x=-64.0))
        and near(turned[1], Vec3(y=64.0, z=64.0));
    assert start.fields["angle"] == "180" and scene.undo() == "Turn";
    scene.clear_selection();
    assert not scene.remap_selection(linear_shear(0, 1, 0.5), Vec3());
}

test "a patch sheared keeps its control points with its brushes, and its material with the lock" {
    scene = room();
    made = patch_points("sheet", Vec3(z=64.0), Vec3(x=128.0, y=128.0, z=64.0));
    patch = scene.make_patch(made[2], made[0], made[1], "tile");
    assert patch is not None;
    scene.clear_selection();
    scene.select(patch);
    prisms = len(scene.solids_of(patch));
    assert scene.remap_selection(linear_shear(2, 0, 0.25), Vec3(z=64.0), "Shear", 8.0);
    control = scene.patch_control(patch);
    assert control is not None
        and near(control[0], Vec3(z=64.0))
        and near(control[2], Vec3(x=128.0, z=96.0));
    assert near(control[8], Vec3(x=128.0, y=128.0, z=96.0))
        and len(scene.solids_of(patch)) == prisms;
    assert scene.set_patch(patch, control) is False or len(scene.solids_of(patch)) == prisms;
    wall = scene.solids()[1];
    scene.clear_selection();
    scene.select_solid(wall);
    before = [mapping_place(side.mapping, Vec3(x=8.0, y=8.0, z=8.0)) for side in wall.sides];
    assert scene.remap_selection(linear_shear(0, 2, 0.5), Vec3(), "Shear", 8.0, False);
    after = [mapping_place(side.mapping, Vec3(x=8.0, y=8.0, z=8.0)) for side in wall.sides];
    assert before == after;
}
