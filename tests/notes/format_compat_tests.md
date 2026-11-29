# format_compat_tests

## md3_model

An MD3 of one frame and one tag, with a triangle surface named `name`
skinned `models/test`, and after it, when `empty`, a surface with no
vertices or triangles.

## test BSP29 children past 32767 are indices; the rest count leaves and contents down

Solid (-2) and leaf 0 (-1) as Quake wrote them.

A small map reads as Quake's signed shorts did.
