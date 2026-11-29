def is_sprite(path: str) -> bool;
def class_sprite(game: str, classname: str) -> str;

obj EntityLook {
    has game: str = "",
        path: str = "",
        skin: int = 0,
        frame: int = 0;
    def key -> str;

    def sprite -> bool;
}

obj PreviewLook {
    has model: AnimatedModel | None = None,
        pictures: list[str] = [],
        picture: str = "",
        wide: float = 0.0,
        tall: float = 0.0;
    def skinned -> bool;
}

def sprite_corners(at: Vec3, right: Vec3, up: Vec3, wide: float, tall: float) -> list[Vec3];
def stood_at(point: Vec3, at: Vec3, cosine: float, sine: float) -> Vec3;
def frame_shown(wanted: int, count: int) -> int;
