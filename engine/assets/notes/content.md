# content

Content packs: the games and what was published on top of them.

A game's data is a stack of folders. Quake is `id1`; Scourge of Armagon is
`hipnotic` laid over `id1`, as the original engines' `-game hipnotic` searched
the mission pack before the base game; Dimension of the Machine is `mg1` over
the 2021 re-release's `id1` over the original. Each pack is a node, an `Over`
edge joins it to the pack beneath it, and a walker that climbs those edges
reads off the folders to search, base first.

A pack names the game whose formats and rules its maps use (`game`: q1, q2 or
q3), so a mission pack is that game with more in it, not a fifth game. The
folders hang off one assets root, laid out as the Steam installs lay them out:

    id1/  baseq2/  baseq3/           the three games
    quake/hipnotic  quake/rogue      Quake's mission packs
    quake/rerelease/<folder>         the 2021 re-release's id1, dopa, mg1, mg3, ctf
    quake2/xatrix  quake2/rogue  quake2/ctf
    quake3/missionpack

Everything that opens archives takes a search path: the folders joined by
`;`, later ones over earlier ones. A lone folder is a search path of one.

## PATH_SEPARATOR

Joins a search path's folders.

## ContentPack

One published body of maps and assets. `folder` is relative to the assets
root; `order` places it in its game's list.

## Layers

A pack and the packs beneath it, base first.

## FindPack

The pack an id names.

## GamePacks

A game's packs.

## Shelf

Every pack QuakePassion knows.

## Shelf.stock

Stock a pack, over the pack `base` names when it has one.

## Shelf.packs

A game's packs in the order they were stocked.

## ContentState

What is stocked and what is being played: the shelf, once built, and the
pack each game is playing (by game, a pack id).

## ContentState.folders

The folders someone has set for their packs (by pack id, and "root"
for the folder they are all under), once read.

## shelf

The shelf, stocked on first use.

## folders_path

The file that keeps the folders someone has set for their games, beside
the settings.

## read_folders

The folders such a file's text names: a line is a pack's id (or `root`,
for the folder every pack is under) and then its folder, which may have
spaces in it. A line that begins with # says nothing.

## folders_text

The text of such a file.

## set_folders

The folders set, read from their file on first use.

## keep_folder

Set a pack's folder (or the root's), or with no folder give it up, and
keep it. What is opened from then on is looked for there. False when the
file could not be written.

## assets_root

The folder every pack's folder is under. QP_ASSETS names the base folder
of the game QP_GAME selects (for Passion, the root itself), so the root is
that folder's parent; without it, the root someone has set, or
~/quake-assets.

## pack_folder

Where a pack's own folder is on disk.

## installed

Whether a pack's folder is there to play from.

## pack_path

A pack's search path: its folder and those beneath it, base first.

## game_packs

A game's installed packs, the game itself first.

## playing

The pack a game is playing: the game itself until another is chosen.

## play_pack

Play a pack: its game's maps and assets now come from its search path.
Returns the game whose rules it plays by, or "" for an unknown pack.

## pack_start_map

The map a pack opens on. Quake's packs each have a `start`; the others'
first maps are their campaigns' own.

## game_directory

The search path of what a game is playing. Passion draws on all three
games, so its path is the assets root.

## search_folders

The folders of a search path, base first.

## archive_paths

The archives of a search path with `extension` (".pak", ".pk3"), in the
order they are opened: folder by folder, each folder's by name, so that a
later archive's files replace an earlier one's. A folder that is missing has
none.

## loose_file

A file lying loose in a search path's folders, the topmost first; "" when
there is none.
