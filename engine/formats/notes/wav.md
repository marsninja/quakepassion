# wav

Microsoft PCM .wav files: the fmt chunk and where the samples lie, as
Quake III's background music reader finds them (snd_dma.c
S_StartBackgroundTrack with S_FindWavChunk).

## WavPcm.frame_bytes

Bytes in one sample frame (every channel's sample).

## parse_wav_pcm

The PCM layout of a RIFF WAVE file. Chunks are word aligned; a data
chunk that claims more than the file holds keeps what is there.

Whole sample frames only.

## streamable_wav

A WAVE file as a streaming decoder can take it. Quake's sounds are 8-bit,
and raylib's music streams decode WAVE at 16 or 32 bits only: an 8-bit file
opens and then plays nothing. An 8-bit file comes back rewritten at 16 bits
(unsigned bytes centred on 128 become signed words); any other file, and
anything that is not a PCM WAVE, comes back as it was.

(byte - 128) * 256, as a little-endian signed word: the low byte is
zero and the high byte is the sample with its top bit flipped.
