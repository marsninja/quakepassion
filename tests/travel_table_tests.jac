def row_aas -> Aas;

test "a travel table built a budget at a time matches one built at once" {
    whole = build_navmesh(World(), row_aas());
    direct = whole.times_to(1);
    assert direct[1] == 0;
    assert direct[8] < UNREACHED;
    parts = build_navmesh(World(), row_aas());
    assert parts.times_ready(1) is None;
    assert len(parts.jobs) == 1;
    rounds = 0;
    while parts.times_ready(1) is None and rounds < 100 {
        parts.advance_tables(2);
        rounds += 1;
    }
    assert rounds > 1;
    assert not parts.jobs;
    assert parts.times_ready(1) == direct;
}

test "travel tables follow one-way passages in their direction only" {
    mesh = build_navmesh(World(), row_aas());
    to_five = mesh.times_to(5);
    to_one = mesh.times_to(1);
    assert to_five[1] < to_one[5];
}
