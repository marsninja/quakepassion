def rows -> Scene;

def brush_count(items: list[MapItem]) -> int;

test "a duplicator within another is copied whole, images and all" {
    scene = rows();
    found = regenerate(scene, scene_map(scene));
    assert len(found.sets) == 2 and found.made == 2 and found.kept == 0;
    built = with_regenerated(scene, scene_map(scene));
    assert brush_count(built) == 1 + 4 + 4;
}

test "images are made again only when what they copy has changed" {
    scene = rows();
    regenerate(scene, scene_map(scene));
    again = regenerate(scene, scene_map(scene));
    assert again.made == 0 and again.kept == 2;
    inner = [item for item in scene.items() if item.fields.get("_group_id", "") == "8"][0];
    inner.fields["_copies"] = "1";
    changed = regenerate(scene, scene_map(scene));
    assert changed.made == 2 and changed.kept == 0;
    assert brush_count(with_regenerated(scene, scene_map(scene))) == 1 + 2 + 2;
    scene.add_item({"classname": "func_group", "_copies": "4", "_offset": "8 0 0"});
    assert len(regenerate(scene, scene_map(scene)).sets) == 2;
}
