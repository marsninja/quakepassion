import struct;

obj WalFacts {
    has name: str = "",
        width: int = 0,
        height: int = 0,
        next_name: str = "",
        flags: int = 0,
        contents: int = 0,
        value: int = 0;
}

def:priv held_name(data: bytes, at: int, size: int) -> str;

glob SURFACE_FLAGS: list[str] = [
    "light",
    "slick",
    "sky",
    "warp",
    "trans33",
    "trans66",
    "flowing",
    "nodraw",
];
def wal_facts(data: bytes) -> WalFacts | None;
def wal_with(data: bytes, flags: int, contents: int, value: int, next_name: str) -> bytes;
def flag_names(flags: int) -> list[str];
def flag_named(flags: int, name: str, on: bool) -> int;
def quake_frames(names: list[str], name: str) -> list[str];
