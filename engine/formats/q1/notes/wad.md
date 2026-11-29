# wad

Quake's gfx.wad (WAD2): the 2D art for the status bar, inventory bar and
console characters. Pictures are `qpic` lumps (width, height, palette indices);
`conchars` is a raw 128x128 sheet. Palette index 255 is transparent.

## indexed_rgba

Palette indices to RGBA, with index 255 transparent as the original draws.

## wad_pictures

Every picture in the WAD by lump name; `conchars` becomes a 128x128 sheet.

Draw_Character skips colour 0: the sheet's black is clear.

TYP_QPIC lumps are type 0x42 ('B').

## lump_picture

A standalone qpic lump file (gfx/*.lmp: width, height, palette indices),
such as the intermission plaques gfx/complete.lmp and gfx/inter.lmp.
