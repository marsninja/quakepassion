obj ModelLook {
    has game: str = "",
        name: str = "",
        model: AnimatedModel = AnimatedModel(),
        skins: list[Texture] = [],
        frames: int = 0,
        triangles: int = 0,
        vertices: int = 0;
    def frame_name(frame: int) -> str;
    def edges(frame: int) -> list[list[Vec3]];
    def bounds(frame: int) -> list[Vec3];
}

def is_model(name: str) -> bool;
def load_model(shelf: ArchiveMaterials, game: str, name: str) -> ModelLook | None;
