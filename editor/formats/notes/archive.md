# archive

Archives written: Quake's PAK and Quake III's PK3 (a zip), and the
folders inside a list of file names. The readers are the engine's own; what
is written here they read back.

## write_pak

The bytes of a PAK holding `files` (name, contents), in that order. A
name longer than a PAK allows (55 bytes) raises ValueError.

## crc_table

The table the checksum below is taken from.

## crc32_of

The CRC-32 of some bytes, as a zip records it.

## write_zip

The bytes of a zip (a PK3) holding `files` (name, contents), stored
without compression: every reader takes that, and a level's own files are
small beside the textures it shares with the game.

A local header: signature, version, flags, method, time, date,
checksum, sizes, name and extra lengths.

## folder_children

What lies directly inside a folder ("" is the top) among file names with
`/` between their parts: its folders and its files, each sorted.

## file_kind

What kind of thing a file is, by its name: "image", "text", "sound",
"model", "map" or "other".

## pak_files

The files a PAK's bytes hold, in the order its directory has them.

## zip_files

The files a zip (a PK3) on disk holds, in its own order; folders it
lists as entries of their own are left out.

## packed_name

A name as the games look files up: `/` between its parts, no case.

## files_with

An archive's files with one put in: in place of the file of that name
(the games find files without regard to case), or after the rest.

## files_without

An archive's files without one, or without a whole folder (a name
ending in `/`): what is left, in order.

## wad_member

The name of the WAD a file inside one belongs to and the lump's own
name ("gfx.wad/sbar" is the lump `sbar` of `gfx.wad`), or none for a name
that is not inside a WAD.

## wad_names

A WAD's lumps as files inside it: each lump's name after the WAD's own.

## wad_lump

One lump of a WAD: its bytes and its kind (66 is a picture with its
size before it), or none when the WAD has no lump of that name.

## lies_in

Whether a file lies directly in one of some folders, however either is
written (a link, a path from here or from the root).
