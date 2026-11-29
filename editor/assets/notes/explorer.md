# explorer

Everything in the installed games' archives, as folders of files.

Quake and Quake II keep their files in PAKs and Quake III in PK3s, later
archives over earlier ones. The index lists each game's files once, by
folder, and reads any of them, through the same catalog the materials come
from.

## own_files

Every file under a folder on disk, by its path from the folder, sorted.
Files and folders whose names begin with a dot are left out.

## texture_rgba

A texture's colours, four bytes a texel: its own when it has them, or its
pixels when they are that (the games' model, sprite and PCX readers leave
them there). Empty when it has neither.

## AssetReel

A file that is a run of pictures: a sprite's frames, all of them; or a
film, read a picture at a time as its decoder gives them (forward only).
`index` is the picture showing; `total` how many there are (0 for a film,
whose length is not known until it runs out).

## AssetReel.heard

The sound read with the film's last picture, not yet played: in the
layout the engine's raw channel takes.

## film_picture

The picture a film's decoder gives next, as a texture: None once the
film has run out.

Its sound, kept with what is still to be played.

## reel_next

The next picture of a reel, and the reel moved on to it: a sprite's
frames go round; a film's are read on, and None is the answer once it has
run out (the reel is then `ended`).

## reel_before

The picture before, for a reel whose pictures are all there (a sprite);
None for a film, which is read forward only.

## AssetLook

What the explorer shows of one file.

## AssetLook.note

What it says about itself: an image's size, a sound's length.

## AssetLook.image

An image to show, when it is one.

## AssetLook.lines

The first lines of a text file.

## AssetLook.material

The material name a scene would use it by, when it is a texture.

## AssetLook.reel

Its pictures, when it is a sprite or a film.

## AssetIndex.home

A folder of the user's own (an open project's), listed beside the
games as "own": its files are on disk, and are read afresh.

## AssetIndex.games

The games whose archives are there, and the user's own folder when there is one.

## AssetIndex.names

Every file of a game, once, sorted.

A name that climbs out of its folder (../COPYING) is never listed,
so nothing extracts it outside the folder it is written under.

A WAD is a folder of its lumps as well as a file.

## AssetIndex.read

A file's bytes, or none when it cannot be read.

## AssetIndex.lump_image

A lump of a WAD as a picture: a picture with its size before it, or
the console's sheet of letters. None for any other lump.

## AssetIndex.sprite_reel

A sprite's frames as pictures: Quake's carry their own, in Quake's
palette; Quake II's name a PCX file each. None when it does not read.

## AssetIndex.look

What to show of a file: its kind and size, and its picture, its
first lines or what it says of itself.

A lump of a WAD: a picture when it is one.

An image file of the project's: in its textures folder it is a material as it is.
