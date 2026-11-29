# canvas

The studio's 2D drawing surface.

Widgets draw through a Canvas and never call raylib themselves: the screen
canvas draws with raylib, and the trace canvas records what was drawn so the
toolkit's tests run without a window. Coordinates are screen units.

raylib's value types, declared beside the calls that take them as
renderer.jac and quake.jac do, so the toolkit builds without the engine.

## Ink

A colour, as the theme and the trace canvas keep it.

## ink

An Ink from 0xRRGGBB.

## Rect

A rectangle in screen units.

## Rect.inset

This rectangle shrunk by `margin` on every side.

## Rect.within

The part of this rectangle inside `other`.

## Theme

The studio's colours and metrics.

## light_theme

The studio's colours for a bright room: the same metrics, light panels
and dark words.

## Canvas

A drawing surface.

## Canvas.clock

Seconds the interface has run, for blinking cursors.

## Canvas.triangle

A filled triangle; the corners run counter-clockwise on screen.

## Canvas.clip

Keep drawing inside `area` until the next clip.

## Canvas.copied

The system clipboard's text.

## Canvas.keep_picture

Keep an image by name: `rgba` is its pixels, four bytes each, rows
from the top.

## Canvas.keep_encoded

Keep an image by name from a file's bytes (`extension` as ".tga",
".jpg" or ".png" says which kind). False when it does not decode.

## Canvas.decoded

An image file's bytes as colours, four bytes a texel, a row at a time
from the top: [width, height] and the colours. [0, 0] and nothing when
the bytes are not an image of that kind.

## Canvas.picture_size

A kept image's width and height ([0, 0] when no image has that name).

## Canvas.picture

Draw a kept image over `area`, as solid as `alpha` of 255. False when
no image has that name.

## Canvas.label

Text centred on the height of `area`: at its left edge (`align` -1,
after `pad`), its middle (0) or its right edge (1).

## Canvas.fitted

`words` cut to fit `width`, ending in an ellipsis when cut.

## Stroke

One recorded drawing call.

## TraceCanvas

A canvas that records its calls and measures text by a fixed advance, so
tests lay out and draw without a window.

## TraceCanvas.words

Every piece of text drawn, in order.

## rects_outside

What is left of a rectangle with others cut out of it, as rectangles that
do not overlap: to draw in what is not covered.

A band above the hole, one below, and what is beside it between them.

## UI_FONT_PATHS

Font files tried in order when ed_font names none: the first that exists
is used, else raylib's built-in font.

## ScreenCanvas

The window's canvas.

## ScreenCanvas.pictures

Kept images, by name, as the graphics card knows them, and their sizes.

## ScreenCanvas.open

Load the interface font at the display's pixel density. Needs a window.

## ScreenCanvas.keep_picture

7 is eight bits each of red, green, blue and alpha.
