# cin

Quake II .cin cinematics (client/cl_cin.c).

A cinematic starts with five little-endian i32s: the frame width and height
and the sound's rate, sample width (bytes) and channel count. Then come 256
rows of 256 byte counts, one order-1 Huffman tree per preceding pixel value
(Huff1TableInit). Each frame is a command word (2 ends the film, 1 means a
new 768-byte palette follows), the compressed size, the Huffman-coded 8-bit
picture (Huff1Decompress) and the frame's share of the sound: frame n holds
samples n*rate/14 up to (n+1)*rate/14, the films running at 14 frames a
second (SCR_ReadNextFrame).

## CinFrame

One decoded frame: its palette indices, the palette in force once it was
read, and its sound samples as they are stored in the file.

## cinematic_rgba

Palette indices to opaque RGBA through a 768-byte palette.

## CinDecoder

A cinematic being read frame by frame, as cl.cinematic_file is. `nodes`
holds the 256 trees' internal nodes, 512 entries (two children for each of
nodes 256..511) per preceding value; `roots` is numhnodes1.

## CinDecoder.next_picture

The frame as the player takes it: its palette indices with the
palette now in force (cl.cinematicpalette) and its sound.

## CinDecoder.next_frame

SCR_ReadNextFrame: the next frame, or None at the end marker or the
end of the file.

Anything short of a whole command word ends the film.

FS_Read of the last frame's sound may come up short; keep what is there.

## open_cin

SCR_PlayCinematic's header and Huff1TableInit's 256 trees.

SCR_RunCinematic's 14 frames a second, a frame behind the reader, and
CL_SendCmd's second before a key finishes the film.

## huff1_tree

One Huff1TableInit row: the tree's root (numhnodes1) followed by its 512
child slots. SmallestNode1 takes the lowest unused non-zero count, the
earliest node winning a tie.

## huff1_decompress

Huff1Decompress: a little-endian output length, then bits read low bit
first. Each value found selects the tree for the next one, starting from
tree 0.

The original reads one byte past a block that ends on a leaf.
