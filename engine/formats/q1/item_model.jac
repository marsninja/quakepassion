import math;

glob ITEM_BAKE_LIMIT: int = 256,
     ITEM_BAKE_BORDER: int = 1;

obj ItemFaceBake {
    has face: Face,
        width: int,
        height: int,
        pixels: bytearray,
        first_s: int,
        first_t: int,
        texture_width: int,
        texture_height: int,
        x: int = 0,
        y: int = 0;
}

def item_light_at(bsp: Bsp, face: Face, s: float, t: float) -> float;
def parse_item_bsp(data: bytes, palette: bytes, textures: list[Texture] = []) -> AnimatedModel;
def bake_item_face(bsp: Bsp, face: Face, palette: bytes) -> ItemFaceBake;
def pack_item_faces(bakes: list[ItemFaceBake]) -> Texture;
