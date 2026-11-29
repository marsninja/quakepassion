import os;
import struct;
import tempfile;
import zipfile;
def md3_model(name: str, empty: bool) -> bytes;

test "an MD3 surface with no vertices or triangles loads and draws nothing" {
    model = parse_md3(md3_model("body", True));
    assert [surface.name for surface in model.surfaces] == ["body"];
    assert model.tags[0].tags[0].name == "tag_weapon";
}

test "BSP29 children past 32767 are indices; the rest count leaves and contents down" {
    data = struct.pack("<HHHH", 40000, 65535, 65534, 7);
    assert bsp29_child(data, 0, 52419) == 40000;
    assert bsp29_child(data, 2, 52419) == -1 and bsp29_child(data, 4, 52419) == -2;
    assert bsp29_child(data, 6, 100) == 7;
    assert bsp29_child(struct.pack("<H", 32768), 0, 155) == -32768;
}

test "Quake III names a file or shader whatever its case, a backslash as a slash" {
    assert material_name("Models\\Weapons2\\Grenadel\\Grenadel.tga")
        == "models/weapons2/grenadel/grenadel";
    assert file_key("Models\\Players\\Neko\\Hair.TGA") == "models/players/neko/hair.tga";
    with tempfile.TemporaryDirectory(prefix="qp-pk3-") as folder {
        with zipfile.ZipFile(folder + "/pak0.pk3", "w") as archive {
            archive.writestr("models/weapons2/grenadel/grenadel.tga", b"tga");
        }
        assets = Pk3Assets();
        assets.open(folder);
        try {
            assert assets.exists("models\\weapons2\\grenadel\\grenadel.tga");
            assert assets.image_name("models\\weapons2\\grenadel\\grenadel")
                == "models/weapons2/grenadel/grenadel.tga";
            assert assets.read("MODELS\\weapons2\\grenadel\\grenadel.tga") == b"tga";
        } finally {
            assets.close();
        }
    }
}

test "a player's skin names its surfaces whatever their case; an unnamed one takes the default "
    "image" {
    with tempfile.TemporaryDirectory(prefix="qp-skin-") as folder {
        with zipfile.ZipFile(folder + "/pak0.pk3", "w") as archive {
            archive.writestr("models/players/neko/lower.md3", md3_model("Skirt", True));
            archive.writestr(
                "models/players/neko/lower_default.skin", "skirt,models/test.tga\ntag_torso,\n"
            );
            archive.writestr("models/players/neko/upper.md3", md3_model("Body", False));
            archive.writestr("models/players/neko/upper_default.skin", "hair,models/test.tga\n");
            archive.writestr("models/test.tga", b"tga");
        }
        library = AssetLibrary(game="q3");
        library.open(folder);
        try {
            lower = player_part(library, "lower", "neko");
            assert [surface.name for surface in lower.model.surfaces] == ["Skirt"];
            assert lower.skins[0].name == "models/test.tga" and lower.skins[0].encoded == b"tga";
            upper = player_part(library, "upper", "neko");
            assert len(upper.skins) == 1 and upper.skins[0].name == "*default";
        } finally {
            library.close();
        }
    }
}
