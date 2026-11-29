impl grid_points(xs: list[float], ys: list[float], zs: list[list[float]]) -> list[Vec3] {
    points: list[Vec3] = [];
    for row in range(len(ys)) {
        for column in range(len(xs)) {
            points.append(Vec3(x=xs[column], y=ys[row], z=zs[row][column]));
        }
    }
    return points;
}

impl patch_collision(patches: list[PatchCollide], boxes: list[list[Vec3]] = []) -> CollisionMap {
    collision = CollisionMap(eye_height=26.0, hull_mins=PATCH_TEST_MINS, hull_maxs=PATCH_TEST_MAXS);
    for box in boxes {
        collision.add_box(box[0], box[1], Vec3(), PATCH_TEST_MINS, PATCH_TEST_MAXS);
    }
    for patch in patches {
        collision.add_patch(patch, PATCH_TEST_MINS, PATCH_TEST_MAXS, Vec3());
    }
    collision.reindex();
    return collision;
}

impl flat_patch(size: float = 64.0) -> PatchCollide {
    return generate_patch_collide(
        3,
        3,
        grid_points(
            [-size, 0.0, size],
            [-size, 0.0, size],
            [[0.0, 0.0, 0.0], [0.0, 0.0, 0.0], [0.0, 0.0, 0.0]],
        ),
    );
}

impl patch_map(height: float = 0.0) -> Bsp {
    controls: list[Vertex] = [];
    for y in range(3) {
        for x in range(3) {
            controls.append(
                Vertex(
                    colors=[255.0, 255.0, 255.0, 255.0],
                    pos=Vec3(
                        x=float(x - 1) * 256.0,
                        y=float(y - 1) * 256.0,
                        z=height if x == 1 and y == 1 else 0.0,
                    ),
                ),
            );
        }
    }
    face = Face(patch=True, planar=False);
    tessellate(face, controls, 3, 3);
    return Bsp(
        game="q3",
        faces=[face],
        textures=[Texture(contents=1)],
        models=[Model(head=0, first_face=0, face_count=1)],
    );
}
