# png_checks

Decode raylib PNG captures and compare their actual pixels.

## CAPTURE_WIDTH

The window the captures are taken from, in screen points.

## capture_scale

How many framebuffer pixels a capture has to each screen point of the
1280 x 720 window along one axis: 1 on a plain display, 2 on a HiDPI one
(a capture reads the framebuffer, which the display scales). 0 when the
image is not that window at any scale.

## scaled_pixels

A count of window pixels as the capture's own pixels: a difference
allowed in the 1280 x 720 window covers scale squared times as many.
