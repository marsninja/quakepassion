# library

Archive access and model adaptation shared by all three games.

## AssetLibrary.loose_path

A file lying loose in the game's folders (Quake II keeps its
cinematics in video/ there). They are searched after the paks, as
FS_FOpenFile searches a game directory's paks before its files.

## AssetLibrary.model

A surface whose shader has nothing to draw is left out.

tr_model.c R_LoadMD3: a surface that names no shader
takes the default one (the teleport effect's cylinder,
which is only drawn with a custom shader).

tr_shader.c R_FindShader: a shader with neither a
script nor an image is the default shader.
