# item_model

Adapt standalone Q1 brush pickup models to the common model renderer.

Q1 draws its health and ammo boxes as brush models, lit by the lightmaps
compiled into their own BSP files (R_DrawBrushModel), not by the world's
light. Each face here becomes a surface whose skin is its texture with that
lightmap already applied, as R_BuildLightMap and the surface cache would
light it: each sample scaled by its style's normal value ('m', 264/256),
doubled and clamped the way the world's lightmaps are, and filtered between
samples 16 texels apart; the palette's fullbright colours stay unlit. The
faces' images are packed into one skin (each with a one-texel border copied
from its edge, so no face samples its neighbour) and the faces into one
surface: a pickup draws in one call. The model is marked `baked_light`, so
the world's light is not applied again.

## ITEM_BAKE_LIMIT

The largest baked face image, in texels on a side, and the border each
keeps in the packed skin.

## ItemFaceBake

One face's baked image and where its texture coordinates start.

## item_light_at

The lightmap level (0 to 255, style values applied) at texture position
(s, t) of `face`, filtered between its samples.

## parse_item_bsp

A pickup's model from its BSP file. `textures`, when given (one for each
the file holds), are drawn in place of the file's own (generated ones).

The common renderer reverses file-order triangle winding.

## bake_item_face

A face's texture under its own lightmap, covering exactly its extent.

## pack_item_faces

Shelf-pack the baked faces into one skin, setting each bake's place (its
image's first texel, inside its border).

Tallest first, so each shelf wastes little height.
