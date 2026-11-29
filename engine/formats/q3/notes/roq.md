# roq

Quake III RoQ films (code/client/cl_cin.c).

A RoQ file is an 8-byte header (the 0x1084 mark and the frame rate) and then
chunks: an id, a 24-bit size and a 16-bit argument, followed by the payload.
A picture is vector quantised. ROQ_CODEBOOK brings up to 256 2x2 cells (four
lumas and one chroma pair each, turned to RGB as they arrive) and up to 256
4x4 cells (four 2x2 cell numbers), which are also kept pixel-doubled as 8x8
cells. ROQ_QUAD_VQ then walks the picture's quad tree, 16x16 block by block:
two bits for each 8x8 quad say skip it, move it from the picture before, take
an 8x8 cell, or split into four 4x4 quads that each skip, move, take a 4x4
cell or take four 2x2 cells. Pictures alternate between the two halves of
one buffer, so a skipped quad keeps what the picture two back had there.
ZA_SOUND_MONO and ZA_SOUND_STEREO carry 22050 Hz sound as bytes indexing a
table of signed squares, each added to the sample before (RllDecode*).

The reader keeps cl_cin.c's shape: every chunk is copied to the front of one
65536-byte buffer together with the header of the chunk after it
(RoQInterrupt's cin.file), and is decoded from there. What a chunk does not
overwrite is left from earlier ones, which the original reads in two places
the shipped films reach: a codebook whose argument is 0 always takes 256
cells of each size, even when the chunk only holds the 2x2 ones, and the
header after the last chunk is whatever lay there.

## ROQ_FRAME_RATE

CIN_RunCinematic's tfps: three pictures every 100 ms, whatever the header's
rate says. S_RawSamples is always handed 22050 Hz, 16-bit sound.

## ROQ_CHUNK_LIMIT

cin.file, and the largest picture cin.linbuf holds twice over.

## RoqDecoder

A film being read chunk by chunk, as cinTable[] and cin are.

## RoqDecoder.scratch

cin.file and where the next read from the film starts.

## RoqDecoder.roq_id

The chunk waiting to be run: roq_id, RoQFrameSize, roq_flags and
the argument's two signed bytes (roqF0, roqF1).

## RoqDecoder.played

RoQPlayed and inMemory (chunks left inside a ROQ_PACKET).

## RoqDecoder.num_quads

numQuads: -1 until ROQ_QUAD_INFO, then the pictures decoded.

## RoqDecoder.linbuf

cin.linbuf (two pictures end to end), samplesPerLine, screenDelta,
the half holding the newest picture (buf) and whether it is new.

## RoqDecoder.quads

cin.qStatus: where each quad of the tree starts in a picture.

## RoqDecoder.vq2

vq2, vq4 and vq8 as RGBA bytes: 16, 64 and 256 to a cell.

## RoqDecoder.yy_tab

ROQ_GenYUVTables and RllSetupTable.

## RoqDecoder.sound

Sound decoded since the last picture, and its channel count.

## RoqDecoder.next_picture

CIN_RunCinematic's loop body until a picture is ready: chunks are run
(codebooks decoded, sound gathered) up to the next ROQ_QUAD_VQ.

## RoqDecoder.interrupt

RoQInterrupt: read the waiting chunk and the header after it, run the
chunk, and make the following one the waiting chunk.

Sys_StreamedRead: a read past the end of the file leaves cin.file
as it was.

The chunks inside a ROQ_PACKET are already in cin.file.

## RoqDecoder.run_chunk

RoQInterrupt's switch on roq_id.

Odd pictures go in the second half of linbuf and move quads
from the first; even ones the other way about.

The first picture is also the one "before" the second.

## RoqDecoder.take_sound

S_RawSamples: sound waits for the picture it is read ahead of. A
change of channel count starts again with the new layout.

## RoqDecoder.read_quad_info

readQuadInfo: the picture's size, and the buffer two of them fill.

## RoqDecoder.setup_quad

setupQuad: the tree's quads in the order ROQ_QUAD_VQ codes them, 16x16
block by block. The list ends where the original writes its end marks.

## RoqDecoder.prepare_mcomp

RoQPrepMcomp: for each motion byte (x in the high four bits, y in the
low), how far from a quad its source lies in the other picture.

## RoqDecoder.decode_codebook

decodeCodeBook for 32-bit pictures at full size: the 2x2 cells through
yuv_to_rgb24, then each 4x4 cell as its four 2x2 cells, kept as it is
(vq4) and with every pixel doubled each way (vq8, VQ2TO4).

## RoqDecoder.blit_quads

blitVQQuad32fs: the picture's quads from two-bit codes, sixteen bits
of them at a time, most significant first.

## roq_colour

yuv_to_rgb24's shift and clamp of one channel.

## roq_recurse_quad

recurseQuad: a quad of 8 or 4 pixels inside the picture is listed, and
everything above 4 is split into its four quarters, left to right, top
first.

## roq_blit

blit8_32, blit4_32 and blit2_32: `rows` rows of `width` bytes from a
codebook cell onto the picture.

## roq_move

move8_32 and move4_32: a quad copied from the other picture. A source
outside the two pictures is a damaged film.

## roq_short

A sample kept to 16 signed bits, as the casts to short keep it.

## roq_stereo_sound

RllDecodeStereoToStereo with unsigned output: the argument's high byte
starts the left channel and its low byte the right; `size` bytes make
size / 2 sample pairs.

## roq_mono_sound

RllDecodeMonoToStereo, as RoQInterrupt hands it on: each sample is
written twice, and S_RawSamples is then told the buffer holds `size` mono
samples, so it plays the first half of the chunk, every sample twice.

## open_roq

CIN_PlayCinematic, initRoQ and RoQ_init: check the file's mark, build the
colour and sound tables and make the first chunk the waiting one. `hold`
is CIN_hold: the last picture stays up.

ROQ_GenYUVTables.

RllSetupTable.
