import os;
import struct;
import from zipfile { ZipFile }
def write_pak(files: list[tuple[str, bytes]]) -> bytes;
def:priv crc_table -> list[int];
def crc32_of(data: bytes) -> int;
def write_zip(files: list[tuple[str, bytes]]) -> bytes;
def folder_children(names: list[str], folder: str) -> tuple[list[str], list[str]];
def file_kind(name: str) -> str;
def pak_files(data: bytes) -> list[tuple[str, bytes]];
def zip_files(path: str) -> list[tuple[str, bytes]];
def:priv packed_name(name: str) -> str;
def files_with(files: list[tuple[str, bytes]], name: str, data: bytes) -> list[tuple[str, bytes]];
def files_without(files: list[tuple[str, bytes]], name: str) -> list[tuple[str, bytes]];
def wad_member(name: str) -> tuple[str, str] | None;
def wad_names(wad: str, data: bytes) -> list[str];
def wad_lump(data: bytes, name: str) -> tuple[bytes, int] | None;
def lies_in(path: str, folders: list[str]) -> bool;
