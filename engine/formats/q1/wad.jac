obj WadLump {
    has name: str,
        offset: int,
        size: int,
        kind: int;
}

def wad_lumps(data: bytes) -> list[WadLump];
def indexed_rgba(indices: bytes, palette: bytes) -> bytes;
def wad_pictures(data: bytes, palette: bytes) -> dict[str, Texture];
def lump_picture(data: bytes, palette: bytes, name: str) -> Texture;
