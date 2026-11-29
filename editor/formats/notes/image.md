# image

How big an image file is, read from its first bytes: PNG, TGA and JPEG,
the kinds Quake III keeps its textures in, and BMP and PCX beside them, the
kinds a project brings its own in.

## image_size

An image's width and height from its file's bytes, by its kind (".png",
".tga", ".jpg", ".bmp", ".pcx"), or (0, 0) when it does not read as one.

Eight bytes of signature, a chunk's length and name, then both sizes, high byte first.

A frame header says the size: every start-of-frame but the
tables that share its range.

"BM", then its header: the width and the height at 18 and 22, low byte first (a height below nothing is top-down).

The corners of its picture, low byte first: from, and to, inclusive.

## image_kind

The kind of image a file name says it is: ".png", ".tga", ".jpg", ".bmp"
or ".pcx", or "" when it is none of them.
