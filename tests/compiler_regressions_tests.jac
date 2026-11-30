import os;
import subprocess;
import time;
import from pathlib { Path }
import from tempfile { TemporaryDirectory }
import from zipfile { ZipFile }
import from zlib { crc32 }

node Spot {}

walker Flood {
    has visited: int = 0;

    can flood with Spot entry;
}

def build_and_run(folder: Path, name: str) -> str;
def directory_names(path: str) -> int;
def entity_origin(fields: dict[str, str]) -> float;
def lightmap_byte(value: int) -> int;
def quake3_archive -> str;

test "bytes decode by the error policy they are given" {
    assert b"A\xffB".decode("utf-8", errors="replace") == "A�B";
    assert b"A\xffB".decode("utf-8", errors="ignore") == "AB";
}

test "expanduser gives the home directory for a tilde" {
    path = os.path.expanduser("~/.cache/quakepassion/lighting");
    assert path.endswith("/.cache/quakepassion/lighting") and not path.startswith("~"), path;
}

test "a file is read and its directory listed in one program" {
    data = Path("jac.toml").read_bytes();
    names = os.listdir(".");
    assert len(data) > 0 and "jac.toml" in names;
}

test "a cached reader is rebuilt when the layout it reads changes" {
    with TemporaryDirectory(prefix="qp-native-layout-") as directory {
        folder = Path(directory);
        record = folder / "record.jac";
        record.write_text("obj Record { has value: int = 42; }\n");
        (folder / "reader.jac").write_text(
            "import from .record { Record }\n"
                + "def read(record: Record) -> int { return record.value; }\n",
        );
        (folder / "main.jac").write_text(
            "import from .record { Record }\n"
                + "import from .reader { read }\n"
                + "with entry { print(read(Record(value=42))); }\n",
        );
        before = build_and_run(folder, "before");
        assert before == "42", before;
        record.write_text("obj Record { has padding: int = 99, value: int = 42; }\n");
        after = build_and_run(folder, "after");
        assert after == "42", "A cached reader kept an obsolete object layout: " + after;
    }
}

test "every monotonic clock advances through a sleep" {
    mono = time.monotonic();
    perf = time.perf_counter();
    mono_ns = time.monotonic_ns();
    perf_ns = time.perf_counter_ns();
    time.sleep(0.05);
    assert time.monotonic() - mono >= 0.02;
    assert time.perf_counter() - perf >= 0.02;
    assert time.monotonic_ns() - mono_ns >= 20000000;
    assert time.perf_counter_ns() - perf_ns >= 20000000;
}

test "os.replace puts the new file where the old one was" {
    with TemporaryDirectory(prefix="qp-native-replace-") as directory {
        source = directory + "/source.txt";
        target = directory + "/target.txt";
        with open(source, "w") as stream {
            stream.write("new");
        }
        with open(target, "w") as stream {
            stream.write("old");
        }
        os.replace(source, target);
        assert not os.path.exists(source);
        with open(target, "r") as stream {
            assert stream.read() == "new";
        }
    }
}

test "a handler of several exceptions catches each of them" {
    caught = False;
    try {
        try {
            with open("/qp-intentionally-missing-directory/cache.light", "rb") as stream {
                data = stream.read();
            }
        } except OSError {
            caught = True;
        }
    } except Exception {}
    tuple_caught = False;
    try {
        try {
            with open("/qp-intentionally-missing-directory/cache.light", "rb") as stream {
                data = stream.read();
            }
        } except (OSError, ValueError) {
            tuple_caught = True;
        }
    } except Exception {}
    value_caught = False;
    try {
        try {
            raise ValueError("test");
        } except (OSError, ValueError) {
            value_caught = True;
        }
    } except Exception {}
    assert caught and tuple_caught and value_caught;
}

test "Path.read_bytes reads a file's bytes" {
    data = Path("jac.toml").read_bytes();
    assert data.startswith(b"[project]");
}

test "what an asset loader does to names, fields and pixels" {
    assert directory_names(".") > 0;
    assert entity_origin({"origin": "12 34 56"}) == 12.0;
    assert lightmap_byte(128) == 128;
}

test "a set of bytes holds each value once" {
    samples = b"\x01\x02\x01";
    values = set(samples);
    assert len(values) == 2;
    assert 1 in values and 2 in values;
}

test "splitlines adds no empty line after a last line break" {
    text = "QUAKEPASSION SETTINGS 1\n85.0 0.0022 0.0 240.0 0.0 1.0 1.0 0.4\n";
    assert len(text.splitlines()) == 2;
    assert "".splitlines() == [];
    assert "a\nb\n".splitlines() == ["a", "b"];
    assert "a\n\n".splitlines() == ["a", ""];
    assert "a\r\nb\rc\n".splitlines() == ["a", "b", "c"];
}

test "a walker visits a list's nodes one by one, ten thousand times over" {
    a = Spot();
    a ++> Spot();
    for i in range(10000) {
        result = a spawn Flood();
        assert result.visited == 2;
    }
}

test "a set of names sorts" {
    names: set[str] = {"e1m2", "e1m1"};
    assert sorted(names) == ["e1m1", "e1m2"];
}

test "a subclass from a module the checker does not import is still its base" {
    world = World();
    area = Area(name="0", bounds=AABB(mins=Vec3(), maxs=Vec3()));
    world ++> area;
    bot = Opponent(arena=True, pos=Vec3(z=26.0));
    rig = PlayerRig();
    rig +>:Wears(role="lower"):+> ModelResource(name="lower", model=AnimatedModel(), skins=[]);
    rig +>:Wears(role="upper"):+> ModelResource(name="upper", model=AnimatedModel(), skins=[]);
    bot +>:HasVisual:+> rig;
    bot +>:Empowered:+> Powerup(kind="quad", remaining=30.0);
    move_to_area(bot, area);
    gather = world spawn GatherModels();
    shells = [draw for draw in gather.draws if draw.shader == "shader:powerups/quad"];
    assert len(gather.draws) == 2 and len(shells) == 1;
}

test "an archive's file is read whole" {
    path = quake3_archive();
    if path == "" {
        return;
    }
    with ZipFile(path) as archive {
        data = archive.read("maps/q3dm1.bsp");
        assert len(data) > 0 and data[:4] == b"IBSP";
    }
}

test "an image decoded from an archive's bytes comes back by value" {
    path = quake3_archive();
    if path == "" {
        return;
    }
    archive = ZipFile(path);
    data = archive.read("textures/gothic_block/killblock.jpg");
    archive.close();
    assert crc32(data) != 0 and int(data[0]) == 0xFF and int(data[1]) == 0xD8;
    image = LoadImageFromMemory(".jpg", data, i32(len(data)));
    assert int(image.width) > 0 and int(image.height) > 0, "The image did not decode";
    UnloadImage(image);
}
