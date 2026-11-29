def arch -> list[Vec3];

test "a grid of points has its edges along its rows and down its columns" {
    rows = [
        [Vec3(), Vec3(x=1.0), Vec3(x=2.0)],
        [Vec3(y=1.0), Vec3(x=1.0, y=1.0), Vec3(x=2.0, y=1.0)],
    ];
    assert len(lattice_edges(rows)) == 2 * 2 + 3;
    assert lattice_edges([]) == [];
}

test "the games' code takes odd grids of three or more" {
    assert patch_takes(3, 3, arch())
        and not patch_takes(4, 3, arch())
        and not patch_takes(3, 3, arch()[:8]);
}

test "the renderer and the collision both bend a curved patch into more points than it has" {
    drawn = render_rows(3, 3, arch());
    assert len(drawn) == 2 and len(drawn[0]) > 3;
    finer = render_rows(3, 3, arch(), 1.0);
    assert len(finer[0]) >= len(drawn[0]);
    crown = max([point.z for point in drawn[0]]);
    assert abs(crown - 64.0) < 1.0;
    hit = collide_rows(3, 3, arch());
    assert len(hit) >= 2 and max([len(column) for column in hit]) > 3;
    assert render_rows(4, 3, arch()) == [] and collide_rows(3, 2, arch()[:6]) == [];
}
