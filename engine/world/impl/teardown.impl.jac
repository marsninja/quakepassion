impl Teardown.gather with Node entry {
    if here in self.seen {
        return;
    }
    if not self.seen {
        visit self.roots;
    }
    self.seen.add(here);
    self.doomed.append(here);
    visit [-->];
    visit [<--];
}

impl destroy_graph(start: Node, roots: list[Node]) -> int {
    sweep = start spawn Teardown(roots=roots);
    for doomed in sweep.doomed {
        del doomed;
    }
    return len(sweep.doomed);
}

impl level_roots(level: Level) -> list[Node] {
    roots: list[Node] = [];
    for area in level.areas {
        roots.append(area);
    }
    for split in level.splits {
        roots.append(split);
    }
    roots.extend(collision_roots(level.collision));
    for volumes in level.triggers {
        roots.extend(collision_roots(volumes));
    }
    return roots;
}

impl collision_roots(collision: CollisionMap) -> list[Node] {
    roots: list[Node] = [];
    for cell in collision.hulls {
        roots.append(cell);
    }
    for cell in collision.point_hulls {
        roots.append(cell);
    }
    for group in collision.groups {
        roots.append(group);
    }
    return roots;
}
