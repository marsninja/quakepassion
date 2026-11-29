def about(a: float, b: float, slack: float = 0.01) -> bool;
def crate -> Mesh;

test "triangles are cut along a plane, with one new point where two of them share a side" {
    box = crate();
    assert box.triangles() == 12 and len(box.points) == 8 and about(mesh_volume(box), 32768.0);
    cut = mesh_cut(box, list(range(12)), Vec3(x=20.0), Vec3(x=1.0));
    fresh = cut.points[8:];
    assert len(fresh) == 8 and len([point for point in fresh if about(point.x, 20.0)]) == 8;
    assert cut.triangles() == 4 + 8 * 3 and open_edges(cut) == 0 and mesh_faults(cut) == [];
    assert about(mesh_volume(cut), 32768.0) and box.triangles() == 12;
    if len(cut.uvs) > 0 {
        assert len(cut.uvs) == len(cut.points) * 2;
    }
    assert mesh_cut(box, list(range(12)), Vec3(x=80.0), Vec3(x=1.0)).triangles() == 12;
    assert mesh_cut(box, list(range(12)), Vec3(x=64.0), Vec3(x=1.0)).triangles() == 12;
    assert mesh_cut(box, list(range(12)), Vec3(x=20.0), Vec3()).triangles() == 12;
    some = mesh_cut(box, [0, 1], Vec3(x=20.0), Vec3(x=1.0));
    assert some.triangles() > 12 and some.triangles() < cut.triangles() and some.corners[-3:] != [];
}

test "a plane through a corner cuts a triangle in two" {
    flat = Mesh(
        points=[Vec3(), Vec3(x=8.0), Vec3(x=4.0, y=8.0)],
        corners=[0, 1, 2],
        uvs=[0.0, 0.0, 1.0, 0.0, 0.5, 1.0],
    );
    halves = mesh_cut(flat, [0], Vec3(x=4.0), Vec3(x=1.0));
    assert halves.triangles() == 2
        and len(halves.points) == 4
        and about(halves.points[3].x, 4.0)
        and about(halves.points[3].y, 0.0);
    assert about(halves.uvs[6], 0.5) and about(halves.uvs[7], 0.0);
    assert halves.normal(0).z > 0.9 and halves.normal(1).z > 0.9 and flat.normal(0).z > 0.9;
    thirds = mesh_cut(flat, [0], Vec3(x=2.0), Vec3(x=1.0));
    assert thirds.triangles() == 3 and len(thirds.points) == 5;
    assert thirds.normal(0).z > 0.9 and thirds.normal(1).z > 0.9 and thirds.normal(2).z > 0.9;
}

test "a cut falls on every pose alike, measured at the frame in hand, and is undone whole" {
    doc = ModelDoc(name="crate");
    doc.add_part("box", crate());
    assert doc.copy_frame(0, "wide") == 1;
    doc.frame = 1;
    part = doc.parts()[0];
    assert doc.reshape(
        Reshape(
            kind="scale",
            picks=list(range(8)),
            pivot=Vec3(),
            vector=Vec3(x=2.0, y=1.0, z=1.0),
            only=1,
        ),
        "Stretch",
    );
    assert doc.reshape(
        Reshape(kind="cut", faces=list(range(12)), pivot=Vec3(x=40.0), vector=Vec3(x=1.0)),
        "Cut triangles",
    );
    assert doc.mesh(part, 1).triangles() == 28
        and doc.mesh(part, 0).triangles() == 28
        and doc.faults() == [];
    wide = doc.mesh(part, 1).points[8:];
    short = doc.mesh(part, 0).points[8:];
    assert len([point for point in wide if about(point.x, 40.0)]) == 8
        and len([point for point in short if about(point.x, 20.0)]) == 8;
    assert about(mesh_volume(doc.mesh(part, 0)), 32768.0)
        and about(mesh_volume(doc.mesh(part, 1)), 65536.0);
    assert doc.undo() == "Cut triangles"
        and doc.mesh(part, 0).triangles() == 12
        and doc.redo() == "Cut triangles";
    assert not doc.reshape(
        Reshape(kind="cut", faces=list(range(28)), pivot=Vec3(x=500.0), vector=Vec3(x=1.0)),
        "Cut triangles",
    );
}

test "a tag is turned where it stands, at one frame or at all" {
    doc = ModelDoc(name="crate");
    doc.add_part("box", crate());
    assert doc.copy_frame(0, "second") == 1;
    hook = doc.add_tag("tag_hook", Vec3(x=4.0, y=5.0, z=6.0));
    assert hook is not None;
    doc.frame = 1;
    assert doc.turn_tag("tag_hook", 2, 90.0);
    assert about(hook.axes[1][0].y, 1.0)
        and about(hook.axes[1][0].x, 0.0)
        and about(hook.axes[1][1].x, -1.0)
        and about(hook.axes[1][2].z, 1.0);
    assert about(hook.axes[0][0].x, 1.0) and about(hook.origins[1].x, 4.0);
    assert doc.turn_tag("tag_hook", 0, 90.0, True);
    assert about(hook.axes[0][1].z, 1.0)
        and about(hook.axes[0][2].y, -1.0)
        and about(hook.axes[1][0].z, 1.0);
    for frame in range(2) {
        for k in range(3) {
            assert about(hook.axes[frame][k].length(), 1.0)
                and about(hook.axes[frame][k].dot(hook.axes[frame][(k + 1) % 3]), 0.0);
        }
    }
    assert not doc.turn_tag("tag_none", 2, 90.0)
        and not doc.turn_tag("tag_hook", 5, 90.0)
        and not doc.turn_tag("tag_hook", 2, 360.0);
}
