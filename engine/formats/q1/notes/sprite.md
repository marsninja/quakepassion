# sprite

Quake SPR sprites (spritegn.h): an IDSP version 1 header, then single or
grouped paletted frames, index 255 transparent.

## q1_sprite_frame

R_GetSpriteFrame: the frame spans left..left+width and top-height..top
around the origin; SpriteFrame counts its pivot from the image corner.

## parse_spr

Every frame in file order; a frame group contributes all its pictures.
