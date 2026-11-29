def yard(game: str = "q1") -> Scene;
def said(scene: Scene) -> list[str];

test "what is fired only by things that are never set off is never set off" {
    scene = yard();
    scene.add_item({"classname": "func_button", "origin": "64 0 32", "target": "pass"});
    scene.add_item({
        "classname": "trigger_relay",
        "origin": "64 0 64",
        "targetname": "pass",
        "target": "door1",
    });
    door = scene.add_item({
        "classname": "func_door",
        "origin": "96 0 32",
        "targetname": "door1",
        "target": "bell",
    });
    scene.add_item({"classname": "target_speaker", "origin": "96 0 64", "targetname": "bell"});
    assert said(scene) == [];
    assert scene.waits(door) and len(scene.woken()) == 6;
    scene.add_item({
        "classname": "trigger_relay",
        "origin": "0 64 64",
        "targetname": "lost",
        "target": "vault",
    });
    vault = scene.add_item({
        "classname": "func_door",
        "origin": "0 96 32",
        "targetname": "vault",
        "target": "cheer",
    });
    scene.add_item({"classname": "target_speaker", "origin": "0 96 64", "targetname": "cheer"});
    scene.relink();
    found = scene.softlocks();
    assert [finding.words for finding in found] == [
        "func_door (vault) is never set off: what fires it (trigger_relay (lost)) is never set off "
        "itself",
        "target_speaker (cheer) is never set off: what fires it (func_door (vault)) is never set "
        "off itself",
    ];
    assert found[0].item is vault and not found[0].grave;
    assert [finding.words for finding in scene.audit()] == [
        "trigger_relay (lost) waits for lost, which nothing fires",
    ];
    walked = scene.add_item({
        "classname": "trigger_once",
        "origin": "0 32 32",
        "killtarget": "lost",
    });
    assert len(said(scene)) == 2;
    scene.select(walked);
    assert scene.set_fields({"killtarget": None, "target": "lost"});
    assert said(scene) == [];
    assert not scene.waits(
        scene.add_item({"classname": "trigger_multiple", "targetname": "t9", "origin": "0 0 0"})
    );
    assert not scene.waits(
        scene.add_item({"classname": "func_button", "targetname": "t9", "origin": "0 0 0"})
    );
    assert not scene.waits(
        scene.add_item({
            "classname": "func_timer",
            "targetname": "t9",
            "spawnflags": "1",
            "origin": "0 0 0",
        }),
    );
    assert scene.waits(
        scene.add_item({"classname": "func_timer", "targetname": "t9", "origin": "0 0 0"})
    );
    assert not scene.waits(scene.add_item({"classname": "func_door", "origin": "0 0 0"}));
}

test "a counter that more must fire than ever can is a softlock" {
    scene = yard();
    scene.add_item({
        "classname": "trigger_counter",
        "origin": "0 0 64",
        "targetname": "tally",
        "count": "3",
        "target": "gate",
    });
    scene.add_item({"classname": "func_door", "origin": "96 0 32", "targetname": "gate"});
    scene.add_item({"classname": "monster_ogre", "origin": "0 64 24", "target": "tally"});
    scene.add_item({"classname": "monster_knight", "origin": "0 96 24", "target": "tally"});
    assert said(scene) == [
        "trigger_counter (tally) counts to 3, and only 2 things ever fire it, once each",
    ];
    third = scene.add_item({"classname": "monster_dog", "origin": "0 32 24", "target": "tally"});
    assert said(scene) == [];
    scene.select(third);
    assert scene.remove_selection();
    counter = [item for item in scene.items() if item.classname() == "trigger_counter"][0];
    scene.select(counter);
    assert scene.set_fields({"count": "7"})
        and len(said(scene)) == 1
        and "counts to 7" in said(scene)[0];
    scene.add_item({"classname": "trigger_multiple", "origin": "32 0 24", "target": "tally"});
    assert said(scene) == [];
    again = [item for item in scene.items() if item.classname() == "trigger_multiple"][0];
    scene.select(again);
    assert scene.set_fields({"wait": "-1"})
        and len(said(scene)) == 1
        and "only 3 things" in said(scene)[0];
}

test "a door that wants a key the level does not have is a softlock" {
    scene = yard();
    scene.add_item({"classname": "func_door", "origin": "96 0 32", "spawnflags": "8"});
    scene.add_item({"classname": "func_door", "origin": "96 64 32", "spawnflags": "17"});
    assert said(scene) == [
        "func_door wants the gold key, and the level has none (item_key2)",
        "func_door wants the silver key, and the level has none (item_key1)",
    ];
    scene.add_item({"classname": "item_key2", "origin": "0 64 24"});
    assert said(scene) == ["func_door wants the silver key, and the level has none (item_key1)"];
    scene.add_item({"classname": "item_key1", "origin": "0 96 24"});
    assert said(scene) == [];
    second = yard("q2");
    second.add_item({"classname": "func_door", "origin": "96 0 32", "spawnflags": "8"});
    assert said(second) == [];
    second.add_item({
        "classname": "trigger_key",
        "origin": "64 0 32",
        "item": "key_data_cd",
        "target": "lift",
    });
    assert said(second) == [
        "trigger_key wants key_data_cd, and this level has none (unless it is carried in from "
        "another)",
    ];
    second.add_item({"classname": "key_data_cd", "origin": "0 64 24"});
    assert said(second) == [];
}
