import os;
import from pathlib { Path }

obj GalleryModel {
    has drawing: ModelRenderer,
        frame: int = 0,
        width: float = 40.0,
        lift: float = 0.0;
}

def gallery_model(
    loaded: ModelAsset, frame: int = 0, width: float = 40.0, lift: float = 0.0
) -> GalleryModel;
def draw_gallery(
    renderer: Renderer, row: list[GalleryModel], seconds: float, light: Illumination, name: str
);

with entry {
    library = AssetLibrary(game="q3");
    library.open(os.getenv("HOME", "") + "/quake-assets/baseq3");
    renderer = Renderer();
    renderer.open_window();
    pages: dict[str, list[GalleryModel]] = {
        "items": [
            gallery_model(library.model("models/flags/b_flag.md3"), width=70.0, lift=-30.0),
            gallery_model(library.model("models/powerups/holdable/medkit.md3")),
            gallery_model(library.model("models/powerups/holdable/teleporter.md3")),
            gallery_model(library.model("models/powerups/armor/shard.md3")),
            gallery_model(library.model("models/powerups/ammo/rocketam.md3")),
            gallery_model(library.model("models/weapons2/railgun/railgun.md3"), width=60.0),
            gallery_model(library.model("models/weapons2/plasma/plasma.md3"), width=60.0),
            gallery_model(library.model("models/weapons2/bfg/bfg.md3"), width=60.0),
            gallery_model(library.model("models/weaphits/bfg.md3")),
        ],
        "players": [
            gallery_model(player_part(library, "head", "bones"), width=30.0),
            gallery_model(player_part(library, "head", "hunter"), width=30.0),
            gallery_model(player_part(library, "upper", "uriel"), frame=151, width=70.0),
            gallery_model(player_part(library, "upper", "xaero"), frame=151, width=50.0),
            gallery_model(player_part(library, "lower", "xaero"), frame=180, width=50.0),
            gallery_model(player_part(library, "lower", "slash", "yuriko"), frame=180, width=50.0),
            gallery_model(player_part(library, "upper", "biker", "cadavre"), frame=151, width=50.0),
            gallery_model(player_part(library, "upper", "lucy", "angel"), frame=151, width=50.0),
            gallery_model(player_part(library, "head", "xian"), width=30.0),
        ],
        "objects": [
            gallery_model(library.model("models/mapobjects/jets/jets01.md3"), width=80.0),
            gallery_model(
                library.model("models/mapobjects/bitch/fembotbig.md3"), width=160.0, lift=-60.0
            ),
            gallery_model(library.model("models/mapobjects/skel/xray.md3"), width=90.0, lift=-40.0),
            gallery_model(library.model("models/mapobjects/pipe/pipe02.md3"), width=120.0),
        ],
    };
    library.close();
    light = Illumination(
        enabled=True,
        ambient=Vec3(x=0.3, y=0.3, z=0.32),
        directed=Vec3(x=0.7, y=0.65, z=0.55),
        direction=Vec3(x=-0.6, y=-0.4, z=0.7).normalized(),
    );
    for (page, row) in pages.items() {
        for (n, seconds) in [(0, 0.4), (1, 1.3)] {
            draw_gallery(
                renderer, row, seconds, light, "model_shaders_" + page + "_" + str(n) + ".png"
            );
        }
        first = read_png(Path("model_shaders_" + page + "_0.png"));
        second = read_png(Path("model_shaders_" + page + "_1.png"));
        moved = different_pixels(first, second);
        print("MODEL SHADERS", page, "models", len(row), "moved pixels", moved);
        assert moved > 100;
        for shown in row {
            shown.drawing.close();
        }
    }
    renderer.close();
    print("MODEL SHADER SMOKE DONE");
}
