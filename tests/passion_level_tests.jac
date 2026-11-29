import os;
def passion_assets -> str;

test "a level made from e1m1's essence proves, its floors rise again and its slime stays slime" {
    assets = passion_assets();
    if not assets {
        return;
    }
    forge = Forge(name="trace-e1m1", directory=assets);
    forge.complete();
    assert not forge.failure;
    record = forge.survey;
    assert record is not None;
    assert record.proven;
    assert record.atlas is not None;
    casting = record.casting;
    assert casting is not None and casting.exit_low;
    lowering = [
        item
        for item in casting.items
        if item.fields.get("classname", "") == "func_door" and item.fields.get("angle", "") == "-2"
    ];
    for item in lowering {
        assert item.fields.get("wait", "") == "3" and "targetname" not in item.fields;
    }
    contents: list[int] = [];
    for item in record.items {
        for brush in item.brushes {
            for side in brush {
                if side.contents in [8, 16] and side.contents not in contents {
                    contents.append(side.contents);
                }
            }
        }
    }
    assert 16 in contents;
}
