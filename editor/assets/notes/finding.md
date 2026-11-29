# finding

What a search asks for, read from the words typed, and whether a file or
a texture answers it.

A search is words every name must hold, and beside them any of `kind:`,
`game:`, `tag:` and `size:`: `wall kind:image game:q2`, `size:64x64`,
`size:>=128 tag:trim`. Tags are words a user hangs on files to find them
again; they are kept as text, a file a line.

## Search

What was asked: the words, and the other things when they were said.

## Search.idle

Whether nothing was asked at all.

## KIND_WORDS

The kinds of file by the names people give them.

## GAME_WORDS

The games by the names people give them.

## search_of

A search read from what was typed. A `kind:` or `game:` that names none
is kept as it is, and then nothing answers it.

## name_found

Whether a game's file answers a search (its size aside), given the tags
hung on it.

## size_fits

Whether a picture of a size answers what a search says of size: `64x64`
is that size exactly, `64` either side of it, `>=128` and `<=32` its longer
side at least or at most so much, and `>128`, `<32` the same without the
number itself. Nothing said, or something that is no size: every size.

## tags_from

Tags read from their text: a file a line, its key (`game:name`) and then
its tags.

## tags_text

Tags as text, the files in order.

## tags_with

Tags with a word hung on a file (or, with `on` false, taken off it).

## colours_used

How many colours a picture of four numbers a texel uses (no more than
`most` are counted), and how many of its texels are clear.
