# materials

Materials from the games' own archives.

A material is named by where its image lives: `q1:e1m1/tech04_1` is a texture
inside a Quake map, `q2:e1u1/metal3_2` a Quake II wall texture, and
`q3:textures/base_wall/concrete` a Quake III image. Anything else, or
anything the archives do not hold, is a swatch (compile/live.jac).

## ArchiveMaterials.directory

The folder holding id1, baseq2 and baseq3.

## ArchiveMaterials.missing

Names asked for that no archive holds.

## ArchiveMaterials.folder

Where image files used as materials are kept, when a project says.

## ArchiveMaterials.extras

Folders of image files from elsewhere, each by what its materials'
names begin with: `addon:castle` for what an add-on brings,
`link:stone` for a folder used where it lies.

## ArchiveMaterials.open_all

Open every game's archives now, rather than at the first material
each holds (each takes a moment to index): a game whose files are not
there is passed over.

## ArchiveMaterials.files_folder

Where a project keeps image files of its own to use as materials.

## ArchiveMaterials.file_names

The image files there, as material names: `file:` and the path under
the folder.

## ArchiveMaterials.extra_names

The image files of a folder from elsewhere, as material names: what
the folder goes by (`addon:castle`, `link:stone`) and the path under it.

## ArchiveMaterials.images_under

The image files under a folder, each as `lead` and its path from it.

## ArchiveMaterials.fetch

A material's image from the archives or the project's own files, or none.

A file of a folder from elsewhere: an add-on's, or one linked to.

The window reads no PCX: its colours are read here, as the games' own are.

The reader leaves its colours where a level keeps numbers into a palette: here they are colours.

Quake III keeps an image as its file; a level's own
coordinates need no size, but a brush's mapping does.

## ArchiveMaterials.has_game

Whether a game's archives are there to read.

## ArchiveMaterials.groups

The groups materials come in: a Quake map (`q1:e1m1`), a Quake II
texture folder (`q2:e1u1`), a Quake III one (`q3:base_wall`).

Item boxes are maps too (b_*.bsp); they hold one texture each.

## ArchiveMaterials.names

The materials of a group, by the names scenes use.

Read each time: such a folder is changed by hand.

## small_picture

A texture no bigger than `limit` on a side, for showing small: every
n-th texel of the original.
