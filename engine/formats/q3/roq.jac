glob ROQ_FILE: int = 0x1084,
     ROQ_QUAD_INFO: int = 0x1001,
     ROQ_CODEBOOK: int = 0x1002,
     ROQ_QUAD_VQ: int = 0x1011,
     ROQ_QUAD_JPEG: int = 0x1012,
     ROQ_QUAD_HANG: int = 0x1013,
     ROQ_PACKET: int = 0x1030,
     ZA_SOUND_MONO: int = 0x1020,
     ZA_SOUND_STEREO: int = 0x1021;

glob ROQ_FRAME_RATE: int = 30,
     ROQ_SOUND_RATE: int = 22050;

glob ROQ_CHUNK_LIMIT: int = 65536,
     ROQ_PICTURE_LIMIT: int = 512 * 512;

obj RoqDecoder(Film) {
    has data: bytes = b"",
        scratch: bytearray = bytearray(),
        cursor: int = 0,
        roq_id: int = 0,
        chunk_size: int = 0,
        flags: int = 0,
        mean_x: int = 0,
        mean_y: int = 0,
        played: int = 0,
        packets: int = 0,
        num_quads: int = -1,
        finished: bool = False,
        linbuf: bytearray = bytearray(),
        samples_per_line: int = 0,
        screen_delta: int = 0,
        shown: int = 0,
        fresh: bool = False,
        quads: list[int] = [],
        quad_count: int = 0,
        vq2: bytearray = bytearray(),
        vq4: bytearray = bytearray(),
        vq8: bytearray = bytearray(),
        mcomp: list[int] = [],
        yy_tab: list[int] = [],
        ub_tab: list[int] = [],
        ug_tab: list[int] = [],
        vg_tab: list[int] = [],
        vr_tab: list[int] = [],
        sqr_table: list[int] = [],
        sound: bytes = b"",
        sound_channels: int = 0;
    def next_picture -> FilmPicture | None;
    def interrupt;
    def run_chunk(framedata: int);
    def take_sound(samples: bytes, channels: int);
    def read_quad_info(framedata: int);
    def setup_quad;
    def prepare_mcomp(other: int);
    def decode_codebook(framedata: int);
    def blit_quads(base: int, framedata: int);
}

def:priv roq_signed_byte(value: int) -> int;
def:priv roq_colour(value: int) -> int;
def:priv roq_recurse_quad(
    quads: list[int], x: int, y: int, size: int, width: int, height: int, line: int
);
def:priv roq_blit(
    linbuf: bytearray, at: int, cells: bytearray, cell: int, width: int, rows: int, line: int
);
def:priv roq_move(linbuf: bytearray, at: int, source: int, width: int, rows: int, line: int);
def:priv roq_short(value: int) -> int;
def:priv roq_stereo_sound(
    scratch: bytearray, framedata: int, size: int, flags: int, squares: list[int]
) -> bytes;
def:priv roq_mono_sound(
    scratch: bytearray, framedata: int, size: int, flags: int, squares: list[int]
) -> bytes;
def open_roq(data: bytes, hold: bool = False) -> RoqDecoder;
