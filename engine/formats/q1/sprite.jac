obj SpriteImage {
    has frame: SpriteFrame,
        image: Texture;
}

def q1_sprite_frame(data: bytes, offset: int, palette: bytes, name: str, index: int) -> SpriteImage;
def parse_spr(data: bytes, palette: bytes, name: str = "sprite") -> list[SpriteImage];
