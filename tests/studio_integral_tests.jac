import math;

def about(a: float, b: float, slack: float = 0.001) -> bool;

def near(a: Vec3, b: Vec3, slack: float = 0.001) -> bool;
def drifted -> list[Side];

def top_of(sides: list[Side]) -> int;

test "a face that has drifted off whole numbers is laid through whole points again" {
    sides = drifted();
    top = top_of(sides);
    assert top >= 0
        and faces_astray(sides, [top]) > 0.1
        and faces_astray(box_sides(Vec3(), Vec3(x=8.0, y=8.0, z=8.0)), [0, 1, 2]) == 0.0;
    mended = sides_integral(sides, [top]);
    assert near(mended[top].plane.normal, Vec3(z=1.0), 0.0000001)
        and mended[top].plane.dist == 64.0;
    assert faces_astray(mended, [top]) == 0.0
        and about(brush_volume(mended), 64.0 * 64.0 * 64.0, 0.01);
    again = sides_integral(mended, [0, 1, 2, 3, 4, 5]);
    assert [again[index] is mended[index] for index in range(6)] == [True] * 6;
    assert mended[top].material == "wall"
        and [mended[index] is sides[index] for index in range(len(sides)) if index != top]
            == [True] * 5;
    tall = box_sides(Vec3(), Vec3(x=64.0, y=64.0, z=70.0), "wall");
    lowered = sides_integral(tall, [top_of(tall)], 16.0);
    assert lowered[top_of(tall)].plane.dist == 64.0;
    sliver = box_sides(Vec3(), Vec3(x=2.0, y=3.0, z=5.0), "wall");
    assert sides_integral(sliver, [top_of(sliver)], 16.0)[top_of(sliver)] is sliver[top_of(sliver)];
    assert sides_integral(sides, [99, -1]) == sides and faces_astray(sides, [99]) == 0.0;
}

test "a direction is put on whole angles of heading and tilt" {
    assert near(normal_snapped(Vec3(z=1.0)), Vec3(z=1.0))
        and near(normal_snapped(Vec3(x=-3.0)), Vec3(x=-1.0));
    leaning = Vec3(x=math.cos(math.radians(43.0)), z=math.sin(math.radians(43.0)));
    snapped = normal_snapped(leaning, 15.0);
    assert about(snapped.x, math.cos(math.radians(45.0)))
        and about(snapped.z, math.sin(math.radians(45.0)))
        and about(snapped.y, 0.0);
    turned = normal_snapped(
        Vec3(x=math.cos(math.radians(28.0)), y=math.sin(math.radians(28.0))), 30.0
    );
    assert about(turned.x, math.cos(math.radians(30.0)))
        and about(turned.y, 0.5)
        and about(turned.z, 0.0);
    assert near(normal_snapped(Vec3(), 15.0), Vec3())
        and near(normal_snapped(leaning, 0.0), leaning);
}

test "a face is tilted to a whole angle about its own middle" {
    sides = drifted();
    top = top_of(sides);
    outline = brush_windings(sides)[top];
    middle = Vec3();
    for corner in outline {
        middle = middle.add(corner);
    }
    middle = middle.scale(1.0 / float(len(outline)));
    level = sides_angled(sides, [top], 15.0);
    assert near(level[top].plane.normal, Vec3(z=1.0), 0.000001);
    assert about(level[top].plane.side(middle), 0.0, 0.0001)
        and about(level[top].plane.dist, middle.z, 0.0001);
    square = box_sides(Vec3(), Vec3(x=64.0, y=64.0, z=64.0), "wall");
    assert sides_angled(square, [0, 1, 2, 3, 4, 5], 15.0) == square;
    ramp: list[Side] = [];
    for side in square {
        if side.plane.normal.z > 0.9 {
            slope = Vec3(x=math.sin(math.radians(40.0)), z=math.cos(math.radians(40.0)));
            ramp.append(
                Side(
                    plane=Plane3(normal=slope, dist=slope.dot(Vec3(x=32.0, y=32.0, z=64.0))),
                    material="wall",
                    mapping=side.mapping,
                ),
            );
        } else {
            ramp.append(side);
        }
    }
    sloped = top_of(square);
    eased = sides_angled(ramp, [sloped], 15.0);
    tilt = math.degrees(math.asin(eased[sloped].plane.normal.z));
    assert about(tilt, 45.0, 0.001)
        and about(eased[sloped].plane.normal.y, 0.0)
        and brush_volume(eased) > 1000.0;
}
