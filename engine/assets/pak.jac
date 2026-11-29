import struct;

glob HEADER_SIZE: int = 12,
     ENTRY_SIZE: int = 64,
     NAME_SIZE: int = 56;

obj PakEntry {
    has name: str,
        offset: int,
        size: int;
}

obj PakArchive {
    has data: bytes = b"",
        entries: list[PakEntry] = [],
        index: dict[str, int] = {};

    def names -> list[str];
    def has_file(name: str) -> bool;
    def read_file(name: str) -> bytes;
}

def _entry_name(raw: bytes) -> str;
def parse_pak(data: bytes) -> PakArchive;
def open_pak(path: str) -> PakArchive;
