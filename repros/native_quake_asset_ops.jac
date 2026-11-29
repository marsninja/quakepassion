import os;

def directory_names(path: str) -> int;
def entity_origin(fields: dict[str, str]) -> float;
def lightmap_byte(value: int) -> int;

with entry {
    assert directory_names(".") > 0;
    assert entity_origin({"origin": "12 34 56"}) == 12.0;
    assert lightmap_byte(128) == 128;
    print("native asset operations passed");
}
