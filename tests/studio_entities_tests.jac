def yard -> Scene;

def classes(found: list[Item]) -> list[str];

test "a skill or a mode leaves out the entities flagged against it" {
    scene = yard();
    assert classes(scene.spawn_excluded("easy")) == ["monster_ogre", "monster_knight"];
    assert classes(scene.spawn_excluded("normal")) == ["monster_knight"];
    assert classes(scene.spawn_excluded("hard")) == ["monster_knight"];
    assert classes(scene.spawn_excluded("deathmatch")) == ["item_health", "item_armor_body"];
    assert scene.spawn_excluded("all") == [] and scene.spawn_excluded("nightmare") == [];
}

test "the preview hides what a skill leaves out and shows it again for the next" {
    scene = yard();
    ogre = scene.items()[4];
    scene.select(ogre);
    seen = scene.revision;
    hidden = scene.spawn_preview("easy", []);
    assert len(hidden) == 2 and ogre.hidden and scene.hidden_count() == 2 and scene.revision > seen;
    assert scene.selection() == [] and len(scene.built_map(False)) == len(scene.items()) - 2;
    assert len(scene.built_map(True)) == len(scene.items());
    hidden = scene.spawn_preview("deathmatch", hidden);
    assert len(hidden) == 2
        and not ogre.hidden
        and scene.items()[6].hidden
        and scene.hidden_count() == 2;
    hidden = scene.spawn_preview("all", hidden);
    assert hidden == [] and scene.hidden_count() == 0;
}

test "part of a field's value is replaced across the selection or every entity" {
    scene = yard();
    button = scene.items()[2];
    door = scene.items()[3];
    scene.select(button);
    assert scene.replace_values("target", "door", "gate") == 1
        and button.fields["target"] == "gate1";
    assert door.fields["targetname"] == "door1";
    assert scene.replace_values("target", "door", "gate") == 0;
    assert scene.undo() == "Replace target" and button.fields["target"] == "door1";
    assert scene.replace_values("origin", " 24", " 48", True) == 5;
    assert scene.items()[1].fields["origin"] == "0 0 48"
        and scene.items()[4].fields["origin"] == "0 64 48";
    scene.undo();
    assert scene.replace_values("origin", "0 0 24", "nowhere", True) == 0;
    assert scene.replace_values("classname", "monster", "item", True) == 0;
    assert scene.replace_values("", "a", "b", True) == 0;
}

test "the audit names what waits for a name nothing fires" {
    scene = yard();
    assert scene.audit() == [];
    scene.add_item({"classname": "func_door", "origin": "0 0 0", "targetname": "vault"});
    scene.add_item({
        "classname": "trigger_relay",
        "origin": "0 0 0",
        "targetname": "chain",
        "target": "chain2",
    });
    scene.add_item({"classname": "path_corner", "origin": "0 0 0", "targetname": "chain2"});
    found = scene.audit();
    words = [finding.words for finding in found];
    assert len(found) == 2 and "func_door (vault) waits for vault, which nothing fires" in words;
    assert "trigger_relay (chain) waits for chain, which nothing fires" in words;
    assert found[0].item is not None;
}

test "what is pasted keeps its own names apart from the document's" {
    scene = yard();
    button = scene.items()[2];
    door = scene.items()[3];
    scene.select(button);
    scene.select(door, True);
    copied = scene.selection_map();
    assert scene.insert_map(copied, Vec3(x=0.0, y=128.0, z=0.0));
    pasted = scene.selection();
    assert len(pasted) == 2;
    assert pasted[1].fields["targetname"] == "door2" and pasted[0].fields["target"] == "door2";
    assert door.fields["targetname"] == "door1" and button.fields["target"] == "door1";
    assert scene.insert_map(copied, Vec3(x=0.0, y=256.0, z=0.0));
    assert scene.selection()[1].fields["targetname"] == "door3"
        and scene.selection()[0].fields["target"] == "door3";
    scene.select(button);
    alone = scene.selection_map();
    assert scene.insert_map(alone, Vec3(x=0.0, y=64.0, z=0.0));
    assert scene.selection()[0].fields["target"] == "door1";
    assert scene.undo() == "Paste";
    scene.select(door);
    assert scene.insert_map(scene.selection_map(), Vec3(x=0.0, y=-64.0, z=0.0));
    assert scene.selection()[0].fields["targetname"] == "door1";
}
