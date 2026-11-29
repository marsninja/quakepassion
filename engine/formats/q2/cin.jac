import struct;

glob CIN_FRAME_RATE: int = 14,
     CIN_MAX_COMPRESSED: int = 131072;

obj CinHeader {
    has width: int = 0,
        height: int = 0,
        sound_rate: int = 0,
        sound_width: int = 0,
        sound_channels: int = 0;
}

obj CinFrame {
    has index: int = 0,
        pixels: bytes = b"",
        palette: bytes = b"",
        samples: bytes = b"";
}

def cinematic_rgba(pixels: bytes, palette: bytes) -> bytes;

obj CinDecoder(Film) {
    has data: bytes = b"",
        header: CinHeader = CinHeader(),
        nodes: list[int] = [],
        roots: list[int] = [],
        cursor: int = 0,
        palette: bytes = b"",
        finished: bool = False;
    def next_picture -> FilmPicture | None;
    def next_frame -> CinFrame | None;
}

def:priv cin_require(data: bytes, offset: int, size: int);

def:priv cin_i32(data: bytes, offset: int) -> int;
def open_cin(data: bytes) -> CinDecoder;
def huff1_tree(counts: bytes) -> list[int];

def:priv huff1_smallest(count: list[int], used: list[bool], total: int) -> int;
def huff1_decompress(nodes: list[int], roots: list[int], block: bytes) -> bytes;
