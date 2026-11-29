def room -> Scene;

test "a swatch is a colour from the name with its grid drawn in" {
    one = swatch_texture("wall");
    two = swatch_texture("floor");
    assert one.width == 64
        and one.height == 64
        and len(one.rgba) == 64 * 64 * 4
        and one.name == "studio:wall";
    assert one.rgba[0:3] != two.rgba[0:3];
    assert int(one.rgba[0]) < int(one.rgba[(9 * 64 + 9) * 4]);
    assert swatch_texture("wall").rgba == one.rgba;
    assert material_hidden("clip")
        and material_hidden("common/caulk")
        and material_hidden("q3:textures/common/trigger");
    assert not material_hidden("q1:e1m1/tech04_1");
}

test "the world's brushes are model 0 and each brush entity gets a model" {
    built = compile_scene(room(), SwatchMaterials());
    bsp = built.bsp;
    assert bsp.game == "passion" and built.brushes == 5 and len(bsp.brushes) == 5;
    assert len(bsp.models) == 3 and bsp.models[0].head == -1 and bsp.models[0].vis_leaf_count == 0;
    assert bsp.models[0].first_face == 0
        and bsp.models[0].face_count == 12
        and len(bsp.models[0].brushes) == 3;
    assert bsp.models[1].first_face == 12 and bsp.models[1].face_count == 6;
    assert bsp.models[2].face_count == 0 and len(bsp.models[2].brushes) == 1;
    assert bsp.brushes[4].contents == 0
        and bsp.brushes[0].contents == 1
        and len(bsp.brushes[0].planes) == 6;
    assert len(bsp.faces) == 18 and len(bsp.leaves) == 1 and len(bsp.leaves[0].faces) == 18;
    assert bsp.models[1].mins.y == 100.0 and bsp.models[1].maxs.z == 96.0;
    assert bsp.leaves[0].mins.x <= -320.0 and bsp.leaves[0].maxs.z >= 192.0;
    assert bsp.clusters == 1
        and bsp.cluster_bytes == 1
        and len(bsp.visibility) == 9
        and int(bsp.visibility[8]) == 1;
    assert [texture.name for texture in bsp.textures] == [
        "studio:floor",
        "studio:wall",
        "studio:door",
    ];
}

test "entities carry their models by number, and what cannot be is said" {
    built = compile_scene(room(), SwatchMaterials());
    fields = [entity.fields for entity in built.bsp.entities];
    assert fields[0] == {"classname": "worldspawn", "message": "A room"};
    assert fields[1]["classname"] == "func_door" and fields[1]["model"] == "*1";
    assert fields[2]["classname"] == "trigger_once" and fields[2]["model"] == "*2";
    assert fields[3]["origin"] == "0 -128 24";
    assert "model" not in fields[4];
    assert built.warnings == ["func_wall names a map model the scene does not have"];
    empty = compile_scene(Scene(game="passion", name="studio:empty"), SwatchMaterials());
    assert len(empty.bsp.models) == 2 and "The scene has no info_player_start" in empty.warnings;
}

test "faces wind for the renderer, map their material and remember their brush" {
    scene = room();
    built = compile_scene(scene, SwatchMaterials());
    bsp = built.bsp;
    floor = scene.solids()[0];
    assert built.faces_of[floor.serial] == [0, 1, 2, 3, 4, 5];
    for index in built.faces_of[floor.serial] {
        face = bsp.faces[index];
        assert len(face.vertices) == 4 and face.indices == [0, 1, 2, 0, 2, 3];
        facing = face.vertices[1].sub(face.vertices[0]).cross(
            face.vertices[2].sub(face.vertices[0])
        ).normalized();
        assert abs(facing.dot(face.normal) - 1.0) < 0.001;
        assert len(face.uv) == 8 and len(face.colors) == 16;
    }
    top = bsp.faces[4];
    assert top.normal.z == 1.0 and top.plane_dist == 0.0 and top.colors[0] == 255;
    spread = max([top.uv[i] for i in range(0, 8, 2)]) - min([top.uv[i] for i in range(0, 8, 2)]);
    assert abs(spread - 8.0) < 0.001;
}

test "a compiled scene prepares as a level and holds the player up" {
    built = compile_scene(room(), SwatchMaterials());
    world = World();
    level = Level(active=True, name="studio:room", bsp=built.bsp);
    prepare_level(world, level);
    assert len(level.areas) == 1 and level.locate(Vec3(x=0.0, y=0.0, z=32.0)) == 0;
    assert len(level.source_entities) == 5;
    player = spawn_player(level);
    assert player.pos.x == 0.0 and player.pos.y == -128.0;
    down = level.collision.trace_point(
        Vec3(x=0.0, y=-128.0, z=64.0), Vec3(x=0.0, y=-128.0, z=-64.0)
    );
    assert abs(down.fraction - 0.5) < 0.01;
    across = level.collision.trace_point(Vec3(x=0.0, y=0.0, z=32.0), Vec3(x=400.0, y=0.0, z=32.0));
    assert across.fraction < 0.62;
    faces = level.visible(world, Vec3(x=0.0, y=0.0, z=32.0), True);
    assert len(faces) == 18;
}

def lit_yard -> Scene;

test "a group's brushes are built as part of the world" {
    scene = lit_yard();
    group = scene.add_item({"classname": "func_group", "_group_name": "crates"});
    scene.add_solid(
        group, box_sides(Vec3(x=-96.0, y=64.0, z=0.0), Vec3(x=-64.0, y=96.0, z=32.0), "crate")
    );
    made = compile_scene(scene, SwatchMaterials());
    assert made.brushes == 3 and made.bsp.models[0].face_count == 18;
    assert len([
        entity
        for entity in made.bsp.entities
        if entity.fields.get("classname", "") == "func_group"
    ])
        == 0;
}

test "lamps are the scene's light entities, with their reach and colour" {
    scene = lit_yard();
    assert len(scene_lamps(scene)) == 0;
    scene.add_item({"classname": "light", "origin": "0 0 96"});
    scene.add_item({
        "classname": "light_torch_small_walltorch",
        "origin": "-64 0 64",
        "light": "150",
        "_color": "255 128 0",
    });
    scene.add_item({"classname": "light", "light": "200"});
    scene.add_item({"classname": "light", "origin": "0 0 0", "light": "0"});
    lamps = scene_lamps(scene);
    assert len(lamps) == 2;
    assert lamps[0].radius == 600.0 and lamps[0].color.x == 1.0 and lamps[0].origin.z == 96.0;
    assert lamps[1].radius == 300.0
        and abs(lamps[1].color.y - 128.0 / 255.0) < 0.001
        and lamps[1].color.z == 0.0;
}

test "a brush between a point and a lamp shadows it" {
    shadows = BrushOccluder();
    shadows.add(box_sides(Vec3(x=32.0, y=-64.0, z=0.0), Vec3(x=48.0, y=64.0, z=128.0), "wall"));
    lamp = Vec3(x=0.0, y=0.0, z=64.0);
    assert shadows.visibility(Vec3(x=100.0, y=0.0, z=0.25), lamp) == 0.0;
    assert shadows.visibility(Vec3(x=-100.0, y=0.0, z=0.25), lamp) == 1.0;
    assert shadows.visibility(Vec3(x=100.0, y=120.0, z=0.25), Vec3(x=0.0, y=120.0, z=64.0)) == 1.0;
    assert shadows.visibility(Vec3(x=31.75, y=0.0, z=64.0), lamp) == 1.0;
}

test "a scene with a light gets a lightmap on every face of the world" {
    scene = lit_yard();
    scene.world().fields["_bounce"] = "0";
    made = compile_scene(scene, SwatchMaterials());
    assert bake_light(scene, made) == 0 and len(made.bsp.lighting) == 0;
    assert made.bsp.faces[0].light_offset < 0 and len(made.bsp.faces[0].colors) > 0;
    scene.add_item({"classname": "light", "origin": "0 0 64", "light": "300"});
    made = compile_scene(scene, SwatchMaterials());
    count = bake_light(scene, made);
    assert count > 0 and len(made.bsp.lighting) == count * 3 and made.bsp.light_channels == 3;
    floor_top = [
        face
        for face in made.bsp.faces
        if face.normal.z > 0.5 and face.plane_dist == 0.0
    ][0];
    assert floor_top.light_width == 17
        and floor_top.light_height == 17
        and floor_top.light_offset >= 0;
    assert len(floor_top.colors) == 0 and len(floor_top.light_uv) == len(floor_top.vertices) * 2;
    for value in floor_top.light_uv {
        assert value >= 0.0 and value <= 16.0;
    }
    block = made.bsp.lighting[floor_top.light_offset:floor_top.light_offset + 17 * 17 * 3];
    assert max(block) > 80 and min(block) == 31;
    scene.world().fields["_minlight"] = "51";
    dim = compile_scene(scene, SwatchMaterials());
    assert bake_light(scene, dim) == count;
    dim_top = [face for face in dim.bsp.faces if face.normal.z > 0.5 and face.plane_dist == 0.0][0];
    assert min(dim.bsp.lighting[dim_top.light_offset:dim_top.light_offset + 17 * 17 * 3]) == 25;
    scene.world().fields.pop("_minlight");
    again = compile_scene(scene, SwatchMaterials());
    assert bake_light(scene, again, 16.0, 100) == 0 and len(again.bsp.lighting) == 0;
    assert len([warning for warning in again.warnings if "too large to light" in warning]) == 1;
}

test "a lit scene prepares as a level" {
    scene = lit_yard();
    scene.add_item({"classname": "light", "origin": "0 0 64", "light": "300"});
    made = compile_scene(scene, SwatchMaterials());
    assert bake_light(scene, made) > 0;
    world = World();
    level = Level(active=True, name="studio:lit", bsp=made.bsp);
    prepare_level(world, level);
    assert level.bsp.light_channels == 3 and len(level.bsp.lighting) > 0;
    assert len(level.visible(world, Vec3(x=-64.0, y=0.0, z=32.0), True)) == 12;
}

def walled_hall -> Scene;

test "a baked level prepares, finds the player's cell and draws less behind a wall" {
    scene = walled_hall();
    made = compile_scene(scene, SwatchMaterials());
    total = len(made.bsp.leaves[0].faces);
    bake_cells(scene, made, 128.0);
    world = World();
    level = Level(active=True, name="studio:test", bsp=made.bsp);
    prepare_level(world, level);
    leaf = level.locate(Vec3(x=-192.0, y=0.0, z=56.0));
    assert leaf == leaf_at(made.bsp, made.bsp.models[0].head, Vec3(x=-192.0, y=0.0, z=56.0));
    drawn = level.visible(world, Vec3(x=-192.0, y=0.0, z=56.0), True);
    everything = level.visible(world, Vec3(x=-192.0, y=0.0, z=56.0), False);
    assert 0 < len(drawn) and len(drawn) < len(everything) and len(everything) == total;
}

test "a brush of the world moved is found among the faces and brushes it changed, and taken in "
    "place" {
    scene = room();
    first = compile_scene(scene, SwatchMaterials());
    collision = build_brush_collision(first.bsp);
    wall = scene.solids()[1];
    assert collision.trace(
        Vec3(x=0.0, y=200.0, z=64.0), Vec3(x=0.0, y=300.0, z=64.0), point=True
    ).fraction
        < 1.0;
    assert collision.trace(
        Vec3(x=0.0, y=-200.0, z=64.0), Vec3(x=0.0, y=-300.0, z=64.0), point=True
    ).fraction
        == 1.0;
    wall.sides = box_sides(
        Vec3(x=-256.0, y=-256.0, z=0.0), Vec3(x=256.0, y=-240.0, z=128.0), "wall"
    );
    second = compile_scene(scene, SwatchMaterials());
    changes = level_changes(first.bsp, second.bsp);
    assert changes is not None;
    found: LiveChanges = changes;
    assert len(found.faces) == 6 and found.faces == first.faces_of[wall.serial];
    assert found.brushes == [1];
    take_changes(first.bsp, second.bsp, found);
    assert first.bsp.faces[found.faces[0]] is second.bsp.faces[found.faces[0]];
    assert refresh_world_hulls(collision, first.bsp, found.brushes);
    assert collision.trace(
        Vec3(x=0.0, y=200.0, z=64.0), Vec3(x=0.0, y=300.0, z=64.0), point=True
    ).fraction
        == 1.0;
    assert collision.trace(
        Vec3(x=0.0, y=-200.0, z=64.0), Vec3(x=0.0, y=-300.0, z=64.0), point=True
    ).fraction
        < 1.0;
    again = level_changes(second.bsp, compile_scene(scene, SwatchMaterials()).bsp);
    assert again is not None and len(again.faces) == 0 and len(again.brushes) == 0;
    scene.items()[0].fields["message"] = "Another room";
    assert level_changes(second.bsp, compile_scene(scene, SwatchMaterials()).bsp) is None;
    scene.items()[0].fields["message"] = "A room";
    wall.sides = box_sides(
        Vec3(x=-256.0, y=-256.0, z=0.0), Vec3(x=256.0, y=-240.0, z=128.0), "brick"
    );
    assert level_changes(second.bsp, compile_scene(scene, SwatchMaterials()).bsp) is None;
    wall.sides = box_sides(
        Vec3(x=-256.0, y=-256.0, z=0.0), Vec3(x=256.0, y=-240.0, z=128.0), "wall"
    );
    door = scene.solids()[3];
    door.sides = box_sides(Vec3(x=-32.0, y=120.0, z=0.0), Vec3(x=32.0, y=136.0, z=96.0), "door");
    assert level_changes(second.bsp, compile_scene(scene, SwatchMaterials()).bsp) is None;
    scene.add_solid(
        scene.world(), box_sides(Vec3(x=0.0, y=0.0, z=0.0), Vec3(x=16.0, y=16.0, z=16.0), "wall")
    );
    assert level_changes(second.bsp, compile_scene(scene, SwatchMaterials()).bsp) is None;
}
