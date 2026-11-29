import struct;

obj WavPcm {
    has rate: int = 0,
        width: int = 0,
        channels: int = 0,
        offset: int = 0,
        length: int = 0;
    def frame_bytes -> int;
}

def:priv wav_u32(data: bytes, offset: int) -> int;

def:priv wav_u16(data: bytes, offset: int) -> int;
def parse_wav_pcm(data: bytes) -> WavPcm;
def streamable_wav(data: bytes) -> bytes;
