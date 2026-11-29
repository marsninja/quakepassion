# generated

Generated assets: textures, sounds, models and music made by code
(games/procgen) instead of read from a game's archives.

The setting `qp_generated` turns them on from the next level load. What the
generator makes for a content pack is baked into one archive in a folder of
its own (a `.pak` for Quake and Quake II, a `.pk3` for Quake III, as the
games' readers take nothing loose over an archive), and that folder is laid
over the top of the pack's search path, so every name it holds is read from
it and every name it does not still comes from the game's own data.

Quake keeps its wall textures inside each map, not as files of their own, so
the generator keeps a Quake texture as `miptex/<name>.mip` (the texture as a
map holds it) and a map's textures are swapped for those, by name, as the map
is read.

## GeneratedState

Whether generated assets are being played, set from `qp_generated` as each
level loads.

## generated_root

Where everything generated is kept: QP_GENERATED_DIR, else
~/.quakepassion-generated.

## generated_folder

The folder a content pack's generated archive is kept in.

## generated_archive_name

The archive's file name in that folder: last by name, so it is opened
after (and read before) anything else in a search path.

## with_generated

A search path with the pack's generated folder laid over it, when
generated assets are on and the folder is there.

## is_generated_folder

Whether a folder of a search path is a generated one.

## miptex_path

Where the generator keeps a Quake texture named `name`.

## generated_miptex

A map's textures with those the archives hold a generated texture for
(of the same size) swapped in.
