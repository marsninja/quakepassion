# pak

Quake PAK archive reader — the front door for every original game asset.

A .pak is id Software's flat archive: a 12-byte header (magic "PACK", then
directory offset and length as little-endian i32), and a directory of 64-byte
entries (56-byte NUL-padded path, then data offset and size as i32). Parsing
is split from file I/O so the format core is testable on pure bytes; method
bodies live in impl/pak.impl.jac.

Implementations for the PAK archive reader. Declarations live in pak.jac.

## PakEntry

One file inside the archive, as recorded by its directory entry.

## PakArchive

A parsed archive: the raw buffer plus its directory. Payloads are sliced
out of `data` on demand — a Quake-era pak fits comfortably in memory.

## _entry_name

Directory names are 56 bytes, NUL-padded; the name ends at the first NUL.

## parse_pak

Parse a PAK from bytes. Raises ValueError on a malformed archive:
bad magic, truncated header/directory, a directory length that is not a
whole number of entries, or an entry pointing outside the buffer.

## open_pak

Read and parse a .pak file from disk.
