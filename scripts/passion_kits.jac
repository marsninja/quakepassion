import os;
import time;
def kit_face_area(face: Face) -> float;
def kit_material(game: str, map: str, name: str) -> str;
def kit_skipped(name: str) -> bool;
def kit_ranked(weights: dict[str, float]) -> list[str];
def kit_model_faces(bsp: Bsp, model: int) -> list[Face];
def kit_pick(game: str, map: str, names: list[str], index: int, fallback: str) -> str;
def kit_line(spec: str) -> str;

with entry {
    wanted = (os.getenv("QP_KITS") or "").split();
    specs = wanted or all_originals();
    out = os.getenv("QP_KITS_OUT") or "games/passion/level_kits.jac";
    lines: list[str] = [];
    for spec in specs {
        began = time.time();
        try {
            lines.append(kit_line(spec));
        } except Exception as error {
            print("kit " + spec + " failed: " + str(error));
            continue;
        }
        print("kit " + spec + " in " + str(round(time.time() - began, 1)) + " s");
    }
    head = [
        "\"\"\"The palettes of the original levels, read off them by",
        "`scripts/passion_kits.jac`: for each, its game and map, then its floor,",
        "wall, ceiling, trim, support, lower, accent, light, door, step, sky and",
        "liquid textures, and its other walls, floors and ceilings (each a list",
        "joined by |). Only texture names.\"\"\"",
        "glob LEVEL_KITS: list[list[str]] = [",
    ];
    with open(out, "w") as handle {
        handle.write("\n".join(head) + "\n" + ",\n".join(lines) + "\n     ];\n");
    }
    print("wrote " + str(len(lines)) + " kits to " + out);
}
