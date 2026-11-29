# studio_image_tests

## test an image's size is read from the head of its file

A JPEG: start of image, an application block to skip, then the frame header.

A BMP: its sizes low byte first, the height below nothing when its rows run from the top.

A PCX: the corners of its picture, inclusive.
