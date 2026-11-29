# cinematic_tests

## two_symbol_rows

A count row for every preceding value where only 1 and 2 occur: the tree
is node 256 with 1 on a 0 bit and 2 on a 1 bit.

## tiny_film

A 2x2 film: header, trees, then `frames` frames of 1,2,2,1 pixels, each
carrying one 8-bit sample, the first with a palette.

## test Huff1TableInit pairs the lowest counts, earliest first

Node 256 joins 6 and 7, node 257 joins 5 and 256; 257 is the root.

## test Huff1Decompress reads low bits first and switches trees per value

Bits 0,1,1,0 (0b0110) decode to 1,2,2,1.

A block ending on a leaf may be read one byte past its end.

## test SCR_RunCinematic shows each frame a frame late and runs out

Frame 1 is read at 2/14 s (cin.pic becomes the empty pending picture).

A menu holds the clock where the frames read put it.

A long step reads one frame and slows the film instead of dropping it.

Held keys wait for a release; after a second any key finishes the film.

## roq_chunk

One RoQ chunk: its id, 24-bit size and argument, then the payload.

## tiny_roq

A 16x16 RoQ film of two pictures. The codebook has a white and a
near-black 2x2 cell and one 4x4 cell of them in a checker. Picture 1 takes
the doubled 4x4 cell for all four 8x8 quads. Picture 2 skips the first quad,
moves the second from four pixels to its left, splits the third (a 4x4
cell, four 2x2 cells, a 4x4 move from the same place, a skip) and takes the
8x8 cell again for the fourth. A third picture's chunk ends the file: with
an 8-byte first chunk, RoQInterrupt's count of bytes played reaches the
file's size one chunk early.

## roq_white

Whether a picture's pixel is the white cell's (else the near-black one's).

## test a RoQ film's codebook, quad tree, motion and sound decode as cl_cin.c's

The doubled 4x4 cell: a checker of four-pixel squares.

RllDecodeStereoToStereo: the argument's bytes start the two channels.

Skipped: as the picture before. Moved: from four pixels left.

The 8x8 cell again.

The 4x4 cell itself: a checker of two-pixel squares.

Four 2x2 cells, all the near-black one.

A 4x4 move from the same place, and a skipped 4x4.

RoQInterrupt hands S_RawSamples the doubled mono buffer as `size`
mono samples: the chunk's first half, each sample twice.

The last chunk is never run.

## test the player runs a RoQ to the clock, on any key, holding end.RoQ

CL_PlayCinematic_f waits for the first picture, due a thirtieth in.

The next picture shows as soon as it is read; nothing waits a frame.

Any key press ends it, without Quake II's second of grace.

CIN_hold: end.RoQ runs out onto its last picture and waits for a key.

## test Quake III's films decode to their original pictures

14912 bytes of stereo sound lead the first picture; 1472 go with each.

## test UI_TierCompleted and the postgame's films

Nine tier arenas: one is left over from two whole tiers.

The training arena plays tier1.RoQ, a tier the next one's film, the
final arena end.RoQ with nothing to follow.

UI_ShowTierVideo: once each, kept in g_spVideos' info string.

## tone

A one-channel 8-bit wav of `count` samples valued `value`.

## test S_StartBackgroundTrack plays the intro, then loops the loop track

Quake and Quake II name a CD track in worldspawn's "sounds".

0.5 s ahead at 100 Hz: the 30 intro samples, then 20 of the loop.

"music music/win": one play, no loop.
