# passion_kits

Read every original level's own palette and write it as the kits the
prefabs of each are raised in (`games/passion/level_kits.jac`).

For each original (`games/passion/originals.jac`) the world's faces are
summed by texture over floors (facing up), ceilings (facing down) and walls,
by area; its doors' faces give its door, its lifts' its step; its liquid,
sky and light textures are what it draws them with. Only the textures'
names are written.

    jac build scripts/passion_kits.jac --native -o .jac/qp-kits
    DYLD_LIBRARY_PATH=vendor .jac/qp-kits

QP_KITS names a few originals (`game:map`) to read instead of all;
QP_KITS_OUT another file to write.

## kit_face_area

A polygon's area.

## kit_material

A level texture's name as Passion's materials are named.

## kit_skipped

Whether a texture is never a surface a kit draws (sky, liquid, clip,
trigger, caulk and the like).

## kit_ranked

The names of `weights` by weight, heaviest first.

## kit_model_faces

The faces of a brush model of a level.

## kit_pick

The `index`th of `names` as a material, else `fallback`.

## kit_line

One original's kit, as a Jac list of its strings.
