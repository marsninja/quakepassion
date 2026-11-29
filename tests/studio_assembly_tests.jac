def near(a: Vec3, b: Vec3, slack: float = 0.001) -> bool;
def piece(name: str, at: Vec3, frames: int, tags: list[list[ModelTag]] = []) -> AnimatedModel;
def tag(name: str, at: Vec3, turned: bool = False) -> ModelTag;

test "a model's points are carried to where it is placed" {
    model = piece("leg", Vec3(x=2.0), 3);
    still = placed_points(model, 1, standing());
    assert len(still) == 1
        and near(still[0][0], Vec3(x=2.0, z=1.0))
        and near(still[0][1], Vec3(x=3.0, z=1.0));
    hung = placed_points(model, 0, standing().on_tag(tag("t", Vec3(z=10.0), True)));
    assert near(hung[0][0], Vec3(y=2.0, z=10.0)) and near(hung[0][2], Vec3(x=-1.0, y=2.0, z=10.0));
    assert near(placed_points(model, 99, standing())[0][0], Vec3(x=2.0, z=2.0));
    assert placed_points(AnimatedModel(surfaces=[AnimatedSurface(name="bare")]), 0, standing()) == [
        [],
    ];
}

test "a body is its legs, torso and head joined by their tags at each frame" {
    lower = piece(
        "legs",
        Vec3(),
        2,
        [[tag("tag_torso", Vec3(z=10.0))], [tag("tag_torso", Vec3(z=12.0), True)]],
    );
    upper = piece(
        "chest",
        Vec3(),
        3,
        [
            [tag("tag_head", Vec3(z=5.0)), tag("tag_weapon", Vec3(x=4.0))],
            [tag("tag_head", Vec3(z=5.0)), tag("tag_weapon", Vec3(x=4.0))],
            [tag("tag_head", Vec3(z=6.0)), tag("tag_weapon", Vec3(x=4.0, z=1.0))],
        ],
    );
    head = piece("skull", Vec3(), 1);
    gun = piece("barrel", Vec3(x=1.0), 1);
    body = body_model(lower, upper, head, gun, [0, 1], [0, 1, 2]);
    assert [surface.name for surface in body.surfaces] == [
        "legs:legs",
        "torso:chest",
        "head:skull",
        "weapon:barrel",
    ];
    assert len(body.surfaces[0].frames) == 3
        and body.surfaces[1].indices == [0, 1, 2]
        and len(body.surfaces[3].uv) == 6;
    assert body.surfaces[0].frames[1].name == "legs 1 torso 1"
        and body.surfaces[0].frames[2].name == "legs 0 torso 2";
    first = [surface.frames[0].vertices[0] for surface in body.surfaces];
    assert near(first[0], Vec3())
        and near(first[1], Vec3(z=10.0))
        and near(first[2], Vec3(z=15.0))
        and near(first[3], Vec3(x=5.0, z=10.0));
    second = [surface.frames[1].vertices[0] for surface in body.surfaces];
    assert near(second[0], Vec3(z=1.0))
        and near(second[1], Vec3(z=13.0))
        and near(second[2], Vec3(z=17.0));
    assert near(second[3], Vec3(y=5.0, z=12.0))
        and near(body.surfaces[1].frames[1].vertices[1], Vec3(y=1.0, z=13.0));
    third = [surface.frames[2].vertices[0] for surface in body.surfaces];
    assert near(third[1], Vec3(z=12.0))
        and near(third[2], Vec3(z=16.0))
        and near(third[3], Vec3(x=5.0, z=11.0));
    bare = body_model(lower, upper, None, None, [0], [0]);
    assert len(bare.surfaces) == 2 and len(bare.surfaces[0].frames) == 1;
    assert len(body_model(lower, upper, None, None, [], [0]).surfaces[0].frames) == 0;
    loose = body_model(piece("legs", Vec3(), 1), upper, None, None, [0], [0]);
    assert near(loose.surfaces[1].frames[0].vertices[0], Vec3());
}

test "a sequence's frames, and a weapon's at rest and through a shot" {
    assert clip_frames(AnimationClip(first=4, count=3)) == [4, 5, 6]
        and clip_frames(AnimationClip(first=4, count=3, reversed=True)) == [6, 5, 4];
    assert clip_frames(AnimationClip(first=9, count=0)) == [9];
    rule = ViewWeaponRule(slot=2, model="progs/v_shot.mdl", fire_first=1, fire_last=6);
    assert rule_frames(rule, 7) == [0, 1, 2, 3, 4, 5, 6] and rule_frames(rule, 4) == [0, 1, 2, 3];
    assert rule_frames(
        ViewWeaponRule(slot=1, model="m", idle_first=0, idle_last=1, fire_first=4, fire_last=-1), 6
    ) == [0, 1, 4, 5];
    assert rule_frames(
        ViewWeaponRule(slot=1, model="m", idle_first=3, idle_last=3, fire_first=9, fire_last=9), 2
    ) == [0];
}

test "a weapon in view shows its own frames, or rides a hand's tag" {
    gun = piece("gun", Vec3(x=8.0), 3);
    alone = held_model(gun, None, [0, 2]);
    assert [surface.name for surface in alone.surfaces] == ["gun:gun"]
        and len(alone.surfaces[0].frames) == 2;
    assert near(alone.surfaces[0].frames[1].vertices[0], Vec3(x=8.0, z=2.0))
        and alone.surfaces[0].frames[1].name == "frame 2";
    hand = AnimatedModel(
        tags=[
            TagFrame(tags=[tag("tag_weapon", Vec3(z=-4.0))]),
            TagFrame(tags=[tag("tag_weapon", Vec3(z=-6.0), True)]),
        ],
    );
    cannon = piece("gun", Vec3(x=8.0), 3, [[tag("tag_barrel", Vec3(x=2.0))]]);
    spinner = piece("spin", Vec3(), 1);
    held = held_model(cannon, hand, [0, 1], spinner);
    assert [surface.name for surface in held.surfaces] == ["gun:gun", "barrel:spin"];
    assert near(held.surfaces[0].frames[0].vertices[0], Vec3(x=8.0, z=-4.0))
        and near(held.surfaces[1].frames[0].vertices[0], Vec3(x=2.0, z=-4.0));
    assert near(held.surfaces[0].frames[1].vertices[0], Vec3(y=8.0, z=-6.0))
        and near(held.surfaces[1].frames[1].vertices[0], Vec3(y=2.0, z=-6.0));
}
