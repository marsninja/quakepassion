# manifest

The manifest: every asset a game asks for, as a graph.

A `Manifest` holds a `Source` for each place names come from (an archive, a
map), and each source `Wants` the `AssetSlot`s it names. A slot is one name
the generator has to fill, with its kind and the facts about it the generator
may read: a texture's size, a sound's length and rate and where it loops,
a model's frames. Facts come from the files' headers; the pixels, samples
and vertices themselves are never read.

Most slots are simply the files a game's archives hold. Quake's wall
textures are not files: each map carries its own, so the manifest reads
each map's texture table and makes a slot for every texture named there.

## Manifest.shader_images

Quake III: the images each shader draws, by shader name.

## Source

Where names come from: an archive's listing, or a map.

## AssetSlot

One name to fill. `kind` is what it is (miptex, wal, image, sound,
mdl, md2, md3, spr, sp2, pcx, lmp, wad, music, film, shader, text, map,
other); `facts` what is known of it.

## CollectSlots

The slots of a kind (every slot when `kind` is empty).

## slot_kind

What a file is, by its name.

pop.lmp is a few bytes of data the games check for, not a picture.

## wav_facts

What a WAV's header says: its rate, its width in bytes, its length in
seconds, and where a cue marks its loop (Quake's ambient sounds loop from
there), -1 when it does not loop.

## wav_loudness

How loud a sound is while it sounds, from 0 to 1 (full scale): the root
mean square over the stretches (512 frames each) at least a tenth as loud
as its loudest stretch. It is the extent of the sound, as a model's box is
the extent of the model, and a generated sound is made as loud (a hum kept
quiet stays quiet). Every second frame is enough to measure it.

## model_facts

What a model's header says: frames, skins and the skin's size (MDL and
MD2), surfaces and tags (MD3).

## picture_facts

What a picture's header says: its size.

## shader_roles

How each image a set of Quake III shader scripts names is drawn: "alpha"
(cut out where its alpha is low), "blend" (laid over by its alpha), "add"
(added, so black is clear: glows and flames), "filter" (multiplied: detail
and light), "unblend" (laid over where its alpha is low), "env" (an environment map's sheen), else "base".

Most of Quake III's walls draw the lightmap first and then multiply their
picture over it (`blendFunc filter` after `map $lightmap`): that picture is
the surface's colour, so it is "base"; only a filter over another picture,
or one marked `detail`, is a light detail.

## shader_images

The images each shader of a Quake III shader script draws, by shader
name (lower case).

## q1_map_textures

A Quake map's textures, read from its texture table alone.

## ManifestBuilder.want

The slot for `name`, made the first time it is named, and wanted by
`source`.

## wants_facts

The kinds whose facts are read from the file's header.

## build_manifest

The manifest of a search path's archives, for `game` (q1, q2 or q3).

A Quake sprite's header and each frame's size and pivot.

A WAD's lumps: each one's name, kind and (for a picture) size.

Films lying loose in the pack's folders (Quake II keeps them in video/).

Quake's and Quake II's music was on the CD, not in their archives:
tracks 2 to 11 are slots of their own (music/trackNN.ogg, as the
re-releases name them, so they are found before a loose one).

## slots_of

Every slot of a manifest of `kind`.
