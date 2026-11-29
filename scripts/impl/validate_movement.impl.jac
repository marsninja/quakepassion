impl near_patch_outline(face: Face, point: Vec3, reach: float, steps: int = 8) -> bool {
    across = (face.patch_width - 1) // 2;
    down = (face.patch_height - 1) // 2;
    side = steps + 1;
    for py in range(down) {
        for px in range(across) {
            base = (py * across + px) * side * side;
            for y in range(side) {
                for x in range(side) {
                    if (
                        (px == 0 and x == 0)
                        or (px == across - 1 and x == steps)
                        or (py == 0 and y == 0)
                        or (py == down - 1 and y == steps)
                    )
                        and face.vertices[base + y * side + x].sub(point).length() <= reach
                    {
                        return True;
                    }
                }
            }
        }
    }
    return False;
}

impl patch_shot_lands(collision: CollisionMap, point: Vec3, normal: Vec3) -> bool {
    shot = collision.trace_point(point.add(normal.scale(20.0)), point.sub(normal.scale(24.0)));
    return shot.fraction < 1.0
        and collision.hulls[shot.hull].facet
        and shot.end.sub(point).length() <= 16.5;
}

impl check_patches(level: Level, name: str) {
    collision = level.collision;
    profile = movement_profile("q3");
    probes = 0;
    chorded = 0;
    behind = 0;
    walks = 0;
    stalls = 0;
    frames = 0;
    for face in level.bsp.faces {
        if not face.patch or level.bsp.textures[face.texture].contents & 1 == 0 {
            continue;
        }
        stride = max(3, (len(face.indices) // 3 // 4) * 3);
        for i in range(0, len(face.indices), stride) {
            a = face.vertices[face.indices[i]];
            b = face.vertices[face.indices[i + 1]];
            c = face.vertices[face.indices[i + 2]];
            normal = b.sub(a).cross(c.sub(a));
            if normal.length() < 0.5 {
                continue;
            }
            normal = normal.normalized();
            center = a.add(b).add(c).scale(1.0 / 3.0);
            probes += 1;
            front = collision.trace_point(
                center.add(normal.scale(20.0)), center.sub(normal.scale(24.0))
            );
            if front.fraction >= 1.0
                or (collision.hulls[front.hull].facet and front.end.sub(center).length() > 16.5)
            {
                across = b.sub(a).normalized();
                along = normal.cross(across);
                landed = near_patch_outline(face, center, 17.0);
                for offset in [across, across.scale(-1.0), along, along.scale(-1.0)] {
                    landed = landed
                        or patch_shot_lands(collision, center.add(offset.scale(12.0)), normal);
                }
                assert landed;
                chorded += 1;
            }
            back = collision.trace_point(
                center.sub(normal.scale(8.0)), center.add(normal.scale(24.0))
            );
            if back.fraction < 1.0 and collision.hulls[back.hull].facet {
                behind += 1;
            }
            if normal.z < 0.7 or walks >= 24 {
                continue;
            }
            origin = center.add(Vec3(z=40.0));
            if collision.trace(origin, origin).start_solid {
                continue;
            }
            walks += 1;
            for turn in range(4) {
                player = Player(pos=origin.add(Vec3(z=collision.eye_height)));
                for step in range(48) {
                    player spawn MovePlayer(collision=collision, profile=profile);
                }
                assert player.grounded;
                angle = float(turn) * math.pi / 2.0 + 0.3;
                wish = Vec3(x=math.cos(angle), y=math.sin(angle));
                for step in range(60) {
                    before = player.pos;
                    player spawn MovePlayer(collision=collision, profile=profile, wish=wish);
                    body = player.pos.sub(Vec3(z=collision.eye_height));
                    assert not collision.trace(body, body).start_solid;
                    if step > 20 and player.grounded {
                        frames += 1;
                        moved = Vec3(x=player.pos.x - before.x, y=player.pos.y - before.y);
                        if moved.length() < 0.05
                            and collision.trace(body, body.add(wish.scale(8.0))).fraction >= 1.0
                        {
                            stalls += 1;
                        }
                    }
                }
            }
        }
    }
    assert probes > 0 and walks > 0 and stalls == 0;
    print(
        name,
        probes,
        "patch probes,",
        chorded,
        "past a chord (by an outline or landing beside it),",
        behind,
        "stopped behind by another facet;",
        walks,
        "patch walks,",
        frames,
        "grounded frames, none stalled",
    );
}
