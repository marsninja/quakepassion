# skinpick

What a pointer on a skin's picture points at: where on the skin it is,
the point whose place lies nearest, and the triangle a place lies in.

Where a patch's control points' places on its material are drawn in a
box: the material's picture and every place fitted in, in proportion.

## skin_rect

Where a picture `wide` by `tall` texels is drawn in a box `room_w` by
`room_h` (its edges four in from the box's): as large as fits, in
proportion and in the middle. [x, y, w, h] within the box.

## skin_place

The place on the skin, [u, v] from 0 to 1, of a pixel `x`, `y` within
the box, or [] when it is off the picture.

## place_nearest

The point whose place on the skin is nearest `u`, `v`, no further than
`reach` (as a share of the picture), or -1.

## triangle_at

The triangle whose places on the skin hold `u`, `v` (the last of them
when they overlap), or -1.

## place_frame

The span of texels shown: [s low, t low, s high, t high], round the
picture (`wide` by `tall` texels from the origin) and every place (two
numbers a point), with a sixteenth more on every side.

## frame_fit

How a span of texels is drawn in a box `w` by `h` pixels: [left, top,
pixels a texel], in proportion and in the middle.

## place_pixel

A place's pixel in the box, from the frame and its fit.

## pixel_place

The place a pixel of the box stands for.

## place_at_pixel

The point whose place is drawn nearest a pixel, within `reach` pixels, or -1.
