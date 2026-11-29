def area(index: int) -> BspArea;

def hull_tree -> HullCell;

test "teardown gathers everything connected to the world and its roots" {
    world = World();
    first = area(0);
    second = area(1);
    world ++> first;
    world ++> second;
    split = Split(normal=Vec3(x=1.0), distance=0.0);
    split +>:Front:+> first;
    split +>:Back:+> second;
    collision = CollisionMap(hulls=[hull_tree()], offsets=[Vec3()]);
    sweep = world spawn Teardown(roots=collision_roots(collision));
    assert len(sweep.doomed) == 7, str(len(sweep.doomed));
}

test "destroying the graph disconnects every node" {
    world = World();
    first = area(0);
    world ++> first;
    tree = hull_tree();
    destroyed = destroy_graph(world, [tree]);
    assert destroyed == 5, str(destroyed);
    assert len([world -->]) == 0;
    assert len([first <--]) == 0;
    assert len([tree -->]) == 0;
}
