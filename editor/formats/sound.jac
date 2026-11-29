import struct;

obj Sound {
    has rate: int = 22050,
        samples: list[float] = [];

    def seconds -> float;
}

def sound_facts(data: bytes) -> str;
def read_sound(data: bytes) -> Sound | None;
def sound_at(sound: Sound, rate: int) -> Sound;
def sound_peak(sound: Sound) -> float;
def sound_normalized(sound: Sound) -> Sound;
def write_sound(sound: Sound, bits: int = 16) -> bytes;
def converted_sound(data: bytes, rate: int = 22050, bits: int = 16, loud: bool = False) -> bytes;
